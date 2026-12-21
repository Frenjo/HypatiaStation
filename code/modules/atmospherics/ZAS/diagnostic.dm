/client/proc/ZoneTick()
	set category = PANEL_DEBUG
	set name = "Process Atmos"

	var/result = global.PCair.process()
	if(result)
		to_chat(src, "Sucessfully Processed.")

	else
		to_chat(src, "Failed to process! ([global.PCair.tick_progress])")

/client/proc/Zone_Info(turf/T as null|turf)
	set category = PANEL_DEBUG

	if(T)
		var/turf/open/open_turf = T
		if(istype(open_turf) && open_turf.zone)
			open_turf.zone.dbg_data(src)
		else
			to_chat(mob, "No zone here.")
			var/datum/gas_mixture/mix = T.return_air()
			to_chat(mob, "[mix.return_pressure()] kPa [mix.temperature]C")
			for(var/gas_type, gas_moles in mix.gas)
				to_chat(mob, "[gas_type]: [gas_moles]<br>")
	else
		if(zone_debug_images)
			for(var/zone, zone_image in zone_debug_images)
				images.Remove(zone_image)
			zone_debug_images = null

/client/var/list/zone_debug_images

/client/proc/Test_ZAS_Connection(turf/open/T as turf)
	set category = PANEL_DEBUG

	if(!istype(T))
		return

	var/direction_list = list(
		"North" = NORTH,
		"South" = SOUTH,
		"East" = EAST,
		"West" = WEST,
		"N/A" = null
	)
	var/direction = input(src, "What direction do you wish to test?", "Set direction") as null | anything in direction_list
	if(!direction)
		return

	if(direction == "N/A")
		if(!(T.c_airblock(T) & AIR_BLOCKED))
			to_chat(mob, "The turf can pass air! :D")
		else
			to_chat(mob, "No air passage :x")
		return

	var/turf/open/other_turf = get_step(T, direction_list[direction])
	if(!istype(other_turf))
		return

	var/t_block = T.c_airblock(other_turf)
	var/o_block = other_turf.c_airblock(T)

	if(o_block & AIR_BLOCKED)
		if(t_block & AIR_BLOCKED)
			to_chat(mob, "Neither turf can connect. :(")
		else
			to_chat(mob, "The initial turf only can connect. :\\")
	else
		if(t_block & AIR_BLOCKED)
			to_chat(mob, "The other turf can connect, but not the initial turf. :/")

		else
			to_chat(mob, "Both turfs can connect! :)")

	to_chat(mob, "Additionally, \...")

	if(o_block & ZONE_BLOCKED)
		if(t_block & ZONE_BLOCKED)
			to_chat(mob, "neither turf can merge.")
		else
			to_chat(mob, "the other turf cannot merge.")
	else
		if(t_block & ZONE_BLOCKED)
			to_chat(mob, "the initial turf cannot merge.")
		else
			to_chat(mob, "both turfs can merge.")

