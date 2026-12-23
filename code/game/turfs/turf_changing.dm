/*
 * change_turf()
 * Replaces this turf with a new one of the provided type, and returns it. Any other arguments are passed to its New().
 * Every turf that's replaced or removed should go through this instead of new() or qdel(), as it's what keeps the air and lighting up to date.
 */
/turf/proc/change_turf(turf/type_path, ...)
	RETURN_TYPE(/turf)

	if(isnull(type_path))
		return

///// Z-Level Stuff ///// This makes sure that turfs are not changed to space when one side is part of a zone
	if(type_path == /turf/space)
		var/turf/controller = locate(1, 1, z)
		for(var/obj/effect/landmark/zcontroller/c in controller)
			if(c.down)
				var/turf/below = locate(x, y, c.down_target)
				if((global.PCair.has_valid_zone(below) || global.PCair.has_valid_zone(src)) && !isspace(below)) // dont make open space into space, its pointless and makes people drop out of the station
					var/turf/W = change_turf(/turf/open/floor/open)
					var/list/temp = list()
					temp.Add(W)
					c.add(temp, 3, 1) // report the new open space to the zcontroller
					return W
///// Z-Level Stuff

	var/obj/effect/fire/old_fire = fire

	var/old_opacity = opacity
	var/old_dynamic_lighting = dynamic_lighting
	var/old_affecting_lights = affecting_lights
	var/old_lighting_overlay = lighting_overlay
	var/old_corners = corners

	connections?.erase_all()

	if(isopenturf(src))
		//Yeah, we're just going to rebuild the whole thing.
		//Despite this being called a bunch during explosions,
		//the zone will only really do heavy lifting once.
		var/turf/open/S = src
		if(isnotnull(S.zone))
			S.zone.rebuild()

	// This isn't qdel() because that would leave a new space turf behind, which then has to be destroyed as well.
	Destroy()
	gc_destroyed = world.time // Stops Del() from calling Destroy() again.
	var/turf/new_turf = new type_path(arglist(list(src) + args.Copy(2)))

	if(ispath(type_path, /turf/open/floor))
		if(old_fire)
			fire = old_fire
		new_turf.RemoveLattice()
	else
		old_fire?.RemoveFire()

	global.PCair?.mark_for_update(src)

	new_turf.levelupdate()
	. = new_turf

	recalc_atom_opacity()

	if(global.PClighting?.lighting_overlays_initialised)
		// Starlight is applied to the whole map at once during startup, see /datum/process/lighting/proc/create_starlight().
		for(var/turf/space/S in RANGE_TURFS(new_turf, 1))
			S.update_starlight()

		lighting_overlay = old_lighting_overlay
		affecting_lights = old_affecting_lights
		corners = old_corners
		if(old_opacity != opacity || dynamic_lighting != old_dynamic_lighting)
			reconsider_lights()
		if(dynamic_lighting != old_dynamic_lighting)
			if(dynamic_lighting)
				lighting_build_overlay()
			else
				lighting_clear_overlay()

/turf/proc/transport_properties_from(turf/other)
	if(!istype(other, src.type))
		return FALSE

	set_dir(other.dir)
	icon_state = other.icon_state
	icon = other.icon
	overlays = other.overlays.Copy()
	underlays = other.underlays.Copy()
	return TRUE

//I would name this copy_from() but we remove the other turf from their air zone for some reason
/turf/open/transport_properties_from(turf/open/other)
	if(!..())
		return FALSE

	gas_graphic = other.gas_graphic // These came across with the other overlays, so they need to be removable.
	if(other.zone)
		if(isnull(air))
			make_air()
		air.copy_from(other.zone.air)
		other.zone.remove(other)
	return TRUE

//No idea why resetting the base appearence from New() isn't enough, but without this it doesn't work
/turf/closed/wall/shuttle/corner/exterior/transport_properties_from(turf/open/other)
	. = ..()
	reset_base_appearance()

/turf/proc/ReplaceWithLattice()
	change_turf(get_base_turf_by_area(GET_AREA(src)))
	new /obj/structure/lattice(locate(x, y, z))

// Removes all signs of lattice on the pos of the turf -Donkieyo
/turf/proc/RemoveLattice()
	var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
	if(isnotnull(L))
		qdel(L)