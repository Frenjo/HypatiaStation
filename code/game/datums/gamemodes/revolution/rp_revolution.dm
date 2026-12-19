// BS12's less violent revolution mode

/datum/game_mode/revolution/rp_revolution
	name = "rp-revolution"
	config_tag = "rp-revolution"
	required_players = 4
	required_players_secret = 12
	required_enemies = 3
	recommended_enemies = 3

	uplink_welcome = "AntagCorp Uplink Console:"
	uplink_uses = 5

	newscaster_announcements = /datum/news_announcement/revolution_inciting_event

	var/last_command_report = 0
	var/tried_to_add_revheads = 0

///////////////////////////////////////////////////////////////////////////////
//Gets the round setup, cancelling if there's not enough players at the start//
///////////////////////////////////////////////////////////////////////////////
/datum/game_mode/revolution/rp_revolution/pre_setup()
	var/num_players = num_players()
	max_headrevs = max(num_players / 4, 3)
	recommended_enemies = max_headrevs

	return ..()

/datum/game_mode/revolution/rp_revolution/post_setup()
	. = ..()
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	for_no_type_check(var/datum/mind/rev_mind, get_antagonists(/decl/special_role/revolutionary/head))
		rev_mind.current.verbs += /mob/living/carbon/human/proc/RevConvert
		traitor_role.equip_traitor(rev_mind.current, TRUE) //changing how revs get assigned their uplink so they can get PDA uplinks. --NEO

///////////////////////////
//Announces the game type//
///////////////////////////
/*
// This is commented out because it's currently redundant, but there might be a use for it later.
/datum/game_mode/revolution/rp_revolution/announce_content()
	. = ..()
	. += "<B>The current game mode is - Revolution!</B>"
	. += "<B>Some crewmembers are attempting to start a revolution!</B>"
*/

//////////////////////////////////////////////////////////////////////
//Announces the end of the game with all relavent information stated//
//////////////////////////////////////////////////////////////////////
/datum/game_mode/revolution/rp_revolution/declare_completion()
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		if(finished == 1)
			feedback_set_details("round_end_result", "win - heads overthrown")
			to_world(SPAN_DANGER("<FONT size = 3>The heads of staff were overthrown! The revolutionaries win!</FONT>"))
		else if(finished == 2)
			feedback_set_details("round_end_result", "loss - revolution stopped")
			to_world(SPAN_DANGER("<FONT size = 3>The heads of staff managed to stop the revolution!</FONT>"))
		..()
	return 1

/mob/living/carbon/human/proc/RevConvert()
	set category = PANEL_IC
	set name = "Rev-Convert"

	var/list/Possible = list()
	for(var/mob/living/carbon/human/P in oview(src))
		if(!stat && P.client && P.mind)
			Possible += P
	if(!length(Possible))
		to_chat(src, SPAN_WARNING("There doesn't appear to be anyone available for you to convert here."))
		return
	var/mob/living/carbon/human/M = input("Select a person to convert", "Viva la revolution!", null) as mob in Possible
	var/decl/special_role/revolutionary/rev_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(mind.has_special_role(/decl/special_role/revolutionary/head) || mind.has_special_role(/decl/special_role/revolutionary))
		if(M.mind.has_special_role(/decl/special_role/revolutionary/head) || M.mind.has_special_role(/decl/special_role/revolutionary))
			to_chat(src, SPAN_DANGER("[M] is already be a revolutionary!"))
		else if(rev_role.is_implanted(M))
			to_chat(src, SPAN_DANGER("[M] is implanted with a loyalty implant - Remove it first!"))
		else
			if(!COOLDOWN_FINISHED(M.mind, rev_cooldown))
				to_chat(src, SPAN_WARNING("Wait five seconds before reconversion attempt."))
				return
			to_chat(src, SPAN_WARNING("Attempting to convert [M]..."))
			log_admin("[src]([src.ckey]) attempted to convert [M].")
			message_admins("\red [src]([src.ckey]) attempted to convert [M].")
			var/choice = alert(M,"Asked by [src]: Do you want to join the revolution?","Align Thyself with the Revolution!","No!","Yes!")
			if(choice == "Yes!" && rev_role.convert(M.mind))
				to_chat(src, SPAN_INFO_B("[M] joins the revolution!"))
				to_chat(M, SPAN_INFO("You join the revolution!"))
			else if(isnotnull(choice))
				to_chat(src, SPAN_DANGER("[M] does not support the revolution!"))
				to_chat(M, SPAN_WARNING("You reject the traitorous cause!"))
			COOLDOWN_START(M.mind, rev_cooldown, 5 SECONDS)

/datum/game_mode/revolution/rp_revolution/process()
	// only perform rev checks once in a while
	if(tried_to_add_revheads < world.time)
		tried_to_add_revheads = world.time + 50
		var/active_revs = 0
		for_no_type_check(var/datum/mind/rev_mind, get_antagonists(/decl/special_role/revolutionary/head))
			if(rev_mind.current && rev_mind.current.client && rev_mind.current.client.inactivity <= 10 * 60 * 20) // 20 minutes inactivity are OK
				active_revs++

		if(active_revs == 0)
			log_debug("There are zero active heads of revolution, trying to add some..")
			var/added_heads = 0
			for(var/mob/living/carbon/human/H in GLOBL.mob_list)
				if(isnotnull(H.client) && isnotnull(H.mind) && H.client.inactivity <= 10 * 60 * 20 && H.mind.has_special_role(/decl/special_role/revolutionary))
					var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
					head_role.promote(H.mind)
					to_chat(H, SPAN_WARNING("Congratulations, yer heads of revolution are all gone now, so yer earned yourself a promotion."))
					added_heads = 1
					break

			if(added_heads)
				log_admin("Managed to add new heads of revolution.")
				message_admins("Managed to add new heads of revolution.")
			else
				log_admin("Unable to add new heads of revolution.")
				message_admins("Unable to add new heads of revolution.")
				tried_to_add_revheads = world.time + 6000 // wait 10 minutes

	if(last_command_report == 0 && world.time >= 10 * 60 * 10)
		print_command_report("We are regrettably announcing that your performance has been disappointing, and we are thus forced to cut down on financial support to your station. To achieve this, the pay of all personnal, except the Heads of Staff, has been halved.")
		last_command_report = 1
	else if(last_command_report == 1 && world.time >= 10 * 60 * 30)
		print_command_report("Statistics hint that a high amount of leisure time, and associated activities, are responsible for the poor performance of many of our stations. You are to bolt and close down any leisure facilities, such as the holodeck, the theatre and the bar. Food can be distributed through vendors and the kitchen.")
		last_command_report = 2
	else if(last_command_report == 2 && world.time >= 10 * 60 * 60)
		print_command_report("It is reported that merely closing down leisure facilities has not been successful. You and your Heads of Staff are to ensure that all crew are working hard, and not wasting time or energy. Any crew caught off duty without leave from their Head of Staff are to be warned, and on repeated offence, to be brigged until the next transfer shuttle arrives, which will take them to facilities where they can be of more use.")
		last_command_report = 3

	return ..()

/datum/game_mode/revolution/rp_revolution/latespawn(mob/M)
	. = ..()
	if(M.mind.assigned_job?.head_position)
		log_debug("Adding head kill/capture/convert objective for [M.name]")
		var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		for_no_type_check(var/datum/mind/rev_mind, head_role.current_antagonists)
			head_role.add_mutiny_objective(rev_mind, M.mind)
			to_chat(rev_mind.current, SPAN_WARNING("A new Head of Staff, [M.real_name], the [M.mind.assigned_job?.title] has appeared. Your objectives have been updated."))