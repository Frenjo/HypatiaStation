/turf/open
	var/zone/zone = null
	var/open_directions
	var/list/gas_graphic // The gas overlays that are on this turf.

/turf
	var/needs_air_update = FALSE
	var/datum/gas_mixture/air = null

// Swaps the gas overlays for new ones. This leaves any others alone, as things like floor decals are overlays too.
/turf/open/proc/set_graphic(list/new_graphic)
	for(var/old_overlay in gas_graphic)
		remove_overlay(old_overlay)
	gas_graphic = length(new_graphic) ? new_graphic.Copy() : null // The original gets changed whenever the zone's gas does.
	for(var/new_overlay in gas_graphic)
		add_overlay(new_overlay)

/turf/proc/update_air_properties()
	var/block = c_airblock(src)
	if(block & AIR_BLOCKED)
		//dbg(blocked)
		return TRUE

	#ifdef ZLEVELS
	for(var/d = 1, d < 64, d *= 2)
	#else
	for(var/d = 1, d < 16, d *= 2)
	#endif

		var/turf/unsim = get_step(src, d)

		if(!unsim)
			continue

		block = unsim.c_airblock(src)

		if(block & AIR_BLOCKED)
			//unsim.dbg(air_blocked, turn(180,d))
			continue

		var/r_block = c_airblock(unsim)

		if(r_block & AIR_BLOCKED)
			continue

		if(isopenturf(unsim))
			var/turf/open/sim = unsim
			if(global.PCair.has_valid_zone(sim))
				global.PCair.connect(sim, src)

/turf/open/update_air_properties()
	if(isnotnull(zone) && zone.invalid)
		c_copy_air()
		zone = null //Easier than iterating through the list at the zone.

	var/s_block = c_airblock(src)
	if(s_block & AIR_BLOCKED)
		#ifdef ZASDBG
		if(verbose)
			to_world("Self-blocked.")
		//dbg(blocked)
		#endif
		if(zone)
			var/zone/z = zone
			if(locate(/obj/machinery/door/airlock) in src) //Hacky, but prevents normal airlocks from rebuilding zones all the time
				z.remove(src)
			else
				z.rebuild()

		return TRUE

	var/previously_open = open_directions
	open_directions = 0

	var/list/postponed
	#ifdef ZLEVELS
	for(var/d in GLOBL.cardinalz)
	#else
	for(var/d in GLOBL.cardinal)
	#endif

		var/turf/unsim = get_step(src, d)

		if(!unsim) //edge of map
			continue

		var/block = unsim.c_airblock(src)
		if(block & AIR_BLOCKED)
			#ifdef ZASDBG
			if(verbose)
				to_world("[d] is blocked.")
			//unsim.dbg(air_blocked, turn(180,d))
			#endif

			continue

		var/r_block = c_airblock(unsim)
		if(r_block & AIR_BLOCKED)
			#ifdef ZASDBG
			if(verbose)
				to_world("[d] is blocked.")
			//dbg(air_blocked, d)
			#endif

			//Check that our zone hasn't been cut off recently.
			//This happens when windows move or are constructed. We need to rebuild.
			if((previously_open & d) && isopenturf(unsim))
				var/turf/open/sim = unsim
				if(zone && sim.zone == zone) // Neither of them have one if they've only just been created.
					zone.rebuild()
					return

			continue

		open_directions |= d

		if(isopenturf(unsim))
			var/turf/open/sim = unsim
			sim.open_directions |= GLOBL.reverse_dir[d]

			if(global.PCair.has_valid_zone(sim))
				//Might have assigned a zone, since this happens for each direction.
				if(!zone)
					//if((block & ZONE_BLOCKED) || (r_block & ZONE_BLOCKED && !(s_block & ZONE_BLOCKED)))
					if(((block & ZONE_BLOCKED) && !(r_block & ZONE_BLOCKED)) || (r_block & ZONE_BLOCKED && !(s_block & ZONE_BLOCKED)))
						#ifdef ZASDBG
						if(verbose)
							to_world("[d] is zone blocked.")
						//dbg(zone_blocked, d)
						#endif

						//Postpone this tile rather than exit, since a connection can still be made.
						if(!postponed)
							postponed = list()
						postponed.Add(sim)

					else
						sim.zone.add(src)

						#ifdef ZASDBG
						dbg(assigned)
						if(verbose)
							to_world("Added to [zone]")
						#endif

				else if(sim.zone != zone)
					#ifdef ZASDBG
					if(verbose)
						to_world("Connecting to [sim.zone]")
					#endif

					global.PCair.connect(src, sim)

			#ifdef ZASDBG
				else if(verbose)
					to_world("[d] has same zone.")

			else if(verbose)
				to_world("[d] has invalid zone.")
			#endif

		else
			//Postponing connections to tiles until a zone is assured.
			if(!postponed)
				postponed = list()
			postponed.Add(unsim)

	if(!global.PCair.has_valid_zone(src)) //Still no zone, make a new one.
		var/zone/newzone = new /zone()
		newzone.add(src)

	#ifdef ZASDBG
		dbg(created)

	ASSERT(zone)
	#endif

	//At this point, a zone should have happened. If it hasn't, don't add more checks, fix the bug.

	for(var/turf/T in postponed)
		global.PCair.connect(src, T)

/turf/proc/post_update_air_properties()
	connections?.update_all()

/turf/assume_air(datum/gas_mixture/giver) //use this for machines to adjust air
	return FALSE

/turf/proc/assume_gas(gas_type, moles, temp = 0)
	return FALSE

/turf/return_air()
	// Create gas mixture to hold data for passing.
	var/datum/gas_mixture/GM = new /datum/gas_mixture()
	GM.temperature = temperature
	GM.update_values()
	return GM

/turf/open/return_air()
	var/datum/gas_mixture/GM = ..()
	if(isnotnull(initial_gases))
		GM.gas = initial_gases.Copy()
	GM.update_values()
	return GM

/turf/remove_air(amount as num)
	var/datum/gas_mixture/GM = return_air()
	return GM.remove(amount)

/turf/open/assume_air(datum/gas_mixture/giver)
	var/datum/gas_mixture/my_air = return_air()
	my_air.merge(giver)

/turf/open/assume_gas(gas_type, moles, temp = null)
	var/datum/gas_mixture/my_air = return_air()

	if(isnull(temp))
		my_air.adjust_gas(gas_type, moles)
	else
		my_air.adjust_gas_temp(gas_type, moles, temp)

	return TRUE

/turf/open/remove_air(amount as num)
	var/datum/gas_mixture/my_air = return_air()
	return my_air.remove(amount)

/turf/open/return_air()
	if(zone)
		if(!zone.invalid)
			global.PCair.mark_zone_update(zone)
			return zone.air
		else
			if(isnull(air))
				make_air()
			c_copy_air()
			return air
	else
		if(isnull(air))
			make_air()
		return air

/turf/proc/make_air()
	air = new /datum/gas_mixture()
	air.temperature = temperature
	air.update_values()

/turf/open/make_air()
	..()
	if(isnotnull(initial_gases))
		air.gas = initial_gases.Copy()
	air.update_values()

/turf/open/proc/c_copy_air()
	if(isnull(air))
		air = new /datum/gas_mixture()
	air.copy_from(zone.air)
	air.group_multiplier = 1