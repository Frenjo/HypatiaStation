// Originally from code/WorkInProgress/Tastyfish/mainspipe.dm.
// Moved on 31/12/2021. -Frenjo

// Internal pipe, don't actually place or use these.
/obj/machinery/atmospherics/pipe/mains_component
	var/obj/machinery/atmospherics/mains_pipe/parent_pipe = null
	var/list/nodes = list()

	// Whether our parent pipe is a splitter which joins us to a normal pipe.
	var/is_split = FALSE

/obj/machinery/atmospherics/pipe/mains_component/New(loc)
	. = ..(loc)
	parent_pipe = loc

/obj/machinery/atmospherics/pipe/mains_component/Destroy()
	parent_pipe = null
	nodes.Cut()
	return ..()

/obj/machinery/atmospherics/pipe/mains_component/check_pressure(pressure)
	var/datum/gas_mixture/environment = loc.loc.return_air()
	var/pressure_difference = pressure - environment.return_pressure()
	if(pressure_difference > parent_pipe.maximum_pressure)
		mains_burst()

	else if(pressure_difference > parent_pipe.fatigue_pressure)
		//TODO: leak to turf, doing pfshhhhh
		if(prob(5))
			mains_burst()

	else
		return TRUE

// Splitters include themselves so that networks can expand through them to whatever is on the other side.
/obj/machinery/atmospherics/pipe/mains_component/pipeline_expansion()
	return is_split ? nodes + parent_pipe : nodes

/obj/machinery/atmospherics/pipe/mains_component/disconnect(obj/machinery/atmospherics/reference)
	var/index = nodes.Find(reference)
	if(!index)
		return
	// The list has to stay the same length as each index is for a specific direction.
	nodes[index] = null
	qdel(parent)

/obj/machinery/atmospherics/pipe/mains_component/proc/mains_burst()
	parent_pipe.burst()

// Standard mains pipes.
/obj/machinery/atmospherics/mains_pipe
	icon = 'icons/obj/pipes/mains.dmi'
	layer = 2.4 //under wires with their 2.5

	var/volume = 0

	var/initialize_mains_directions = 0

	var/list/nodes = list()
	var/obj/machinery/atmospherics/pipe/mains_component/supply
	var/obj/machinery/atmospherics/pipe/mains_component/scrubbers
	var/obj/machinery/atmospherics/pipe/mains_component/aux

	var/minimum_temperature_difference = 300
	var/thermal_conductivity = 0 //WALL_HEAT_TRANSFER_COEFFICIENT No

	var/maximum_pressure = 70 * ONE_ATMOSPHERE
	var/fatigue_pressure = 55 * ONE_ATMOSPHERE
	var/alert_pressure = 55 * ONE_ATMOSPHERE

/obj/machinery/atmospherics/mains_pipe/New()
	. = ..()

	supply = new /obj/machinery/atmospherics/pipe/mains_component(src)
	supply.volume = volume
	supply.nodes.len = length(nodes)

	scrubbers = new /obj/machinery/atmospherics/pipe/mains_component(src)
	scrubbers.volume = volume
	scrubbers.nodes.len = length(nodes)

	aux = new /obj/machinery/atmospherics/pipe/mains_component(src)
	aux.volume = volume
	aux.nodes.len = length(nodes)

// The internal pipes build the networks, so there's nothing to do here.
/obj/machinery/atmospherics/mains_pipe/process()
	return PROCESS_KILL

// Finds the mains pipes that this connects to, in the same order as get_node_directions().
/obj/machinery/atmospherics/mains_pipe/proc/find_mains_nodes()
	var/list/node_directions = get_node_directions(initialize_mains_directions)
	for(var/i in 1 to length(nodes))
		nodes[i] = find_mains_node(node_directions[i])

// The same as find_node(), but for the ends which connect to other mains pipes.
/obj/machinery/atmospherics/mains_pipe/proc/find_mains_node(direction)
	RETURN_TYPE(/obj/machinery/atmospherics/mains_pipe)

	for(var/obj/machinery/atmospherics/mains_pipe/target in get_step(src, direction))
		if(target.initialize_mains_directions & get_dir(target, src))
			return target
	return null

/obj/machinery/atmospherics/mains_pipe/atmos_initialise()
	. = ..()
	find_mains_nodes()
	for(var/i in 1 to length(nodes))
		var/obj/machinery/atmospherics/mains_pipe/node = nodes[i]
		if(isnotnull(node))
			supply.nodes[i] = node.supply
			scrubbers.nodes[i] = node.scrubbers
			aux.nodes[i] = node.aux

/obj/machinery/atmospherics/mains_pipe/Destroy()
	for(var/obj/machinery/atmospherics/mains_pipe/node in nodes)
		node.disconnect(src)
	for(var/i in 1 to length(nodes))
		nodes[i] = null
	QDEL_NULL(supply)
	QDEL_NULL(scrubbers)
	QDEL_NULL(aux)
	return ..()

/obj/machinery/atmospherics/mains_pipe/hide(i)
	if(level == 1 && isopenturf(loc))
		invisibility = i ? 101 : 0
	update_icon()

/obj/machinery/atmospherics/mains_pipe/proc/burst()
	for(var/obj/machinery/atmospherics/pipe/mains_component/pipe in contents)
		burst()

/obj/machinery/atmospherics/mains_pipe/proc/check_pressure(pressure)
	var/datum/gas_mixture/environment = loc.return_air()
	var/pressure_difference = pressure - environment.return_pressure()
	if(pressure_difference > maximum_pressure)
		burst()

	else if(pressure_difference > fatigue_pressure)
		//TODO: leak to turf, doing pfshhhhh
		if(prob(5))
			burst()

	else
		return TRUE

/obj/machinery/atmospherics/mains_pipe/disconnect(obj/machinery/atmospherics/reference)
	var/index = nodes.Find(reference)
	if(!index)
		return

	var/obj/machinery/atmospherics/mains_pipe/node = reference
	nodes[index] = null
	supply.disconnect(node.supply)
	scrubbers.disconnect(node.scrubbers)
	aux.disconnect(node.aux)
	update_icon()