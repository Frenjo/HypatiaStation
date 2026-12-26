/obj/machinery/atmospherics/unary
	dir = SOUTH
	initialize_directions = SOUTH
	layer = TURF_LAYER + 0.1

	var/datum/gas_mixture/air_contents

	var/obj/machinery/atmospherics/node

	var/datum/pipe_network/network

/obj/machinery/atmospherics/unary/initialise()
	. = ..()
	if(newly_built)
		set_dir(find_pipe_dir() || dir)
	initialize_directions = dir
	air_contents = new /datum/gas_mixture()

	air_contents.volume = 200

/obj/machinery/atmospherics/unary/late_initialise()
	. = ..()
	if(newly_built) // Nothing next to this knows that it's here yet.
		connect_to_neighbours()

// Any of these with a maintenance panel can be turned to face another pipe while it's open.
/obj/machinery/atmospherics/unary/attack_tool(obj/item/tool, mob/user)
	if(panel_open && iswrench(tool))
		var/new_dir = find_pipe_dir()
		if(isnull(new_dir))
			to_chat(user, SPAN_WARNING("There are no pipes facing \the [src]."))
			return TRUE
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, message = SPAN_INFO("You turn \the [src] to face the pipe.")))
			turn_to(new_dir)
		return TRUE

	return ..()

// Returns the next direction clockwise which has a pipe facing this, or null if there aren't any.
/obj/machinery/atmospherics/unary/proc/find_pipe_dir()
	var/new_dir = dir
	for(var/i in 1 to 4)
		new_dir = turn(new_dir, -90)
		for(var/obj/machinery/atmospherics/target in get_step(src, new_dir))
			if(target.initialize_directions & turn(new_dir, 180))
				return new_dir
	return null

// Disconnects this from whatever it's connected to, then connects it to whatever's in the provided direction.
/obj/machinery/atmospherics/unary/proc/turn_to(new_dir)
	if(isnotnull(node))
		node.disconnect(src)
		disconnect(node)
	set_dir(new_dir)
	initialize_directions = dir
	connect_to_neighbours()

/obj/machinery/atmospherics/unary/get_nodes()
	return list(node)

/obj/machinery/atmospherics/unary/atmos_initialise()
	if(isnotnull(node))
		return

	var/node_connect = dir

	for(var/obj/machinery/atmospherics/target in get_step(src, node_connect))
		if(target.initialize_directions & get_dir(target, src))
			node = target
			break

	update_icon()

/obj/machinery/atmospherics/unary/Destroy()
	QDEL_NULL(air_contents)
	if(isnotnull(node))
		node.disconnect(src)
		node = null
		QDEL_NULL(network)

	return ..()

// Housekeeping and pipe network stuff below
/obj/machinery/atmospherics/unary/network_expand(datum/pipe_network/new_network, obj/machinery/atmospherics/pipe/reference)
	if(reference == node)
		network = new_network

	if(new_network.normal_members.Find(src))
		return FALSE

	new_network.normal_members.Add(src)

	return null

/obj/machinery/atmospherics/unary/build_network()
	if(isnull(network) && isnotnull(node))
		network = new /datum/pipe_network()
		network.normal_members.Add(src)
		network.build_network(node, src)

/obj/machinery/atmospherics/unary/return_network(obj/machinery/atmospherics/reference)
	build_network()

	if(reference == node)
		return network

	return null

/obj/machinery/atmospherics/unary/reassign_network(datum/pipe_network/old_network, datum/pipe_network/new_network)
	if(network == old_network)
		network = new_network

	return TRUE

/obj/machinery/atmospherics/unary/return_network_air(datum/pipe_network/reference)
	var/list/results = list()

	if(network == reference)
		results.Add(air_contents)

	return results

/obj/machinery/atmospherics/unary/disconnect(obj/machinery/atmospherics/reference)
	if(reference == node)
		qdel(network)
		node = null

	return null

/obj/machinery/atmospherics/unary/proc/broadcast_status()
	return