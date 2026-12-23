/*
 * RCD Modes
 *
 * What an RCD, or something like it, is currently set to do. Each one is a group of jobs.
 */
/decl/rcd_mode
	var/name = null
	var/menu_icon_state = null // This mode's picture in the radial menu, from icons/hud/radial.dmi.

	// The typepaths of this mode's jobs. The first one which can work on the target is used.
	var/list/jobs = list()

// Returns the job that this mode would do to the target, or null if there isn't one.
/decl/rcd_mode/proc/get_job(atom/target, obj/item/device)
	RETURN_TYPE(/decl/rcd_job)

	for(var/job_type in jobs)
		var/decl/rcd_job/job = GET_DECL_INSTANCE(job_type)
		if(job.can_work_on(target, device))
			return job
	return null

/decl/rcd_mode/floors_and_walls
	name = "Floors & Walls"
	menu_icon_state = "rcd_floors_and_walls"
	jobs = list(
		/decl/rcd_job/build_floor,
		/decl/rcd_job/build_wall
	)

/decl/rcd_mode/floors_and_walls/exosuit
	name = "Construct"
	jobs = list(
		/decl/rcd_job/build_floor/exosuit,
		/decl/rcd_job/build_wall
	)

/decl/rcd_mode/airlock
	name = "Airlock"
	menu_icon_state = "rcd_airlock"
	jobs = list(/decl/rcd_job/build_airlock)

/decl/rcd_mode/deconstruct
	name = "Deconstruct"
	menu_icon_state = "rcd_deconstruct"
	jobs = list(
		/decl/rcd_job/deconstruct_wall,
		/decl/rcd_job/deconstruct_floor,
		/decl/rcd_job/deconstruct_airlock
	)

/decl/rcd_mode/deconstruct/exosuit
	jobs = list(
		/decl/rcd_job/deconstruct_wall/exosuit,
		/decl/rcd_job/deconstruct_floor,
		/decl/rcd_job/deconstruct_airlock
	)

/*
 * RCD Jobs
 *
 * A single thing that an RCD can do. The device itself decides how the cost is paid.
 */
/decl/rcd_job
	var/message = null // Shown to the user when they start.
	var/target_type = null // The type of thing that this works on.
	var/result_type = null // A turf replaces the target and an object is built on top of it. Null removes the target.
	var/cost = 0 // In matter units. This gives them back instead if it's negative.
	var/delay = 0 // This happens straight away if it's zero.
	var/needs_clear_tile = FALSE // Whether this can't be built on top of people, airlocks and other dense things.
	var/exosuit_power_multiplier = 1 // Exosuit RCDs use power instead of matter, and their own cooldown as the delay.

/decl/rcd_job/proc/can_work_on(atom/target, obj/item/device)
	return istype(target, target_type)

// Returns TRUE if there's something in the way.
/decl/rcd_job/proc/is_blocked(atom/target)
	if(!needs_clear_tile)
		return FALSE
	// People who are lying down and open airlocks aren't dense.
	return is_blocked_turf(target) || (locate(/mob/living) in target) || (locate(/obj/machinery/door/airlock) in target)

// Returns TRUE if nothing has changed since this was started, as the target could be different by the time that it's done.
/decl/rcd_job/proc/can_finish(atom/target, obj/item/device)
	return !GC_DESTROYED(target) && can_work_on(target, device) && !is_blocked(target)

/decl/rcd_job/proc/finish(atom/target, mob/user)
	if(isnull(result_type))
		qdel(target)
	else if(ispath(result_type, /turf))
		var/turf/place = target
		place.change_turf(result_type)
	else
		new result_type(target)

/decl/rcd_job/build_floor
	message = "Building Floor..."
	target_type = /turf/space
	result_type = /turf/open/floor/plating/metal/airless
	cost = 1
	exosuit_power_multiplier = 2

/decl/rcd_job/build_floor/can_work_on(atom/target, obj/item/device)
	return ..() || isopenspace(target)

// The exosuit's floors have air in them.
/decl/rcd_job/build_floor/exosuit
	result_type = /turf/open/floor/plating/metal

/decl/rcd_job/build_wall
	message = "Building Wall..."
	target_type = /turf/open/floor
	result_type = /turf/closed/wall/steel
	cost = 3
	delay = 2 SECONDS
	needs_clear_tile = TRUE
	exosuit_power_multiplier = 2

/decl/rcd_job/build_airlock
	message = "Building Airlock..."
	target_type = /turf/open/floor
	result_type = /obj/machinery/door/airlock
	cost = 10
	delay = 5 SECONDS
	needs_clear_tile = TRUE
	exosuit_power_multiplier = 2

/decl/rcd_job/build_airlock/can_work_on(atom/target, obj/item/device)
	return ..() && !isopenspace(target)

/decl/rcd_job/deconstruct_wall
	message = "Deconstructing Wall..."
	target_type = /turf/closed/wall
	result_type = /turf/open/floor/plating/metal/airless
	cost = 5
	delay = 4 SECONDS

/decl/rcd_job/deconstruct_wall/can_work_on(atom/target, obj/item/device)
	if(istype(target, /turf/closed/wall/reinforced))
		var/obj/item/rcd/rcd = device
		if(istype(rcd) && !rcd.can_deconstruct_reinforced)
			return FALSE
	return ..()

/decl/rcd_job/deconstruct_wall/exosuit
	result_type = /turf/open/floor/plating/metal

/decl/rcd_job/deconstruct_floor
	message = "Deconstructing Floor..."
	target_type = /turf/open/floor
	result_type = /turf/space
	cost = 5
	delay = 5 SECONDS

/decl/rcd_job/deconstruct_floor/can_work_on(atom/target, obj/item/device)
	return ..() && !isopenspace(target)

/decl/rcd_job/deconstruct_airlock
	message = "Deconstructing Airlock..."
	target_type = /obj/machinery/door/airlock
	cost = 10
	delay = 5 SECONDS

/decl/rcd_job/deconstruct_airlock/can_work_on(obj/machinery/door/airlock/target, obj/item/device)
	return ..() && target.can_rcd_deconstruct