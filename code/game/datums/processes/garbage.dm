/*
 * Garbage Collector Process
 */
#define GC_COLLECTIONS_PER_RUN 150
#define GC_COLLECTION_TIMEOUT (30 SECONDS)
#define GC_FORCE_DEL_PER_RUN 30

GLOBAL_BYOND_LIST_NEW(delayed_garbage)

PROCESS_DEF(garbage)
	name = "Garbage"
	schedule_interval = 2 SECONDS
	start_delay = 3

	var/garbage_collect = TRUE	// Whether or not to actually do work
	var/total_dels	= 0			// number of total del()'s
	var/tick_dels	= 0			// number of del()'s we've done this tick
	var/soft_dels	= 0
	var/hard_dels	= 0			// number of hard dels in total

	// The things that should be garbage collected, oldest first. Each one has an entry at the same position in all three of these lists.
	// We only keep their refIDs so that we aren't constantly locating them and preventing them from being gc'd.
	// These are split into two numbers because remembering a new piece of text for every deletion is much slower.
	var/list/queued_ref_starts = list()	// Everything before the last six digits of the refID.
	var/list/queued_ref_ends = list()	// The last six digits, as numbers can't hold any more than that accurately.
	var/list/queued_times = list()		// When they were deleted.

	var/list/logging = list()	// list of all types that have failed to GC associated with the number of times that's happened.
								// the types are stored as strings

/datum/process/garbage/setup()
	for(var/garbage in global.delayed_garbage)
		qdel(garbage)
	LAZYCLEARLIST(global.delayed_garbage)

/datum/process/garbage/do_work()
	if(!garbage_collect)
		return

	tick_dels = 0
	var/time_to_kill = world.time - GC_COLLECTION_TIMEOUT
	var/checkRemain = GC_COLLECTIONS_PER_RUN
	var/remaining_force_dels = GC_FORCE_DEL_PER_RUN

	while(length(queued_times) && --checkRemain >= 0)
		if(remaining_force_dels <= 0)
			#ifdef GC_DEBUG
			testing("GC: Reached max force dels per run [GC_FORCE_DEL_PER_RUN]")
			#endif
			break // Server's already pretty pounded, everything else can wait 2 seconds
		var/GCd_at_time = queued_times[1]
		if(GCd_at_time > time_to_kill)
			#ifdef GC_DEBUG
			testing("GC: not old enough, breaking at [world.time] for [GCd_at_time - time_to_kill] deciseconds until [GCd_at_time + GC_COLLECTION_TIMEOUT]")
			#endif
			break // Everything else is newer, skip them
		var/atom/A = locate_oldest()
		#ifdef GC_DEBUG
		testing("GC: \ref[A] old enough to test: GCd_at_time: [GCd_at_time] time_to_kill: [time_to_kill] current: [world.time]")
		#endif
		if(A?.gc_destroyed == GCd_at_time) // So if something else coincidently gets the same ref, it's not deleted by mistake
			// Something's still referring to the qdel'd object. Kill it.
			testing("GC: -- \ref[A] | [A.type] was unable to be GC'd and was deleted --")
			logging["[A.type]"]++
			del(A)

			hard_dels++
			remaining_force_dels--
		else
			#ifdef GC_DEBUG
			testing("GC: properly GC'd at [world.time] with timeout [GCd_at_time]")
			#endif
			soft_dels++
		tick_dels++
		total_dels++
		remove_oldest()
		SCHECK

//#undef GC_FORCE_DEL_PER_TICK
#undef GC_COLLECTION_TIMEOUT
//#undef GC_COLLECTIONS_PER_TICK

/datum/process/garbage/proc/AddTrash(datum/A)
	if(!istype(A) || GC_DESTROYED(A))
		return
	#ifdef GC_DEBUG
	testing("GC: AddTrash(\ref[A] - [A.type])")
	#endif
	A.gc_destroyed = world.time
	// An older entry could have the same refID if whatever it was for has already been GC'd, but do_work() checks the times as well.
	var/refID = "\ref[A]" // This looks like "[0x21014227]".
	queued_ref_starts.Add(text2num(copytext(refID, 4, -7), 16))
	queued_ref_ends.Add(text2num(copytext(refID, -7, -1), 16))
	queued_times.Add(world.time)

/*
 * Returns whatever has the oldest refID in the queue, or null if there's nothing left with it.
 */
/datum/process/garbage/proc/locate_oldest()
	return locate("\[0x[num2text(queued_ref_starts[1], 0, 16)][num2text(queued_ref_ends[1], 6, 16)]\]")

/datum/process/garbage/proc/remove_oldest()
	queued_ref_starts.Cut(1, 2)
	queued_ref_ends.Cut(1, 2)
	queued_times.Cut(1, 2)

