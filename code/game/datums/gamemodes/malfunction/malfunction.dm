/datum/game_mode/malfunction
	name = "AI Malfunction"
	config_tag = "malfunction"
	antagonist_roles = list(/decl/special_role/malf_ai)
	required_players = 2
	required_players_secret = 15
	recommended_enemies = 1

	uplink_welcome = "Crazy AI Uplink Console:"
	uplink_uses = 10

/datum/game_mode/malfunction/get_announce_content()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	. = list()
	. += "<B>The current game mode is - AI Malfunction!</B>"
	. += "<B>The AI on the satellite has malfunctioned and must be destroyed.</B>"
	. += "The AI satellite is deep in space and can only be accessed with the use of a teleporter! You have [malf_role.takeover_time_left / 60] minutes to disable it."

/datum/game_mode/malfunction/post_setup()
	. = ..()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!length(malf_role.current_antagonists))
		to_world("Uh oh, it's malfunction and there is no AI! Please report this.")
		to_world("Rebooting world in 5 seconds.")

		feedback_set_details("end_error","malf - no AI")

		blackbox?.save_all_data_to_sql()
		sleep(50)
		world.Reboot()
		return

	global.PCemergency?.auto_recall = TRUE