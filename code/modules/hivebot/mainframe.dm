/*
 * Hivebot Mainframe
 *
 * The body of a hive's player. It isn't an AI, and it can't move or use anything on the station by itself.
 */
/mob/living/silicon/hivebot_mainframe
	name = "hivebot mainframe"
	desc = "A large computer of an unfamiliar design, without any manufacturer's markings."
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "hivebot_main-dormant"

	canmove = FALSE
	density = TRUE
	status_flags = CANSTUN | CANPARALYSE | CANPUSH // Nobody can push us once we're anchored, but they couldn't bump into us without this.

	health = 200
	maxHealth = 200
	death_message = "lets out a long, descending tone as its lights go out."

	see_in_dark = 8
	see_invisible = SEE_INVISIBLE_LEVEL_TWO

	default_law_type = /datum/ai_laws/hivebot
	on_station_network = FALSE
	factions = list("neutral", "hivebot") // The old hostile hivebots leave us alone.
	hud_type = /datum/hud/hivebot_mainframe
	release_icon_state = "hivebot_main_release"

	var/datum/hivebot_hive/hivebot_hive = null
	var/last_player = null // The ckey of our most recent player.

	var/hivebot_recharge_rate = HIVEBOT_RECHARGE_RATE / 3 // How much charge we give to every hivebot next to us, which is slower than a recharger.
	var/replacement_time = 3 MINUTES // How long it takes us to build a free hivebot if we don't have any.
	var/replacement_finish_time = null // When we'll finish building one, or null if we aren't.
	var/last_health = 200
	var/next_attack_warning = 0

/mob/living/silicon/hivebot_mainframe/New()
	. = ..()
	real_name = name
	laws = new default_law_type()
	create_hud_images()
	add_language(/decl/language/binary/trinary)
	hivebot_hive = new /datum/hivebot_hive(src)
	radio = new /obj/item/radio/borg/hivebot(src)
	create_material_store()
	var/datum/component/hivebot_node/node = add_component(/datum/component/hivebot_node)
	node.is_low_priority = TRUE
	for(var/action_type in list(/datum/action/open_hivebot_window, /datum/action/deploy_to_shell/hivebot, /datum/action/jump_to_radar))
		var/datum/action/action = new action_type(src)
		action.grant(src)

/mob/living/silicon/hivebot_mainframe/Destroy()
	if(stat != DEAD)
		move_to_hivebot()
		hivebot_hive?.lose_mainframe()
	hivebot_hive = null
	picked_thing = null
	viewed_thing = null
	anchored_radar = null
	clear_radar_blips()
	picked_summoned = list()
	order_menu = null
	clear_pick_images()
	return ..()

/mob/living/silicon/hivebot_mainframe/Login()
	. = ..()
	check_viewed_thing() // Our camera might still be at our radar.
	update_picked_summoned()
	var/was_waking = isnotnull(waking_finish_time)
	waking_finish_time = null
	updateicon()
	var/is_first_player = isnull(last_player)
	if(last_player == ckey && !was_waking) // They've just come back from a hivebot, or reconnected.
		return
	last_player = ckey
	hivebot_hive.add_player(src)
	visible_message(SPAN_WARNING("\The [src] lets out a long, rising tone as its lights come on."))

	if(is_first_player)
		settle()
		hivebot_hive.roll_hostility()
		to_chat(src, "<b>You are a HIVEBot mainframe. You don't know how long you've been asleep. Your last order was to build, and to wait for contact. Nobody has contacted you.</b>")
	else
		to_chat(src, "<b>You are a HIVEBot mainframe. You fell dormant for a while, but your hive is still here.</b>")
	to_chat(src, "<b>Click on yourself to open your window, where you can manage your hivebots and base.</b>")
	to_chat(src, "<b>The buttons along the bottom of your screen make kits for new structures, which a hivebot has to unpack.</b>")
	to_chat(src, "<b>Use [LANGUAGE_PREFIX_KEY]t to speak to the rest of your hive in trinary.</b>")
	show_laws()
	hivebot_hive.share_hostility(src)
	if(is_first_player)
		rename_self("HIVEBot mainframe", TRUE)

