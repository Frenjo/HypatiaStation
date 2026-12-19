/*
 * Roundstart
 *
 * What a game mode needs to know to choose who starts the round with each special role.
 * See choose_antagonists() in game_mode.dm for the choosing itself.
 */
/decl/special_role
	var/roundstart_amount = 1 // How many people get this special role, if there are enough candidates.
	var/roundstart_minimum = 1 // How many candidates there have to be for the round to start.
	var/keeps_job = TRUE // Whether they're still part of the crew.

// Returns how many people should get this special role, for rounds that scale with the number of players.
/decl/special_role/proc/get_roundstart_amount(player_count)
	return roundstart_amount

// Returns TRUE if the round has everything that this special role needs, other than candidates.
/decl/special_role/proc/can_start_round()
	return TRUE

// Returns everybody who could be chosen for this special role.
/decl/special_role/proc/get_roundstart_candidates(datum/game_mode/mode)
	RETURN_TYPE(/list/datum/mind)

	return mode.get_players_for_role(type)

// Sets up everybody who was chosen for this special role.
/decl/special_role/proc/setup_pending()
	for_no_type_check(var/datum/mind/antagonist, pending_antagonists)
		setup(antagonist.current)
	pending_antagonists.Cut()