/datum/process/garbage/stat_entry()
	return list(
		"[garbage_collect ? "On" : "Off"], [length(queued_times)] queued",
		"Dels: [total_dels], [soft_dels] soft, [hard_dels] hard, [tick_dels] last run"
	)

// Should be treated as a replacement for the 'del' keyword.
// Datums passed to this will be given a chance to clean up references to allow the GC to collect them.
/proc/qdel(datum/A)
	if(isnull(A))
		return
	if(islist(A))
		var/list/L = A
		for(var/E in L)
			qdel(E)
		return

	if(!istype(A))
		warning("qdel() passed object of type [A.type]. qdel() can only handle /datum types.")
		del(A)
		global.PCgarbage.total_dels++
		global.PCgarbage.hard_dels++
	else if(!GC_DESTROYED(A))
		// Let our friend know they're about to get collected
		. = !A.Destroy()
		if(. && A)
			A.finalize_qdel()

// Used by QDEL_IN(). This has to be its own proc, as a spawn() would hold onto every variable in the caller until the delay is over.
/proc/qdel_in(datum/A, delay)
	set waitfor = FALSE

	sleep(delay)
	qdel(A)

/datum/proc/finalize_qdel()
	del(src)

// Leaves the datum for the garbage process instead of deleting it on the spot.
// Deleting something that's still referenced makes BYOND search through everything in the world for the references, which is very slow.
/datum/proc/queue_for_garbage()
	if(isnotnull(global.PCgarbage))
		global.PCgarbage.AddTrash(src)
	else
		global.delayed_garbage |= src

/atom/finalize_qdel()
	queue_for_garbage()

// These are usually still referenced by their owner when they get deleted, such as by QDEL_NULL().
/datum/gas_mixture/finalize_qdel()
	queue_for_garbage()

// These can delete themselves partway through doing something, which would stop them from finishing it.
/datum/component/finalize_qdel()
	queue_for_garbage()

/datum/pipeline/finalize_qdel()
	queue_for_garbage()

/datum/powernet/finalize_qdel()
	queue_for_garbage()

/datum/reagent/finalize_qdel()
	queue_for_garbage()

/datum/wires/finalize_qdel()
	queue_for_garbage()

/icon/finalize_qdel()
	del(src)

/image/finalize_qdel()
	del(src)

/mob/finalize_qdel()
	del(src)

/turf/finalize_qdel()
	del(src)

#ifdef TESTING
/client/var/running_find_references

/mob/verb/create_thing()
	set category = PANEL_DEBUG
	set name = "Create Thing"

	var/path = input(src, "Enter path")
	var/atom/thing = new path(loc)
	thing.find_references()

/atom/verb/find_references()
	set category = PANEL_DEBUG
	set name = "Find References"
	set background = BACKGROUND_ENABLED
	set src in world

	if(isnull(usr) || isnull(usr.client))
		return

	if(isnotnull(usr.client.running_find_references))
		testing("CANCELLED search for references to a [usr.client.running_find_references].")
		usr.client.running_find_references = null
		return

	if(alert(usr, "Running this will create a lot of lag until it finishes. You can cancel it by running it again. Would you like to begin the search?", "Find References", "Yes", "No") == "No")
		return

	// Stop this object from being auto-deleted, as its time won't match the one in the queue.
	if(isnotnull(gc_destroyed))
		gc_destroyed = TRUE

	usr.client.running_find_references = type
	testing("Beginning search for references to a [type].")
	var/list/things = list()
	for(var/client/thing)
		things.Add(thing)
	for(var/datum/thing)
		things.Add(thing)
	for(var/atom/thing)
		things.Add(thing)
	testing("Collected list of things in search for references to a [type]. ([length(things)] Thing\s)")
	for(var/datum/thing in things)
		if(isnull(usr.client.running_find_references))
			return
		for(var/varname in thing.vars)
			var/variable = thing.vars[varname]
			if(variable == src)
				testing("Found [src.type] \ref[src] in [thing.type]'s [varname] var.")
			else if(islist(variable))
				if(src in variable)
					testing("Found [src.type] \ref[src] in [thing.type]'s [varname] list var.")
	testing("Completed search for references to a [type].")
	usr.client.running_find_references = null

/client/verb/purge_all_destroyed_objects()
	set category = PANEL_DEBUG

	while(length(global.PCgarbage?.queued_times))
		var/datum/D = global.PCgarbage.locate_oldest()
		if(D?.gc_destroyed == global.PCgarbage.queued_times[1])
			del(D)
			global.PCgarbage.total_dels++
			global.PCgarbage.hard_dels++
		global.PCgarbage.remove_oldest()
#endif

#ifdef GC_DEBUG
#undef GC_DEBUG
#endif