// Keep in mind ninja-procs that aren't here will be where the event's defined
/datum/game_mode/ninja
	name = "ninja"
	config_tag = "ninja"
	antagonist_roles = list(/decl/special_role/ninja)
	required_players = 10 //Can be adjusted later, should suffice for now.
	required_players_secret = 10
	recommended_enemies = 1

	var/finished = 0

/datum/game_mode/ninja/get_announce_content()
	. = list()
	. += "<B>The current game mode is Ninja!</B>"

/datum/game_mode/ninja/check_finished()
	if(CONFIG_GET(/decl/configuration_entry/continous_rounds))
		return ..()

	var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(ninja_role.is_anybody_alive())
		return ..()

	finished = TRUE
	return TRUE