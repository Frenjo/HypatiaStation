////////////////////////////
// parent class for pipes //
////////////////////////////
/obj/machinery/atmospherics/pipe/zpipe
		icon = 'icons/obj/structures/structures.dmi'

		volume = 70

		dir = SOUTH
		initialize_directions = SOUTH

		alert_pressure = 55 * ONE_ATMOSPHERE

		level = 1

		var/obj/machinery/atmospherics/node1	//connection on the same Z
		var/obj/machinery/atmospherics/node2	//connection on the other Z

		var/minimum_temperature_difference = 300
		var/thermal_conductivity = 0 //WALL_HEAT_TRANSFER_COEFFICIENT No

		var/maximum_pressure = 70 * ONE_ATMOSPHERE
		var/fatigue_pressure = 55 * ONE_ATMOSPHERE

/obj/machinery/atmospherics/pipe/zpipe/initialise()
	. = ..()
	switch(dir)
		if(SOUTH)
			initialize_directions = SOUTH
		if(NORTH)
			initialize_directions = NORTH
		if(WEST)
			initialize_directions = WEST
		if(EAST)
			initialize_directions = EAST
		if(NORTHEAST)
			initialize_directions = NORTH
		if(NORTHWEST)
			initialize_directions = WEST
		if(SOUTHEAST)
			initialize_directions = EAST
		if(SOUTHWEST)
			initialize_directions = SOUTH

/obj/machinery/atmospherics/pipe/zpipe/atmos_initialise()
	node1 = find_node(initialize_directions)

	var/obj/effect/landmark/zcontroller/controller = locate() in locate(1, 1, z)
	if(isnotnull(controller))
		node2 = find_linked_pipe(controller)

	var/turf/T = loc // hide if turf is not intact
	hide(T.intact)

// Returns the pipe on another level that this connects to, which depends on whether this goes up or down.
/obj/machinery/atmospherics/pipe/zpipe/proc/find_linked_pipe(obj/effect/landmark/zcontroller/controller)
	RETURN_TYPE(/obj/machinery/atmospherics/pipe/zpipe)

	return null

/obj/machinery/atmospherics/pipe/zpipe/check_pressure(pressure)
	var/datum/gas_mixture/environment = loc.return_air()

	var/pressure_difference = pressure - environment.return_pressure()

	if(pressure_difference > maximum_pressure)
		burst()

	else if(pressure_difference > fatigue_pressure)
		//TODO: leak to turf, doing pfshhhhh
		if(prob(5))
			burst()

	else return TRUE

/obj/machinery/atmospherics/pipe/zpipe/Destroy()
	node1?.disconnect(src)
	node1 = null
	node2?.disconnect(src)
	node2 = null
	return ..()

/obj/machinery/atmospherics/pipe/zpipe/pipeline_expansion()
	return list(node1, node2)

/obj/machinery/atmospherics/pipe/zpipe/update_icon()
	return

/obj/machinery/atmospherics/pipe/zpipe/disconnect(obj/machinery/atmospherics/reference)
	if(reference == node1)
		if(istype(node1, /obj/machinery/atmospherics/pipe))
			qdel(parent)
		node1 = null

	if(reference == node2)
		if(istype(node2, /obj/machinery/atmospherics/pipe))
			qdel(parent)
		node2 = null

	return null

/obj/machinery/atmospherics/pipe/zpipe/proc/burst()
	src.visible_message(SPAN_DANGER("[src] bursts!"))
	playsound(src, 'sound/effects/bang.ogg', 25, 1)
	make_smoke(1, FALSE, loc, 0)
	qdel(src)

/////////////////////////
// the elusive up pipe //
/////////////////////////
/obj/machinery/atmospherics/pipe/zpipe/up
	icon_state = "up"

	name = "upwards pipe"
	desc = "A pipe segment to connect upwards."

// Returns the downwards pipe on the level above that this connects to, or null if there isn't one.
/obj/machinery/atmospherics/pipe/zpipe/up/find_linked_pipe(obj/effect/landmark/zcontroller/controller)
	if(controller.up)
		return find_pipe_on_layer(locate(x, y, controller.up_target), pipe_layer, /obj/machinery/atmospherics/pipe/zpipe/down)

///////////////////////
// and the down pipe //
///////////////////////
/obj/machinery/atmospherics/pipe/zpipe/down
	icon_state = "down"

	name = "downwards pipe"
	desc = "A pipe segment to connect downwards."

// Returns the upwards pipe on the level below that this connects to, or null if there isn't one.
/obj/machinery/atmospherics/pipe/zpipe/down/find_linked_pipe(obj/effect/landmark/zcontroller/controller)
	if(controller.down)
		return find_pipe_on_layer(locate(x, y, controller.down_target), pipe_layer, /obj/machinery/atmospherics/pipe/zpipe/up)