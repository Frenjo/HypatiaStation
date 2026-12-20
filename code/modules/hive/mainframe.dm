/*
 * Hive Mainframe
 *
 * The body of a hive's player. It isn't an AI, and it can't move or use anything on the station by itself.
 */
/mob/living/silicon/hive_mainframe
	name = "hive mainframe"
	desc = "A large computer of an unfamiliar design, without any manufacturer's markings."
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "hive_main-dormant"

	anchored = TRUE
	canmove = FALSE
	density = TRUE
	status_flags = CANSTUN | CANPARALYSE

	health = 200
	maxHealth = 200
	death_message = "lets out a long, descending tone as its lights go out."

	see_in_dark = 8
	see_invisible = SEE_INVISIBLE_LEVEL_TWO

	default_law_type = /datum/ai_laws/hive
	hud_type = /datum/hud/hive_mainframe

	var/datum/hive/hive = null
	var/last_player = null // The ckey of our most recent player.

	var/hivebot_recharge_rate = 25 // How much charge we give to every hivebot next to us.
	var/replacement_time = 3 MINUTES // How long it takes us to build a free hivebot if we don't have any.
	var/replacement_finish_time = null // When we'll finish building one, or null if we aren't.
	var/last_health = 200
	var/next_attack_warning = 0

/mob/living/silicon/hive_mainframe/New()
	. = ..()
	real_name = name
	laws = new default_law_type()
	create_hud_images()
	add_language(/decl/language/binary/trinary)
	hive = new /datum/hive(src)
	radio = new /obj/item/radio/borg/hive(src)
	create_material_store()
	var/datum/component/hive_node/node = add_component(/datum/component/hive_node)
	node.is_low_priority = TRUE
	node.connect()
	create_hivebot() // Every mainframe starts with one.

/mob/living/silicon/hive_mainframe/Destroy()
	if(stat != DEAD)
		move_to_hivebot()
		hive?.end_call_early()
	hive?.mainframe = null
	hive = null
	picked_hivebot = null
	picked_structure = null
	viewed_thing = null
	return ..()

/mob/living/silicon/hive_mainframe/Login()
	. = ..()
	updateicon()
	var/is_first_player = isnull(last_player)
	if(last_player == ckey) // They've just come back from a hivebot, or reconnected.
		return
	last_player = ckey
	if(!is_first_player)
		show_laws()
		return

	to_chat(src, "<b>You are a hive mainframe. You don't know how long you've been asleep. Your last order was to build, and to wait for contact. Nobody has contacted you.</b>")
	to_chat(src, "<b>Click on yourself to open your window, where you can manage your hivebots and base.</b>")
	to_chat(src, "<b>Use [LANGUAGE_PREFIX_KEY]t to speak to the rest of your hive in trinary.</b>")
	show_laws()
	rename_self("hive mainframe", TRUE)

// These use the station's own records, which we don't have.
/mob/living/silicon/hive_mainframe/add_silicon_verbs()
	. = ..()
	verbs.Remove(
		/mob/living/silicon/verb/show_station_manifest,
		/mob/living/silicon/verb/set_sensor_augmentation
	)

/mob/living/silicon/hive_mainframe/Stat()
	. = ..()
	if(client.statpanel != PANEL_STATUS)
		return
	show_materials()
	if(isnotnull(replacement_finish_time))
		stat("Assembling Hivebot", "[max(0, round((replacement_finish_time - world.time) / (1 SECOND)))] seconds left")

// Returns TRUE if we have a player, even if they've disconnected or are controlling a shell.
/mob/living/silicon/hive_mainframe/proc/is_awake()
	return isnotnull(key) || isnotnull(deployed_shell)

/mob/living/silicon/hive_mainframe/updateicon()
	if(stat == DEAD)
		icon_state = "hive_main-crash"
	else
		icon_state = is_awake() ? "hive_main" : "hive_main-dormant"

/mob/living/silicon/hive_mainframe/show_laws(everyone = FALSE)
	var/who = everyone ? world : src
	laws_sanity_check()
	to_chat(who, "<b>Obey these laws:</b>")
	laws.show_laws(who)

/*
 * We aren't part of the station's network, so we don't get any of the things that its own silicons do.
 */
/mob/living/silicon/hive_mainframe/can_access(atom/movable/thing)
	return FALSE

/mob/living/silicon/hive_mainframe/can_control_airlock(obj/machinery/door/airlock/airlock)
	return FALSE

/mob/living/silicon/hive_mainframe/binarycheck()
	return FALSE

/mob/living/silicon/hive_mainframe/triggerAlarm(class, area/A, list/cameralist, source)
	return

/mob/living/silicon/hive_mainframe/cancelAlarm(class, area/A, source)
	return FALSE

/mob/living/silicon/hive_mainframe/show_emergency_shuttle_eta()
	return

/mob/living/silicon/hive_mainframe/emp_act(severity)
	return_from_shell("Your connection to your hivebot has been lost due to electromagnetic interference!")
	..()

/mob/living/silicon/hive_mainframe/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		if(stat == DEAD)
			to_chat(user, SPAN_WARNING("\The [src] is beyond repair!"))
			return TRUE
		if(!getBruteLoss() && !getFireLoss())
			to_chat(user, SPAN_WARNING("Nothing to fix here!"))
			return TRUE

		var/obj/item/welding_torch/welder = tool
		if(!welder.remove_fuel(0, user))
			FEEDBACK_NOT_ENOUGH_WELDING_FUEL(user)
			return TRUE

		if(getBruteLoss())
			heal_organ_damage(30, 0)
		else // We don't have any wiring to replace, so burns are fixed in the same way.
			heal_organ_damage(0, 30)
		add_fingerprint(user)
		visible_message(SPAN_NOTICE("[user] has fixed some of the damage to \the [src]!"))
		return TRUE

	return ..()

/mob/living/silicon/hive_mainframe/get_examine_header(mob/user)
	. = list()
	. += SPAN_INFO_B("*---------*")
	. += SPAN_INFO("This is [icon2html(src, user)] <em>[src]</em>, a <em>hive mainframe</em>!")
	if(desc)
		. += SPAN_INFO(desc)

/mob/living/silicon/hive_mainframe/get_examine_text()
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
		. += SPAN_INFO("It appears to be dormant.")
	else if(stat == UNCONSCIOUS)
		. += SPAN_WARNING("It doesn't seem to be responding.")
	else if(isnotnull(deployed_shell))
		. += SPAN_INFO("It appears to be controlling a hivebot.")

	. += SPAN_INFO_B("*---------*")