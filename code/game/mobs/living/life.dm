/mob/living/Life()
	set background = BACKGROUND_ENABLED

	. = ..()
	if(isnull(loc))
		return	// Fixing a null error that occurs when the mob isn't found in the world -- TLE
	if(monkeyizing)
		return

	// Keeps the action buttons up to date, as being stunned or restrained doesn't update them.
	if(isnotnull(client))
		for_no_type_check(var/datum/action/action, actions)
			action.update_button()

	var/datum/gas_mixture/environment = loc.return_air()

	if(stat != DEAD)
		// Mutations and radiation.
		handle_mutations_and_radiation()

	// Handle temperature/pressure differences between body and environment.
	if(isnotnull(environment)) // More error checking -- TLE
		handle_environment(environment) // Optimised a good bit.

/mob/living/proc/handle_mutations_and_radiation()
	return

/mob/living/proc/handle_environment(datum/gas_mixture/environment)
	return