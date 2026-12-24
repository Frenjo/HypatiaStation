/*
 * Hivebot
 *
 * A shell which is remotely controlled by a hivebot mainframe, see robot/robot_shells.dm for how those work.
 * Station AIs can control one too if somebody's fitted an interface to it, see hivebot_ai_link.dm.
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
	drop_interface()
	return ..()

/mob/living/silicon/robot/hivebot/death(gibbed)
	var/obj/item/hivebot_kit_carrier/carrier = locate() in model?.modules
	carrier?.drop_kit()
	hivebot_hive?.lose_hivebot(src)
	cancel_override()
	stop_using_override()
	drop_interface()
	return ..()

/mob/living/silicon/robot/hivebot/Life()
	. = ..()
	check_override()
	if(stat == DEAD)
		return
	if(autonomous)
		lawsync()
	get_linked_ai() // This forgets an AI that's been destroyed.
	if(isnull(shell_controller))
		return
	if(has_ai_inside() && !hivebot_hive?.mainframe?.is_awake())
		shell_controller.return_from_shell("Your hivebot has stopped responding, as its hive has gone dormant!")
	else if(!has_power)
		shell_controller.return_from_shell("Your hivebot has run out of power!")
	else if(isnotnull(hivebot_hive) && !hivebot_hive.is_in_range(src))
		shell_controller.return_from_shell("Your hivebot has gone out of range!")

// Damage works in the same way as a cyborg's, but with everything in proportion to our own health.
/mob/living/silicon/robot/hivebot/get_component_max_damage(datum/robot_component/component)
	return ..() * maxHealth / 100

// Changes our health for our model, which our components' health is worked out from.
/mob/living/silicon/robot/hivebot/proc/set_max_health(new_max_health)
	maxHealth = new_max_health
	updatehealth()

/mob/living/silicon/robot/hivebot/movement_delay()
	. = ..()
	var/obj/item/robot_model/hivebot/hivebot_model = model
	. += hivebot_model?.movement_delay

/mob/living/silicon/robot/hivebot/get_critical_health()
	return -maxHealth / 2

/mob/living/silicon/robot/hivebot/get_death_health()
	return -maxHealth

/mob/living/silicon/robot/hivebot/play_startup_sound()
	playsound(src, 'sound/machines/twobeep.ogg', 50, 0)

// About one in every 200 of us is numbered after the year that Mport made the first ones.
/mob/living/silicon/robot/hivebot/get_new_ident()
	return prob(0.5) ? 2010 : ..()

/mob/living/silicon/robot/hivebot/updatename()
	real_name = has_ai_inside() ? "[shell_controller.real_name] HIVEBot-[ident]" : (custom_name || "HIVEBot-[ident]")
	name = real_name

// Returns TRUE if somebody's awake in here, so that our eyes are on.
/mob/living/silicon/robot/hivebot/proc/is_lit()
	return stat == CONSCIOUS && !is_empty_shell()

// Only empty hivebots are missing their tools, which is how you can tell that nobody's using one.
/mob/living/silicon/robot/hivebot/updateicon()
	. = ..()
	if(is_lit())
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

/mob/living/silicon/robot/hivebot/get_shell_owner(mob/living/silicon/controller)
	if(isAI(controller))
		return get_linked_ai()
	var/mob/living/silicon/hivebot_mainframe/owner = hivebot_hive?.mainframe
	return owner?.stat == DEAD ? null : owner // Another mainframe can take us over if ours is destroyed.

/mob/living/silicon/robot/hivebot/get_control_problem(mob/living/silicon/controller)
	if(shell_controller == controller)
		return "We're controlling it."
	if(autonomous)
		return "It has a mind of its own."
	if(on_offer)
		return "Its autonomy is being activated."
	if(has_ai_inside())
		return "[shell_controller.real_name] is controlling it."
	if(isAI(controller))
		. = get_link_problem()
		if(isnotnull(.))
			return
	else
		var/mob/living/silicon/hivebot_mainframe/mainframe = controller
		if(!istype(mainframe))
			return "Only its hive can control it."
		if(!mainframe.hivebot_hive.is_in_range(src))
			return "It's out of range."
	if(!has_power)
		return "It's out of power."
	return ..()

/mob/living/silicon/robot/hivebot/start_shell_control(mob/living/silicon/controller)
	on_offer = FALSE // A mainframe player can escape into one when they lose their mainframe.
	if(isAI(controller))
		link_to_ai(controller)
	else
		var/mob/living/silicon/hivebot_mainframe/mainframe = controller
		mainframe.hivebot_hive.add_hivebot(src)
	. = ..()

/mob/living/silicon/robot/hivebot/stop_shell_control()
	cancel_override()
	stop_using_override()
	. = ..()

// Makes us into the only body of a player whose mainframe has been destroyed.
/mob/living/silicon/robot/hivebot/proc/become_main_body(mob/living/silicon/hivebot_mainframe/mainframe)
	shell_controller = null
	laws = mainframe.laws // They keep whatever laws they had.
	remove_release_control()

/mob/living/silicon/robot/hivebot/show_laws(everyone = FALSE)
	if(has_ai_inside()) // It keeps its own laws.
		return ..()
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