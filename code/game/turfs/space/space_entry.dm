// Ported from unstable r355
/turf/space/Entered(atom/movable/A)
	if(movement_disabled)
		FEEDBACK_MOVEMENT_ADMIN_DISABLED(usr) // This is to identify lag problems.
		return
	. = ..()
	if(isnull(A) || src != A.loc)
		return

	inertial_drift(A)

	if(isnotnull(global.PCticker?.mode))
		// Okay, so let's make it so that people can travel z levels but not nuke disks!
		// if(IS_GAME_MODE(/datum/game_mode/nuclear))
		//	return
		if(isremotelevel(A.z))
			return
		if(A.x <= TRANSITIONEDGE || A.x >= (world.maxx - TRANSITIONEDGE - 1) || A.y <= TRANSITIONEDGE || A.y >= (world.maxy - TRANSITIONEDGE - 1))
			if(istype(A, /obj/effect/meteor) || istype(A, /obj/effect/space_dust))
				qdel(A)
				return

			if(istype(A, /obj/item/disk/nuclear)) // Don't let nuke disks travel Z levels  ... And moving this shit down here so it only fires when they're actually trying to change z-level.
				qdel(A) //The disk's Del() proc ensures a new one is created
				return

			var/list/disk_search = A.search_contents_for(/obj/item/disk/nuclear)
			if(!isemptylist(disk_search))
				if(isliving(A))
					var/mob/living/living = A
					if(isnotnull(living.client) && !living.stat)
						to_chat(living, SPAN_WARNING("Something you are carrying is preventing you from leaving. Don't play stupid; you know exactly what it is."))
						turn_back(living)
					else
						for(var/obj/item/disk/nuclear/N in disk_search)
							qdel(N)//Make the disk respawn it is on a clientless mob or corpse
				else
					for(var/obj/item/disk/nuclear/N in disk_search)
						qdel(N)//Make the disk respawn if it is floating on its own
				return

			// Nobody gets to spacewalk away from CentCom or the antagonist bases, they have shuttles and teleporters for that.
			if(isadminlevel(A.z))
				if(isliving(A))
					turn_back(A)
				return

			var/move_to_z = z
			var/safety = 1

			while(move_to_z == z)
				var/move_to_z_str = pickweight(GLOBL.current_map.accessible_z_levels)
				move_to_z = text2num(move_to_z_str)
				safety++
				if(safety > 10)
					break

			if(!move_to_z)
				return

			A.z = move_to_z

			if(x <= TRANSITIONEDGE)
				A.x = world.maxx - TRANSITIONEDGE - 2
				A.y = rand(TRANSITIONEDGE + 2, world.maxy - TRANSITIONEDGE - 2)

			else if(A.x >= (world.maxx - TRANSITIONEDGE - 1))
				A.x = TRANSITIONEDGE + 1
				A.y = rand(TRANSITIONEDGE + 2, world.maxy - TRANSITIONEDGE - 2)

			else if(y <= TRANSITIONEDGE)
				A.y = world.maxy - TRANSITIONEDGE -2
				A.x = rand(TRANSITIONEDGE + 2, world.maxx - TRANSITIONEDGE - 2)

			else if(A.y >= (world.maxy - TRANSITIONEDGE - 1))
				A.y = TRANSITIONEDGE + 1
				A.x = rand(TRANSITIONEDGE + 2, world.maxx - TRANSITIONEDGE - 2)

			spawn(0)
				A?.loc?.Entered(A)

// Makes somebody who's drifted too close to the edge of the map drift back the other way.
/turf/space/proc/turn_back(mob/living/drifter)
	if(drifter.x <= TRANSITIONEDGE)
		drifter.inertia_dir = EAST
	else if(drifter.x >= world.maxx - TRANSITIONEDGE)
		drifter.inertia_dir = WEST
	else if(drifter.y <= TRANSITIONEDGE)
		drifter.inertia_dir = NORTH
	else if(drifter.y >= world.maxy - TRANSITIONEDGE)
		drifter.inertia_dir = SOUTH