/datum/game_mode/traitor/changeling
	name = "traitor+changeling"
	config_tag = "traitorchan"
	antagonist_roles = list(/decl/special_role/changeling, /decl/special_role/traitor) // The traitors could use up every candidate if they went first.
	required_players = 3
	required_players_secret = 10
	recommended_enemies = 3

/datum/game_mode/traitor/changeling/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Traitor+Changeling!</B>"
	. += "<B>There is an alien creature on the station along with some Syndicate operatives out for their own gain! Do not let the changeling and the traitors succeed!</B>"

/datum/game_mode/traitor/changeling/get_antagonist_amount(decl/special_role/role, player_count)
	if(istype(role, /decl/special_role/changeling))
		return 1

	. = ..()
	if(!CONFIG_GET(/decl/configuration_entry/traitor_scaling))
		. = min(., 3)