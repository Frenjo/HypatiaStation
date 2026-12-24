/*
 * Status Effect Datum
 *
 * Something which affects a mob for a while, such as being stunned.
 * A mob can only have one of each type, so being affected again makes it last longer instead.
 * These should never be created directly, use the procs in mob_status_effects.dm.
 */
/datum/status_effect
	// Who we're affecting.
	var/mob/owner = null
	// The world time that we wear off at. This is INFINITY if we never do.
	var/ends_at = 0
	// The world time that we were last processed at.
	var/last_processed = 0

	// How often to call tick(), or null if we don't need it.
	var/tick_interval = null
	// The world time that tick() is next called at.
	var/next_tick = 0

	// The flag that a mob needs to have in its status_flags to be affected, if any.
	var/required_flag = null
	// The type of mob that can be affected.
	var/required_mob_type = /mob
	// The traits that our owner has while they're affected.
	var/list/given_traits = null

/datum/status_effect/New(mob/new_owner, duration)
	. = ..()
	owner = new_owner
	ends_at = world.time + duration
	last_processed = world.time
	if(isnotnull(tick_interval))
		next_tick = world.time + tick_interval

	LAZYSET(owner.status_effects, type, src)
	START_PROCESSING(PCstatus_effects, src)
	on_apply()

/datum/status_effect/Destroy()
	STOP_PROCESSING(PCstatus_effects, src)
	if(isnotnull(owner))
		owner.status_effects.Remove(type)
		if(!length(owner.status_effects))
			owner.status_effects = null
		on_remove()
		owner = null
	return ..()

// Our process is still referencing us when we wear off.
/datum/status_effect/finalize_qdel()
	queue_for_garbage()

/datum/status_effect/proc/process()
	ends_at += (1 - get_speed()) * (world.time - last_processed)
	last_processed = world.time

	if(isnotnull(tick_interval) && world.time >= next_tick)
		next_tick = world.time + tick_interval
		tick()
		if(GC_DESTROYED(src))
			return

	if(world.time >= ends_at)
		qdel(src)

// Called when we start affecting our owner.
/datum/status_effect/proc/on_apply()
	SHOULD_CALL_PARENT(TRUE)

	for(var/trait_type in given_traits)
		owner.add_trait(trait_type, type)

// Called when we stop affecting our owner, unless they're being deleted.
/datum/status_effect/proc/on_remove()
	SHOULD_CALL_PARENT(TRUE)

	for(var/trait_type in given_traits)
		owner.remove_trait(trait_type, type)

// Called every tick_interval while we're affecting our owner.
/datum/status_effect/proc/tick()
	return

// Returns how fast we're wearing off at the moment, where 1 is normal and 0 is paused.
/datum/status_effect/proc/get_speed()
	return 1

// Returns how long we have left.
/datum/status_effect/proc/get_time_left()
	return max(ends_at - world.time, 0)