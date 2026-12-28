/*
 * Weak References
 *
 * These are for remembering a datum without holding on to it, such as whoever some blood came from.
 * Anything that still refers to a datum when it's deleted makes that much slower, but these don't count as they only store its refID.
 *
 * Use get_weakref() to get one, then resolve() to get the datum back. Every datum only ever has one, so they can be compared directly.
 */
/datum
	var/datum/weakref/weak_reference // The weak reference to us, if anything has ever needed one.

/datum/proc/get_weakref()
	RETURN_TYPE(/datum/weakref)

	if(isnull(weak_reference))
		weak_reference = new /datum/weakref(src)
	return weak_reference

/datum/weakref
	var/ref_id // The refID of whatever we're for.

/datum/weakref/New(datum/target)
	. = ..()
	ref_id = "\ref[target]"

// Returns whatever we're for, or null if it's been deleted.
/datum/weakref/proc/resolve()
	var/datum/target = locate(ref_id)
	// Something newer can end up with the same refID, but it won't have us as its weak reference.
	if(GC_DESTROYED(target) || target.weak_reference != src)
		return null
	return target