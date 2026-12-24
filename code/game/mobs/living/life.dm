/*
 * Life()
 *
 * Called every 2 seconds for as long as we exist.
 * Almost every kind of mob goes through the same steps in the same order, which are listed below.
 * To change what a kind of mob does, override whichever step it's a part of instead of overriding this.
 * Returns TRUE if we're still alive at the end of it.
 *
 * Simple mobs have an order of their own, but start in the same way.
 */
/mob/living/Life()
	set background = BACKGROUND_ENABLED

	..()
	if(!begin_life())
		return FALSE

	var/datum/gas_mixture/environment = loc.return_air()

	if(stat != DEAD)
		// Mutations and radiation.
		handle_mutations_and_radiation()

	// Handle temperature/pressure differences between body and environment.
	if(isnotnull(environment)) // More error checking -- TLE
		handle_environment(environment) // Optimised a good bit.

	if(is_in_stasis())
		handle_stasis()
	else if(stat != DEAD)
		handle_living_steps()

	if(stat == DEAD)
		handle_organ_decay()
		if(is_long_dead())
			return FALSE

	// Check if we're on fire.
	handle_fire()

	// Status updates, death etc.
	handle_regular_status_updates()
	if(GC_DESTROYED(src)) // Some mobs are deleted as soon as they die.
		return FALSE
	update_canmove()

	handle_regular_hud_updates()

	finish_life()
	return stat != DEAD

/*
 * begin_life()
 *
 * Called at the start of every Life(), whether or not we're alive, to reset anything that's worked out again each time.
 * Returns FALSE if nothing should happen to us at the moment.
 */
/mob/living/proc/begin_life()
	SHOULD_CALL_PARENT(TRUE)

	if(isnull(loc)) // Fixing a null error that occurs when the mob isn't found in the world -- TLE
		return FALSE
	if(monkeyizing)
		return FALSE

	refresh_action_buttons()

	//Apparently, the person who wrote this code designed it so that
	//blinded get reset each cycle and then get activated later in the
	//code. Very ugly. I dont care. Moving this stuff here so its easy
	//to find it.
	blinded = null
	return TRUE

// Everything that a living body does, which doesn't happen in stasis or once we're dead.
/mob/living/proc/handle_living_steps()
	SHOULD_CALL_PARENT(TRUE)

	handle_breathing()
	handle_changeling() // Updates the number of stored chemicals for powers.
	handle_chemicals_in_body()
	handle_disabilities()
	handle_random_events() // Vomiting etc.
	handle_virus_updates()

// Called at the end of every Life(), whether or not we're alive, unless we've been dead for a long time.
/mob/living/proc/finish_life()
	SHOULD_CALL_PARENT(TRUE)

/mob/living/proc/handle_mutations_and_radiation()
	return

/mob/living/proc/handle_environment(datum/gas_mixture/environment)
	return

/mob/living/proc/handle_breathing()
	return

/mob/living/proc/handle_changeling()
	return

/mob/living/proc/handle_chemicals_in_body()
	return

/mob/living/proc/handle_disabilities()
	return

/mob/living/proc/handle_random_events()
	return

/mob/living/proc/handle_virus_updates()
	return

// Returns TRUE if our body has been put on hold.
/mob/living/proc/is_in_stasis()
	return FALSE

// Called instead of handle_living_steps() while we're in stasis, even if we're dead.
/mob/living/proc/handle_stasis()
	return

// Called while we're dead.
/mob/living/proc/handle_organ_decay()
	return

// Returns TRUE if we've been dead for so long that there's nothing left to update.
/mob/living/proc/is_long_dead()
	return FALSE

// Works out our health, and whether we're awake, unconscious or dead.
/mob/living/proc/handle_regular_status_updates()
	return

// Updates what our player can see. This is called whether or not we have one.
/mob/living/proc/handle_regular_hud_updates()
	return
