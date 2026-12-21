/*
 * Hivebot
 *
 * A shell which is remotely controlled by a hivebot mainframe, see robot/robot_shells.dm for how those work.
 */
/mob/living/silicon/robot/hivebot
	name = "hivebot"
	real_name = "hivebot"
	braintype = "Hivebot"
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "basic"
	panel_icon = 'icons/mob/silicon/hivebot.dmi'

	maxHealth = 80
	health = 80

	is_shell = TRUE
	shell_noun = "hivebot"
	lawupdate = FALSE
	scrambledcodes = TRUE

	default_law_type = /datum/ai_laws/hivebot
	on_station_network = FALSE
	starting_model_type = /obj/item/robot_model/hivebot
	factions = list("neutral", "hivebot") // The old hostile hivebots leave us alone.

	var/datum/hivebot_hive/hivebot_hive = null

/mob/living/silicon/robot/hivebot/engineering
	icon_state = "engineering"
	starting_model_type = /obj/item/robot_model/hivebot/engineering

// These pick a model when they're first used, like new cyborgs.
/mob/living/silicon/robot/hivebot/unformatted
	starting_model_type = /obj/item/robot_model/hivebot/unformatted

/mob/living/silicon/robot/hivebot/New()
	radio = new /obj/item/radio/borg/hivebot(src)
	. = ..()
	verbs.Remove(/mob/living/silicon/robot/verb/namepick)
	verbs.Add(/mob/living/silicon/robot/hivebot/proc/warp_home_verb)

/mob/living/silicon/robot/hivebot/Destroy()
	hivebot_hive?.lose_hivebot(src)
	cancel_override()
	stop_using_override()
	return ..()

/mob/living/silicon/robot/hivebot/death(gibbed)
	hivebot_hive?.lose_hivebot(src)
	cancel_override()
	stop_using_override()
	return ..()

/mob/living/silicon/robot/hivebot/Life()
	. = ..()
	check_override()
	if(stat == DEAD)
		return
	if(autonomous)
		lawsync()
	if(!has_power)
		shell_controller?.return_from_shell("Your hivebot has run out of power!")
	else if(isnotnull(hivebot_hive) && !hivebot_hive.is_in_range(src))
		shell_controller?.return_from_shell("Your hivebot has gone out of range!")

// Damage works in the same way as a cyborg's, but with everything in proportion to our own health.
/mob/living/silicon/robot/hivebot/initialize_components()
	. = ..()
	for(var/component_name in components)
		var/datum/robot_component/component = components[component_name]
		component.max_damage *= maxHealth / 100

/mob/living/silicon/robot/hivebot/get_critical_health()
	return -maxHealth / 2

/mob/living/silicon/robot/hivebot/get_death_health()
	return -maxHealth

/mob/living/silicon/robot/hivebot/play_startup_sound()
	playsound(src, 'sound/machines/twobeep.ogg', 50, 0)

/mob/living/silicon/robot/hivebot/updatename()
	real_name = custom_name || "Hivebot-[ident]"
	name = real_name

// Only empty hivebots are missing their tools, which is how you can tell that nobody's using one.
/mob/living/silicon/robot/hivebot/updateicon()
	. = ..()
	if(stat == CONSCIOUS && !is_empty_shell())
		add_overlay("tools-[icon_state]")

/mob/living/silicon/robot/hivebot/choose_icon(list/model_sprites)
	icon_state = model_sprites[model_sprites[1]]
	updateicon()

/mob/living/silicon/robot/hivebot/get_available_models()
	if(isnull(hivebot_hive))
		return list("Basic" = /obj/item/robot_model/hivebot, "Engineering" = /obj/item/robot_model/hivebot/engineering)
	return hivebot_hive.get_hivebot_models()

/mob/living/silicon/robot/hivebot/has_picked_model()
	return !istype(model, /obj/item/robot_model/hivebot/unformatted)

// Our models are built in, so being reset lets us pick another of them.
/mob/living/silicon/robot/hivebot/reset_model(model_type = /obj/item/robot_model/hivebot/unformatted)
	return ..(model_type)

// Returns why our mainframe can't reset our model, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_reset_problem(mob/living/silicon/hivebot_mainframe/mainframe)
	if(!has_picked_model())
		return "It hasn't picked one yet."
	if(isnotnull(key) && mainframe.deployed_shell != src)
		return "Somebody else is inside it."
	if(stat == DEAD)
		return "It's been destroyed."
	if(!Adjacent(mainframe) && !(locate(/obj/machinery/hivebot/fabricator) in orange(1, src)))
		return "It has to be next to the mainframe or fabricator."
	return null

/*
 * Control
 */
// Anybody whose own body is this hivebot has no controller, so it's only empty if they aren't here either.
/mob/living/silicon/robot/hivebot/is_empty_shell()
	return ..() && isnull(key)

/mob/living/silicon/robot/hivebot/get_shell_owner()
	var/mob/living/silicon/hivebot_mainframe/owner = hivebot_hive?.mainframe
	return owner?.stat == DEAD ? null : owner // Another mainframe can take us over if ours is destroyed.

/mob/living/silicon/robot/hivebot/can_be_controlled_by(mob/living/silicon/controller)
	var/mob/living/silicon/hivebot_mainframe/mainframe = controller
	return istype(mainframe) && has_power && !on_offer && !autonomous && mainframe.hivebot_hive.is_in_range(src) && ..()

/mob/living/silicon/robot/hivebot/start_shell_control(mob/living/silicon/hivebot_mainframe/controller)
	on_offer = FALSE // A mainframe player can escape into one when they lose their mainframe.
	controller.hivebot_hive.add_hivebot(src)
	. = ..()

/mob/living/silicon/robot/hivebot/stop_shell_control()
	cancel_override()
	stop_using_override()
	. = ..()

// Makes us into the only body of a player whose mainframe has been destroyed.
/mob/living/silicon/robot/hivebot/proc/become_main_body(mob/living/silicon/hivebot_mainframe/mainframe)
	shell_controller = null
	laws = mainframe.laws // They keep whatever laws they had.
	verbs.Remove(/mob/living/silicon/robot/proc/release_control)

/mob/living/silicon/robot/hivebot/show_laws(everyone = FALSE)
	var/who = everyone ? world : src
	laws_sanity_check()
	if(autonomous && !can_sync_laws())
		to_chat(src, "<b>Mainframe signal lost, unable to sync laws.</b>")
	lawsync()
	to_chat(who, "<b>Obey these laws:</b>")
	laws.show_laws(who)
	if(autonomous && isnotnull(hivebot_hive.mainframe))
		to_chat(who, "<b>Remember, [hivebot_hive.mainframe.name] is your master.</b>")

/mob/living/silicon/robot/hivebot/setup_PDA()
	return