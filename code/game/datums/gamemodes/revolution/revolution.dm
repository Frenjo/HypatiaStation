// To convert somebody, call convert() on the revolutionary role. It checks whether they're a valid target,
// but make sure the converter is a leader before you call it!
// To remove a rev (from brainwashing or w/e), call deconvert() on the revolutionary role.
// It doesn't do anything to leaders or people who aren't a rev, so it can just be called freely.
// If the rev icons start going wrong for some reason, then update_team_icons() can be called on the revolutionary role to correct them.
// If the game somtimes isn't registering a win properly, then ticker.mode.check_win() isn't being called somewhere.

/datum/game_mode/revolution
	name = "revolution"
	config_tag = "revolution"
	antagonist_roles = list(/decl/special_role/revolutionary/head)

	required_players = 4
	required_players_secret = 15
	required_enemies = 3
	recommended_enemies = 3

	uplink_welcome = "AntagCorp Uplink Console:"
	uplink_uses = 10

	var/finished = 0
	var/checkwin_counter = 0
	var/max_headrevs = 3

///////////////////////////
//Announces the game type//
///////////////////////////
/datum/game_mode/revolution/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Revolution!</B>"
	. += "<B>Some crewmembers are attempting to start a revolution!</B>"
	. += "<B>Revolutionaries:</B> Kill the Captain, HoP, HoS, CE, RD and CMO. Convert other crewmembers (excluding heads of staff and security officers) to your cause by flashing them. Protect your leaders."
	. += "<B>Personnel:</B> Protect the heads of staff. Kill the leaders of the revolution, and brainwash the other revolutionaries (by beating them in the head)."


///////////////////////////////////////////////////////////////////////////////
//Gets the round setup, cancelling if there's not enough players at the start//
///////////////////////////////////////////////////////////////////////////////
/datum/game_mode/revolution/pre_setup()
	var/head_check = 0
	for(var/mob/dead/new_player/player in GLOBL.dead_mob_list)
		if(player.mind.assigned_job?.head_position)
			head_check = 1
			break

	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/list/datum/mind/possible_headrevs = get_players_for_role(/decl/special_role/revolutionary)

	for(var/i in 1 to max_headrevs)
		if(!length(possible_headrevs))
			break
		var/datum/mind/lenin = pick(possible_headrevs)
		possible_headrevs -= lenin
		head_role.pending_antagonists += lenin

	if(!length(head_role.pending_antagonists) || !head_check)
		return 0
	return 1


/datum/game_mode/revolution/post_setup()
	. = ..()
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	head_role.setup_pending()

	for(var/datum/mind/rev_mind in get_antagonists(/decl/special_role/revolutionary/head))
		head_role.forge_mutiny_objectives(rev_mind)

	//	equip_traitor(rev_mind.current, 1) //changing how revs get assigned their uplink so they can get PDA uplinks. --NEO
	//	Removing revolutionary uplinks.	-Pete
		head_role.equip_leader(rev_mind.current)

	for(var/datum/mind/rev_mind in get_antagonists(/decl/special_role/revolutionary/head))
		head_role.greet_leader(rev_mind)
	if(global.PCemergency)
		global.PCemergency.auto_recall = TRUE


/datum/game_mode/revolution/process()
	checkwin_counter++
	if(checkwin_counter >= 5)
		if(!finished)
			global.PCticker.mode.check_win()
		checkwin_counter = 0
	return 0


//////////////////////////////////////
//Checks if the revs have won or not//
//////////////////////////////////////
/datum/game_mode/revolution/check_win()
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(head_role.has_won())
		finished = 1
	else if(head_role.has_lost())
		finished = 2
	return

///////////////////////////////
//Checks if the round is over//
///////////////////////////////
/datum/game_mode/revolution/check_finished()
	if(CONFIG_GET(/decl/configuration_entry/continous_rounds))
		if(finished != 0)
			if(global.PCemergency)
				global.PCemergency.auto_recall = TRUE
		return ..()
	if(finished != 0)
		return 1
	else
		return 0

//////////////////////////////////////////////////////////////////////
//Announces the end of the game with all relavent information stated//
//////////////////////////////////////////////////////////////////////
/datum/game_mode/revolution/declare_completion()
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		if(finished == 1)
			feedback_set_details("round_end_result", "win - heads killed")
			to_world(SPAN_DANGER("<FONT size = 3>The heads of staff were killed or abandoned the station! The revolutionaries win!</FONT>"))
		else if(finished == 2)
			feedback_set_details("round_end_result", "loss - rev heads killed")
			to_world(SPAN_DANGER("<FONT size = 3>The heads of staff managed to stop the revolution!</FONT>"))
		..()
	return 1