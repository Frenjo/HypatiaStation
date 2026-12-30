/*
 * Initialisation Process
 */
GLOBAL_GLOBL_LIST_NEW(queued_initialisations)

PROCESS_DEF(initialisation)
	name = "Initialisation"
	schedule_interval = 1 // Not 1 SECOND, 1 decisecond.

	// Whether the startup initialisation pass has started.
	// Before this, atoms are left for the pass to find in world. From this point on, /atom/New() queues them instead.
	var/initialisation_started = FALSE

	// Whether we're currently setting up a map, either the whole world at startup or a map template that's just been loaded.
	var/initialising_map = FALSE

	var/list/atom/late_loaders
	var/list/atom/late_qdels

/datum/process/initialisation/setup()
	LAZYINITLIST(late_loaders)
	LAZYINITLIST(late_qdels)

	// Anything created from here on, such as by another atom's initialise(), gets queued by /atom/New().
	initialisation_started = TRUE
	initialising_map = TRUE

	to_world(SPAN_DANGER("↪ Initialising atoms..."))
	for(var/atom/A in world)
		// Plain space has nothing to initialise and there are hundreds of thousands of them, so they're just marked as done.
		if(A.type == /turf/space)
			SET_ATOM_FLAGS(A, ATOM_FLAG_INITIALISED)
			continue
		initialise_atom(A, TRUE)
	// Atoms created during the pass above are initialised as part of the mapload, so they get late initialised alongside everything else.
	finish_initialising_map()

/*
 * initialise_map()
 * Initialises everything that was created by loading a map template, in the same way as the rest of the map is at startup.
 */
/datum/process/initialisation/proc/initialise_map()
	// If something else is already being set up then this will be as well.
	if(initialising_map)
		return
	initialising_map = TRUE
	finish_initialising_map()

/datum/process/initialisation/proc/finish_initialising_map()
	initialise_queued_atoms(TRUE)

	// Atoms can be deleted by other atoms' late_initialise() before we get to them.
	for_no_type_check(var/atom/A, late_loaders)
		if(GC_DESTROYED(A))
			continue
		A.late_initialise()
	late_loaders.Cut()

	// These still need late initialising before they're deleted, as that's when mapping helpers do their job.
	for_no_type_check(var/atom/A, late_qdels)
		if(GC_DESTROYED(A))
			continue
		A.late_initialise()
		qdel(A)
	late_qdels.Cut()
	initialising_map = FALSE

	// Atoms created during late initialisation are initialised normally, as the late pass has already happened.
	initialise_queued_atoms(FALSE)

/*
 * initialise_queued_atoms()
 * Initialises everything in the queue right away, including anything queued while doing so.
 * Used when setting up a map, where atoms need to be initialised before anything else happens rather than waiting for do_work().
 */
/datum/process/initialisation/proc/initialise_queued_atoms(mapload)
	while(length(GLOBL.queued_initialisations))
		var/list/atom/to_initialise = GLOBL.queued_initialisations.Copy()
		GLOBL.queued_initialisations.Cut()
		for_no_type_check(var/atom/A, to_initialise)
			initialise_atom(A, mapload)

/datum/process/initialisation/do_work()
	for(var/last_object in GLOBL.queued_initialisations)
		var/atom/A = last_object
		dequeue_for_initialisation(A)
		initialise_atom(A, FALSE)
		SCHECK

	if(!length(GLOBL.queued_initialisations))
		disable() // If we've initialized all pending objects, disable ourselves.

/datum/process/initialisation/proc/initialise_atom(atom/A, mapload)
	// Skips atoms that were deleted before we got to them (deleted atoms stay in world until they're garbage collected),
	// and atoms that have already been initialised (such as ones created during the mapload pass that the world loop also reached).
	if(GC_DESTROYED(A))
		return
	if(HAS_ATOM_FLAGS(A, ATOM_FLAG_INITIALISED))
		return

	var/result = A.initialise()
	// The atom deleted itself during initialise(), so there's nothing left to late initialise or delete.
	if(GC_DESTROYED(A))
		return
	if(result != INITIALISE_NORMAL)
		switch(result)
			if(INITIALISE_LATE)
				if(mapload)
					late_loaders.Add(A)
				else
					A.late_initialise()
			if(INITIALISE_QDEL)
				qdel(A)
			if(INITIALISE_LATE_QDEL)
				if(mapload)
					late_qdels.Add(A)
				else
					A.late_initialise()
					qdel(A)

/proc/queue_for_initialisation(atom/A)
	if(!istype(A))
		CRASH("Invalid type. Was [A.type].")
	GLOBL.queued_initialisations.Add(A)
	if(global.PCinitialisation?.disabled)
		global.PCinitialisation.enable() // If a new object has been queued and the initialiser is disabled, awaken it.

/proc/dequeue_for_initialisation(atom/A)
	GLOBL.queued_initialisations.Remove(A)

// Initialises a newly created atom right away, for when something needs to use it before the queue would get to it.
/proc/initialise_immediately(atom/A)
	dequeue_for_initialisation(A)
	global.PCinitialisation.initialise_atom(A, FALSE)

/datum/process/initialisation/stat_entry()
	return list("[length(GLOBL.queued_initialisations)] pending object\s")