/*zone/proc/DebugDisplay(client/client)
	if(!istype(client))
		return

	if(!dbg_output)
		dbg_output = 1 //Don't want to be spammed when someone investigates a zone...

		if(!client.zone_debug_images)
			client.zone_debug_images = list()

		var/list/current_zone_images = list()

		for(var/turf/T in contents)
			current_zone_images.Add(image('icons/misc/debug_group.dmi', T, null, TURF_LAYER))

		for(var/turf/space/S in unsimulated_tiles)
			current_zone_images.Add(image('icons/misc/debug_space.dmi', S, null, TURF_LAYER))

		to_chat(client, "<u>Zone Air Contents</u>")
		to_chat(client, "Oxygen: [air.oxygen]")
		to_chat(client, "Nitrogen: [air.nitrogen]")
		to_chat(client, "Plasma: [air.toxins]")
		to_chat(client, "Carbon Dioxide: [air.carbon_dioxide]")
		to_chat(client, "Temperature: [air.temperature] K")
		to_chat(client, "Heat Energy: [air.temperature * air.heat_capacity()] J")
		to_chat(client, "Pressure: [air.return_pressure()] KPa")
		to_chat(client, "")
		to_chat(client, "Space Tiles: [length(unsimulated_tiles)]")
		to_chat(client, "Movable Objects: [length(movables())]")
		to_chat(client, "<u>Connections: [length(connections)]</u>")

		for(var/connection/C in connections)
			to_chat(client, "\ref[C] [C.A] --> [C.B] [(C.indirect?"Open":"Closed")]")
			current_zone_images.Add(image('icons/misc/debug_connect.dmi', C.A, null, TURF_LAYER))
			current_zone_images.Add(image('icons/misc/debug_connect.dmi', C.B, null, TURF_LAYER))

		to_chat(client, "Connected Zones:")
		for(var/zone/zone in connected_zones)
			to_chat(client, "\ref[zone] [zone] - [connected_zones[zone]] (Connected)")

		for(var/zone/zone in closed_connection_zones)
			to_chat(client, "\ref[zone] [zone] - [closed_connection_zones[zone]] (Unconnected)")

		for(var/C in connections)
			if(!istype(C,/connection))
				to_chat(client, "[C] (Not Connection!)")

		if(!client.zone_debug_images)
			client.zone_debug_images = list()
		client.zone_debug_images[src] = current_zone_images

		client.images.Add(client.zone_debug_images[src])

	else
		dbg_output = 0

		client.images.Remove(client.zone_debug_images[src])
		client.zone_debug_images.Remove(src)

	if(air_master)
		for(var/zone/Z in air_master.zones)
			if(Z.air == air && Z != src)
				var/turf/zloc = pick(Z.contents)
				to_chat(client, "\red Illegal air datum shared by: [zloc.loc.name]")*/


/*client/proc/TestZASRebuild()
	set category = PANEL_DEBUG

//	var/turf/turf = GET_TURF(mob)
	var/zone/current_zone = mob.loc:zone
	if(!current_zone)
		to_chat(src, "There is no zone there!")
		return

	var/list/current_adjacents = list()
	var/list/overlays = list()
	var/adjacent_id
	var/lowest_id

	var/list/identical_ids = list()
	var/list/turfs = current_zone.contents.Copy()
	var/current_identifier = 1

	for(var/turf/open/current in turfs)
		lowest_id = null
		current_adjacents = list()

		for(var/direction in cardinal)
			var/turf/open/adjacent = get_step(current, direction)
			if(!current.ZCanPass(adjacent))
				continue
			if(turfs.Find(adjacent))
				current_adjacents.Add(adjacent)
				adjacent_id = turfs[adjacent]

				if(adjacent_id && (!lowest_id || adjacent_id < lowest_id))
					lowest_id = adjacent_id

		if(!lowest_id)
			lowest_id = current_identifier++
			identical_ids.Add(lowest_id)
			add_overlay(image('icons/misc/debug_rebuild.dmi',, "[lowest_id]"))

		for(var/turf/open/adjacent in current_adjacents)
			adjacent_id = turfs[adjacent]
			if(adjacent_id != lowest_id)
				if(adjacent_id)
					adjacent.remove_overlay(overlays[adjacent_id])
					identical_ids[adjacent_id] = lowest_id

				turfs[adjacent] = lowest_id
				adjacent.add_overlay(overlays[lowest_id])

				sleep(5)

		if(turfs[current])
			current.remove_overlay(overlays[turfs[current]])
		turfs[current] = lowest_id
		current.add_overlay(overlays[lowest_id])
		sleep(5)

	var/list/final_arrangement = list()

	for(var/turf/open/current in turfs)
		current_identifier = identical_ids[turfs[current]]
		current.remove_overlay(overlays[turfs[current]])
		current.add_overlay(overlays[current_identifier])
		sleep(5)

		if(current_identifier > length(final_arrangement))
			final_arrangement.len = current_identifier
			final_arrangement[current_identifier] = list(current)

		else
			final_arrangement[current_identifier] += current

	//lazy but fast
	final_arrangement.Remove(null)

	to_chat(src, "There are [length(final_arrangement)] unique segments.")

	for(var/turf/current in turfs)
		current.remove_overlay(overlays)

	return final_arrangement*/

/client/proc/ZASSettings()
	set category = PANEL_DEBUG

	global.vsc.SetDefault(mob)