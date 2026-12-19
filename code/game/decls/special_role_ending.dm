/*
 * Round Ending
 *
 * When a special role ends the round, and how everybody is told who won.
 * This only applies to the special roles that the game mode is about, so anybody that admins add won't end the round.
 */
/decl/special_role
	var/ends_round_on_death = FALSE // Whether the round ends once everybody with this special role has died.
	var/outcome = null // TRUE if this special role has won or FALSE if it has lost, for any that decide it before the round ends.

// Returns TRUE if this special role has ended the round.
/decl/special_role/proc/has_ended_round()
	if(!ends_round_on_death || CONFIG_GET(/decl/configuration_entry/continous_rounds))
		return FALSE
	return !is_anybody_alive()

// Called whenever somebody dies and regularly while the round is being played, for any special roles that need to set their outcome.
/decl/special_role/proc/check_win()
	return

// Tells everybody who won the round.
/decl/special_role/proc/declare_result()
	return