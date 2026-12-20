/*
 * Hivebot
 *
 * A shell which is remotely controlled by a hive mainframe, see robot/robot_shells.dm for how those work.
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
	lawupdate = FALSE
	scrambledcodes = TRUE

	default_law_type = /datum/ai_laws/hive
	starting_model_type = /obj/item/robot_model/hivebot

	var/datum/hive/hive = null

/mob/living/silicon/robot/hivebot/engineering
	icon_state = "engineering"
	starting_model_type = /obj/item/robot_model/hivebot/engineering

/mob/living/silicon/robot/hivebot/New()
	radio = new /obj/item/radio/borg/hivebot(src)
	. = ..()
	verbs.Remove(/mob/living/silicon/robot/verb/namepick)

/mob/living/silicon/robot/hivebot/Destroy()
	shell_controller?.return_from_shell("The connection to your hivebot has been lost!")
	hive?.remove_hivebot(src)
	cancel_override()
	overridden_thing = null
	return ..()

/mob/living/silicon/robot/hivebot/death(gibbed)
	shell_controller?.return_from_shell("The connection to your hivebot has been lost!")
	hive?.remove_hivebot(src)
	cancel_override()
	stop_using_override()
	return ..()

/mob/living/silicon/robot/hivebot/Life()
	. = ..()
	check_override()
	if(stat == DEAD)
		return
	if(!has_power)
		shell_controller?.return_from_shell("Your hivebot has run out of power!")
	else if(isnotnull(hive) && !hive.is_in_range(src))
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
	real_name = "Hivebot-[ident]"
	name = real_name

// Only empty hivebots are missing their tools, which is how you can tell that nobody's using one.
/mob/living/silicon/robot/hivebot/updateicon()
	. = ..()
	if(stat == CONSCIOUS && !is_empty_shell())
		add_overlay("tools-[icon_state]")

/mob/living/silicon/robot/hivebot/choose_icon(list/model_sprites)
	icon_state = model_sprites[model_sprites[1]]
	updateicon()

/mob/living/silicon/robot/hivebot/pick_model()
	return

// Our models are built in, so we go back to the one that we were made with.
/mob/living/silicon/robot/hivebot/reset_model()
	uneq_all()
	QDEL_NULL(model)
	status_flags |= CANPUSH
	transform_to_model(starting_model_type)

/*
 * Control
 */
// Anybody whose own body is this hivebot has no controller, so it's only empty if they aren't here either.
/mob/living/silicon/robot/hivebot/is_empty_shell()
	return ..() && isnull(key)

/mob/living/silicon/robot/hivebot/get_shell_owner()
	var/mob/living/silicon/hive_mainframe/owner = hive?.mainframe
	return owner?.stat == DEAD ? null : owner // Another mainframe can take us over if ours is destroyed.

/mob/living/silicon/robot/hivebot/can_be_controlled_by(mob/living/silicon/controller)
	var/mob/living/silicon/hive_mainframe/mainframe = controller
	return istype(mainframe) && has_power && mainframe.hive.is_in_range(src) && ..()

/mob/living/silicon/robot/hivebot/start_shell_control(mob/living/silicon/hive_mainframe/controller)
	controller.hive.add_hivebot(src)
	. = ..()

/mob/living/silicon/robot/hivebot/stop_shell_control()
	cancel_override()
	stop_using_override()
	. = ..()

// Makes us into the only body of a player whose mainframe has been destroyed.
/mob/living/silicon/robot/hivebot/proc/become_main_body(mob/living/silicon/hive_mainframe/mainframe)
	shell_controller = null
	laws = mainframe.laws // They keep whatever laws they had.
	verbs.Remove(/mob/living/silicon/robot/proc/release_control)

/mob/living/silicon/robot/hivebot/show_laws(everyone = FALSE)
	var/who = everyone ? world : src
	laws_sanity_check()
	lawsync()
	to_chat(who, "<b>Obey these laws:</b>")
	laws.show_laws(who)

/*
 * Like our mainframe, we aren't part of the station's network.
 */
/mob/living/silicon/robot/hivebot/add_silicon_verbs()
	. = ..()
	verbs.Remove(
		/mob/living/silicon/verb/show_station_manifest,
		/mob/living/silicon/verb/set_sensor_augmentation
	)

/mob/living/silicon/robot/hivebot/binarycheck()
	return FALSE

/mob/living/silicon/robot/hivebot/triggerAlarm(class, area/A, list/cameralist, source)
	return

/mob/living/silicon/robot/hivebot/cancelAlarm(class, area/A, source)
	return FALSE

/mob/living/silicon/robot/hivebot/show_emergency_shuttle_eta()
	return

/mob/living/silicon/robot/hivebot/show_malf_ai()
	return

/mob/living/silicon/robot/hivebot/setup_PDA()
	return

/*
 * Radio
 *
 * This doesn't hear or send anything.
 */
/obj/item/radio/borg/hivebot
	name = "hivebot radio"

/obj/item/radio/borg/hivebot/talk_into(mob/living/M, message, channel, verbage = "says", decl/language/speaking = null)
	to_chat(M, SPAN_WARNING("You aren't connected to any radio channels."))

/obj/item/radio/borg/hivebot/receive_range(freq, level)
	return -1