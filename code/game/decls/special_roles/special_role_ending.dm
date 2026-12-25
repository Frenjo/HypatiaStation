/*
 * Round Ending
 *
 * How everybody is told who won the round, and which special roles stop the shuttle from leaving.
 * This only applies to the special roles that the game mode is about, so it doesn't include anybody that admins add.
 */
/decl/special_role
	var/outcome = null // TRUE if this special role has won or FALSE if it has lost, for any that decide it before the round ends.

// Returns TRUE if this special role is too dangerous for the shuttle to leave the station.
/decl/special_role/proc/causes_hostile_environment()
	return FALSE

// Called whenever somebody dies and regularly while the round is being played, until this special role has an outcome.
/decl/special_role/proc/check_win()
	return

// Tells everybody who won the round.
/decl/special_role/proc/declare_result()
	return