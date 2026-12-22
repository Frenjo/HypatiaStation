// Adds turfs to this area, along with any machines on them.
/area/proc/take_turfs(list/turf/turfs)
	for_no_type_check(var/turf/T, turfs)
		var/area/old_area = T.loc
		old_area.turf_list?.Remove(T)
		contents.Add(T)
		turf_list?.Add(T)
		for(var/obj/machinery/machine in T)
			if(machine.update_area())
				machine.power_change()

// Returns the direction that a shuttle travels in while it's in this area, or null if this isn't a transit area.
/area/proc/get_transit_direction()
	if(!ispath(base_turf, /turf/space/transit))
		return null

	var/turf/space/transit/transit_turf = base_turf
	return GLOBL.reverse_dir[initial(transit_turf.pushdirection)]

/area/proc/move_contents_to(area/A, turftoleave = null)
	//Takes: Area. Optional: turf type to leave behind.
	//Returns: Nothing.
	//Notes: Attempts to move the contents of one area to another area.
	//		Movement based on lower left corner. Tiles that do not fit
	//		into the new area will not be moved.
	if(isnull(A) || isnull(src))
		return FALSE

	var/list/turf/turfs_src = get_area_turfs(src.type)
	var/list/turf/turfs_trg = get_area_turfs(A.type)

	if(!length(turfs_src) || !length(turfs_trg))
		return FALSE

	//figure out a suitable origin - this assumes the shuttle areas are the exact same size and shape
	//might be worth doing this with a shuttle core object instead of areas, in the future
	var/src_min_x = 0
	var/src_min_y = 0
	for_no_type_check(var/turf/T, turfs_src)
		if(T.x < src_min_x || !src_min_x)
			src_min_x	= T.x
		if(T.y < src_min_y || !src_min_y)
			src_min_y	= T.y

	var/trg_z = 0 //multilevel shuttles are not supported, unfortunately
	var/trg_min_x = 0
	var/trg_min_y = 0
	for_no_type_check(var/turf/T, turfs_trg)
		if(!trg_z)
			trg_z = T.z
		if(T.x < trg_min_x || !trg_min_x)
			trg_min_x	= T.x
		if(T.y < trg_min_y || !trg_min_y)
			trg_min_y	= T.y

	//obtain all the source turfs and their relative coords,
	//then use that to find corresponding targets
	for_no_type_check(var/turf/source, turfs_src)
		var/x_pos = (source.x - src_min_x)
		var/y_pos = (source.y - src_min_y)

		var/turf/target = locate(trg_min_x + x_pos, trg_min_y + y_pos, trg_z)
		if(isnull(target) || target.loc != A)
			continue

		transport_turf_contents(source, target)

	//change the old turfs
	for_no_type_check(var/turf/source, turfs_src)
		if(turftoleave)
			source.change_turf(turftoleave)
		else
			source.change_turf(get_base_turf_by_area(source))

	//fixes lighting issue caused by turf

/area/proc/copy_contents_to(area/A , platingRequired = 0)
	//Takes: Area. Optional: If it should copy to areas that don't have plating
	//Returns: Nothing.
	//Notes: Attempts to move the contents of one area to another area.
	//		Movement based on lower left corner. Tiles that do not fit
	//		into the new area will not be moved.
	if(isnull(A) || isnull(src))
		return 0

	var/list/turf/turfs_src = get_area_turfs(src.type)
	var/list/turf/turfs_trg = get_area_turfs(A.type)

	var/src_min_x = 0
	var/src_min_y = 0
	for_no_type_check(var/turf/T, turfs_src)
		if(T.x < src_min_x || !src_min_x)
			src_min_x	= T.x
		if(T.y < src_min_y || !src_min_y)
			src_min_y	= T.y

	var/trg_min_x = 0
	var/trg_min_y = 0
	for_no_type_check(var/turf/T, turfs_trg)
		if(T.x < trg_min_x || !trg_min_x)
			trg_min_x	= T.x
		if(T.y < trg_min_y || !trg_min_y)
			trg_min_y	= T.y

	var/alist/refined_src = alist()
	for_no_type_check(var/turf/T, turfs_src)
		refined_src[T] = vector(T.x - src_min_x, T.y - src_min_y)

	var/alist/refined_trg = alist()
	for_no_type_check(var/turf/T, turfs_trg)
		refined_trg[T] = vector(T.x - trg_min_x, T.y - trg_min_y)

	var/list/toupdate = list()

	var/list/copiedobjs = list()

	// These belong to each turf, and change_turf() has already set them up.
	var/static/list/uncopyable_turf_vars = list(
		"x", "y", "z", "contents", "luminosity",
		"light", "light_sources", "affecting_lights", "lighting_overlay", "corners", "lighting_corners_initialised", "has_opaque_atom",
		"air", "zone", "connections", "open_directions", "gas_graphic", "needs_air_update", "fire"
	)

	for_no_type_check(var/turf/T, refined_src)
		var/vector/C_src = refined_src[T]
		for_no_type_check(var/turf/B, refined_trg)
			var/vector/C_trg = refined_trg[B]
			if(C_src.x == C_trg.x && C_src.y == C_trg.y)
				var/old_dir1 = T.dir
				var/old_icon_state1 = T.icon_state
				var/old_icon1 = T.icon

				if(platingRequired && isspace(B))
					break

				var/turf/X = B.change_turf(T.type)
				X.set_dir(old_dir1)
				X.icon_state = old_icon_state1
				X.icon = old_icon1 //Shuttle floors are in shuttle.dmi while the defaults are floors.dmi

				var/list/objs = list()
				var/list/newobjs = list()
				var/list/mobs = list()
				var/list/newmobs = list()

				for(var/obj/O in T)
					if(!isobj(O))
						continue
					objs.Add(O)

				for(var/obj/O in objs)
					newobjs.Add(DuplicateObject(O, TRUE))

				for(var/obj/O in newobjs)
					O.forceMove(X)

				for(var/mob/M in T)
					if(!ismob(M) || isaieye(M))
						continue // If we need to check for more mobs, I'll add a variable
					mobs.Add(M)

				for(var/mob/M in mobs)
					newmobs.Add(DuplicateObject(M, TRUE))

				for(var/mob/M in newmobs)
					M.forceMove(X)

				copiedobjs.Add(newobjs)
				copiedobjs.Add(newmobs)

				for(var/V in T.vars)
					if(!(V in GLOBL.uncopyable_vars) && !(V in uncopyable_turf_vars))
						X.vars[V] = T.vars[V]

				toupdate.Add(X)

				refined_src.Remove(T)
				refined_trg.Remove(B)
				break

	if(length(toupdate))
		for(var/turf/open/T1 in toupdate)
			for(var/obj/machinery/door/door in T1)
				door.update_nearby_tiles(TRUE)

	return copiedobjs