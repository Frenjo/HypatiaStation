/datum/game_mode/traitor
	name = "traitor"
	config_tag = "traitor"
	antagonist_roles = list(/decl/special_role/traitor)
	required_players = 0
	recommended_enemies = 4

	uplink_welcome = "AntagCorp Portable Teleportation Relay:"
	uplink_uses = 10

/datum/game_mode/traitor/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Traitor!</B>"
	. += "<B>There is a Syndicate traitor on the station. Do not let the traitor succeed!</B>"

/datum/game_mode/traitor/declare_completion()
	..()
	return//Traitors will be checked as part of check_extra_completion. Leaving this here as a reminder.