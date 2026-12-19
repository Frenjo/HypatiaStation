/*
 * Random Events
 *
 * Each subtype is an event that can happen at random, and how likely that is.
 * These are defined next to the events themselves, and are picked by spawn_dynamic_event().
 *
 * For each weight, 100 represents "normal likelihood", anything below 100 is "reduced likelihood", anything above 100 is "increased likelihood".
 */
/decl/random_event
	// The typepath of the event to start.
	var/event_type = null

	// The weight of this event before any roles are counted.
	var/base_weight = 0
	// How much weight is added for each active player with a role, indexed by role.
	var/list/role_weights = null
	// Each role in the above list is counted as having at least this many active players.
	var/minimum_role_count = 0

	// This can't happen unless there's at least one active player with this role.
	var/required_role = null
	// How far into the round it has to be before this can happen.
	var/earliest_start = 0

// Returns TRUE if this event can currently happen.
/decl/random_event/proc/can_occur(list/active_roles)
	if(isnotnull(required_role) && !active_roles[required_role])
		return FALSE
	return world.time >= earliest_start

// Returns this event's weight for the current players.
/decl/random_event/proc/get_weight(list/active_roles)
	. = base_weight
	for(var/role in role_weights)
		. += role_weights[role] * max(active_roles[role], minimum_role_count)

// Returns this event's weight after reducing it if this has already happened recently.
/decl/random_event/proc/get_current_weight(list/active_roles)
	. = get_weight(active_roles)

	var/last_fired = GLOBL.event_last_fired[src]
	if(isnull(last_fired))
		return

	var/time_passed = world.time - last_fired
	var/weight_modifier = max(0, (3 HOURS - time_passed) / 300)
	return max(. - weight_modifier, 0)