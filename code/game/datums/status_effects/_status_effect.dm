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

	// What our owner is told when they start or stop being affected, if anything.
	var/start_message = null
	var/end_message = null

	// The icon that our owner sees on their screen, which only exists while somebody can see it.
	var/atom/movable/screen/status_effect/alert = null
	// What the icon is called, or null if we don't have one.
	var/alert_name = null
	// What our owner is told when they click on it.
	var/alert_desc = null
	// The picture inside of it.
	var/alert_icon = 'icons/hud/status_effects.dmi'
	var/alert_icon_state = null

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
	owner.update_status_alerts()

/datum/status_effect/Destroy()
	STOP_PROCESSING(PCstatus_effects, src)
	if(isnotnull(owner))
		owner.status_effects.Remove(type)
		if(!length(owner.status_effects))
			owner.status_effects = null
		on_remove()
		hide_alert()
		owner.update_status_alerts()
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
	if(isnotnull(start_message) && owner.stat == CONSCIOUS)
		to_chat(owner, SPAN_INFO(start_message))

// Called when we stop affecting our owner, unless they're being deleted.
/datum/status_effect/proc/on_remove()
	SHOULD_CALL_PARENT(TRUE)

	for(var/trait_type in given_traits)
		owner.remove_trait(trait_type, type)
	if(isnotnull(end_message) && owner.stat == CONSCIOUS)
		to_chat(owner, SPAN_INFO(end_message))

// Called every tick_interval while we're affecting our owner.
/datum/status_effect/proc/tick()
	return

// Returns how fast we're wearing off at the moment, where 1 is normal and 0 is paused.
/datum/status_effect/proc/get_speed()
	return 1

// Returns how much slower our owner moves.
/datum/status_effect/proc/get_movement_delay()
	return 0

// Returns what somebody examining our owner sees, or null if there's nothing to see.
// The pronoun and verb are "He" and "is", or whichever ones suit them.
/datum/status_effect/proc/get_examine_text(pronoun, verb_is)
	return null

// Returns TRUE if our owner should be able to see our icon at the moment.
/datum/status_effect/proc/should_show_alert()
	return isnotnull(alert_name)

/datum/status_effect/proc/hide_alert()
	if(isnull(alert))
		return
	owner.client?.screen.Remove(alert)
	QDEL_NULL(alert)

// Returns how long we have left.
/datum/status_effect/proc/get_time_left()
	return max(ends_at - world.time, 0)