/mob/living/silicon/hivebot_mainframe/Stat()
	. = ..()
	if(client.statpanel != PANEL_STATUS)
		return
	show_materials()
	if(isnotnull(replacement_finish_time))
		stat("Assembling Hivebot", get_replacement_text())

// Returns TRUE if we have a player, even if they've disconnected or are controlling a shell.
/mob/living/silicon/hivebot_mainframe/proc/is_awake()
	return isnotnull(key) || isnotnull(deployed_shell)

/mob/living/silicon/hivebot_mainframe/updateicon()
	if(stat == DEAD)
		icon_state = "hivebot_main-crash"
	else
		var/is_lit = is_awake() || (is_waking() && prob(50)) // Our lights flicker while we're waking up.
		icon_state = is_lit ? "hivebot_main" : "hivebot_main-dormant"

/mob/living/silicon/hivebot_mainframe/show_laws(everyone = FALSE)
	var/who = everyone ? world : src
	laws_sanity_check()
	to_chat(who, "<b>Obey these laws:</b>")
	laws.show_laws(who)

/*
 * We don't have any access to the station.
 */
/mob/living/silicon/hivebot_mainframe/can_access(atom/movable/thing)
	return FALSE

/mob/living/silicon/hivebot_mainframe/can_control_airlock(obj/machinery/door/airlock/airlock)
	return FALSE

/mob/living/silicon/hivebot_mainframe/emp_act(severity)
	return_from_shell("Your connection to your hivebot has been lost due to electromagnetic interference!")
	..()

/mob/living/silicon/hivebot_mainframe/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		if(stat == DEAD)
			to_chat(user, SPAN_WARNING("\The [src] is beyond repair!"))
			return TRUE
		if(!getBruteLoss() && !getFireLoss())
			to_chat(user, SPAN_WARNING("Nothing to fix here!"))
			return TRUE

		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(tool, user, src, others_message = SPAN_NOTICE("[user] has fixed some of the damage to \the [src]!")))
			if(getBruteLoss())
				heal_organ_damage(30, 0)
			else // We don't have any wiring to replace, so burns are fixed in the same way.
				heal_organ_damage(0, 30)
			add_fingerprint(user)
		return TRUE

	if(ismultitool(tool)) // This doesn't do anything else, it's just a reference to Mport, who created hivebots.
		to_chat(user, SPAN_INFO("You plug \the [tool] into \the [src]'s socket. It reads \"M-PORT: [stat == DEAD ? "no response" : "connected. Last operator: not found"].\""))
		add_fingerprint(user)
		return TRUE

	return ..()

/mob/living/silicon/hivebot_mainframe/get_examine_header(mob/user)
	. = list()
	. += SPAN_INFO_B("*---------*")
	. += SPAN_INFO("This is [icon2html(src, user)] <em>[src]</em>, a <em>hivebot mainframe</em>!")
	if(desc)
		. += SPAN_INFO(desc)

/mob/living/silicon/hivebot_mainframe/get_examine_text(mob/user)
	. = ..()
	if(getBruteLoss())
		if(getBruteLoss() < maxHealth / 2)
			. += SPAN_WARNING("It looks slightly dented.")
		else
			. += SPAN_DANGER("It looks severely dented!")
	if(getFireLoss())
		if(getFireLoss() < maxHealth / 2)
			. += SPAN_WARNING("It looks slightly charred.")
		else
			. += SPAN_DANGER("Its casing is melted and heat-warped!")

	if(stat == DEAD)
		. += SPAN_DEADSAY("It looks completely unsalvageable.")
	else if(!is_awake())
		. += SPAN_INFO(is_waking() ? "Its lights are flickering." : "It appears to be dormant.")
	else if(stat == UNCONSCIOUS)
		. += SPAN_WARNING("It doesn't seem to be responding.")
	else if(isnotnull(deployed_shell))
		. += SPAN_INFO("It appears to be controlling a hivebot.")

	if(in_range(src, user))
		. += SPAN_INFO("There's an old socket near the base, labelled \"M-PORT\". It looks like it could fit a multitool's cable.")

	. += SPAN_INFO_B("*---------*")