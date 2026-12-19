/datum/game_mode/malfunction
	name = "AI Malfunction"
	config_tag = "malfunction"
	antagonist_roles = list(/decl/special_role/malf_ai)
	required_players = 2
	required_players_secret = 15
	required_enemies = 1
	recommended_enemies = 1

	uplink_welcome = "Crazy AI Uplink Console:"
	uplink_uses = 10

/datum/game_mode/malfunction/get_announce_content()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	. = list()
	. += "<B>The current game mode is - AI Malfunction!</B>"
	. += "<B>The AI on the satellite has malfunctioned and must be destroyed.</B>"
	. += "The AI satellite is deep in space and can only be accessed with the use of a teleporter! You have [malf_role.takeover_time_left / 60] minutes to disable it."

/datum/game_mode/malfunction/pre_setup()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	for(var/mob/dead/new_player/player in GLOBL.dead_mob_list)
		if(player.mind?.assigned_job?.type == /datum/job/ai)
			malf_role.pending_antagonists.Add(player.mind)
	if(length(malf_role.pending_antagonists))
		return 1
	return 0

/datum/game_mode/malfunction/post_setup()
	. = ..()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	malf_role.setup_pending()
	if(!length(malf_role.current_antagonists))
		to_world("Uh oh, it's malfunction and there is no AI! Please report this.")
		to_world("Rebooting world in 5 seconds.")

		feedback_set_details("end_error","malf - no AI")

		blackbox?.save_all_data_to_sql()
		sleep(50)
		world.Reboot()
		return

	global.PCemergency?.auto_recall = TRUE

/datum/game_mode/malfunction/check_finished()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(malf_role.station_captured && !malf_role.deciding_explosion)
		return 1
	if(!malf_role.is_anybody_alive())
		if(CONFIG_GET(/decl/configuration_entry/continous_rounds))
			global.PCemergency?.auto_recall = TRUE
		else
			return 1
	return ..() //check for shuttle and nuke

/datum/game_mode/malfunction/declare_completion()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/station_captured = malf_role.station_captured
	var/malf_dead = !malf_role.is_anybody_alive()
	var/crew_evacuated = global.PCemergency.returned()

	if(station_captured && station_was_nuked)
		feedback_set_details("round_end_result", "win - AI win - nuke")
		to_world("<FONT size = 3><B>AI Victory</B></FONT>")
		to_world("<B>Everyone was killed by the self-destruct!</B>")

	else if(station_captured && malf_dead && !station_was_nuked)
		feedback_set_details("round_end_result", "halfwin - AI killed, staff lost control")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The AI has been killed!</B> The staff have lost control of the station.")

	else if(station_captured && !malf_dead && !station_was_nuked)
		feedback_set_details("round_end_result", "win - AI win - no explosion")
		to_world("<FONT size = 3><B>AI Victory</B></FONT>")
		to_world("<B>The AI has chosen not to explode you all!</B>")

	else if(!station_captured && station_was_nuked)
		feedback_set_details("round_end_result", "halfwin - everyone killed by nuke")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>Everyone was killed by the nuclear blast!</B>")

	else if(!station_captured && malf_dead && !station_was_nuked)
		feedback_set_details("round_end_result", "loss - staff win")
		to_world("<FONT size = 3><B>Human Victory</B></FONT>")
		to_world("<B>The AI has been killed!</B> The staff are victorious.")

	else if(!station_captured && !malf_dead && !station_was_nuked && crew_evacuated)
		feedback_set_details("round_end_result", "halfwin - evacuated")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The Corporation has lost [station_name()]! All surviving personnel will be fired!</B>")

	else if(!station_captured && !malf_dead && !station_was_nuked && !crew_evacuated)
		feedback_set_details("round_end_result", "nalfwin - interrupted")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The round was mysteriously interrupted!</B>")
	. = ..()
	return 1