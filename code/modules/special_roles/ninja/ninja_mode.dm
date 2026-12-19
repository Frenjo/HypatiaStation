// Keep in mind ninja-procs that aren't here will be where the event's defined
/datum/game_mode/ninja
	name = "ninja"
	config_tag = "ninja"
	antagonist_roles = list(/decl/special_role/ninja)
	required_players = 10 //Can be adjusted later, should suffice for now.
	required_players_secret = 10
	recommended_enemies = 1

/datum/game_mode/ninja/get_announce_content()
	. = list()
	. += "<B>The current game mode is Ninja!</B>"