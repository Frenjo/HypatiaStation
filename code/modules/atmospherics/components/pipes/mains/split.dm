/obj/machinery/atmospherics/mains_pipe/split
	name = "mains splitter"
	desc = "A splitter for connecting to a single pipe off a mains."

	var/obj/machinery/atmospherics/pipe/mains_component/split_node
	var/obj/machinery/atmospherics/node3
	var/icon_type

/obj/machinery/atmospherics/mains_pipe/split/New()
	nodes.len = 2
	. = ..()
	initialize_mains_directions = turn(dir, 90) | turn(dir, -90)
	initialize_directions = dir // actually have a normal connection too

/obj/machinery/atmospherics/mains_pipe/split/atmos_initialise()
	node3 = find_node(dir)

	..() // Finds our nodes and connects the internal pipes to them.

	var/turf/T = loc			// hide if turf is not intact
	hide(T.intact)
	update_icon()

/obj/machinery/atmospherics/mains_pipe/split/Destroy()
	node3?.disconnect(src)
	node3 = null
	split_node = null
	return ..()

/obj/machinery/atmospherics/mains_pipe/split/disconnect(obj/machinery/atmospherics/reference)
	if(reference == node3)
		node3 = null
		return
	return ..()

// Passes the network through to the other side.
/obj/machinery/atmospherics/mains_pipe/split/network_expand(datum/pipe_network/new_network, obj/machinery/atmospherics/reference)
	if(reference == node3)
		return split_node.network_expand(new_network, src)
	if(reference == split_node)
		return node3?.network_expand(new_network, src)

/obj/machinery/atmospherics/mains_pipe/split/update_icon()
	icon_state = "split-[icon_type][invisibility ? "-f" : "" ]"

/obj/machinery/atmospherics/mains_pipe/split/return_network(A)
	return split_node.return_network(A)


/obj/machinery/atmospherics/mains_pipe/split/supply
	name = "mains supply splitter"
	icon_type = "supply"

/obj/machinery/atmospherics/mains_pipe/split/supply/New()
	. = ..()
	split_node = supply
	split_node.is_split = TRUE

/obj/machinery/atmospherics/mains_pipe/split/supply/hidden
	level = 1
	icon_state = "split-supply-f"

/obj/machinery/atmospherics/mains_pipe/split/supply/visible
	level = 2
	icon_state = "split-supply"


/obj/machinery/atmospherics/mains_pipe/split/scrubbers
	name = "mains scrubbers splitter"
	icon_type = "scrubbers"

/obj/machinery/atmospherics/mains_pipe/split/scrubbers/New()
	. = ..()
	split_node = scrubbers
	split_node.is_split = TRUE

/obj/machinery/atmospherics/mains_pipe/split/scrubbers/hidden
	level = 1
	icon_state = "split-scrubbers-f"

/obj/machinery/atmospherics/mains_pipe/split/scrubbers/visible
	level = 2
	icon_state = "split-scrubbers"


/obj/machinery/atmospherics/mains_pipe/split/aux
	name = "mains aux splitter"
	icon_type = "aux"

/obj/machinery/atmospherics/mains_pipe/split/aux/New()
	. = ..()
	split_node = aux
	split_node.is_split = TRUE

/obj/machinery/atmospherics/mains_pipe/split/aux/hidden
	level = 1
	icon_state = "split-aux-f"

/obj/machinery/atmospherics/mains_pipe/split/aux/visible
	level = 2
	icon_state = "split-aux"


/obj/machinery/atmospherics/mains_pipe/split3
	name = "triple mains splitter"
	desc = "A splitter for connecting to the 3 pipes on a mainline."

	var/obj/machinery/atmospherics/supply_node
	var/obj/machinery/atmospherics/scrubbers_node
	var/obj/machinery/atmospherics/aux_node

/obj/machinery/atmospherics/mains_pipe/split3/New()
	nodes.len = 1
	. = ..()
	initialize_mains_directions = dir
	initialize_directions = GLOBL.cardinal & ~dir // actually have a normal connection too
	supply.is_split = TRUE
	scrubbers.is_split = TRUE
	aux.is_split = TRUE

/obj/machinery/atmospherics/mains_pipe/split3/atmos_initialise()
	if(dir & (NORTH|SOUTH))
		supply_node = find_node(EAST)
		scrubbers_node = find_node(WEST)
	else
		supply_node = find_node(SOUTH)
		scrubbers_node = find_node(NORTH)
	aux_node = find_node(turn(dir, 180))

	..() // Finds our nodes and connects the internal pipes to them.

	var/turf/T = loc			// hide if turf is not intact
	hide(T.intact)
	update_icon()

/obj/machinery/atmospherics/mains_pipe/split3/Destroy()
	supply_node?.disconnect(src)
	supply_node = null
	scrubbers_node?.disconnect(src)
	scrubbers_node = null
	aux_node?.disconnect(src)
	aux_node = null
	return ..()

/obj/machinery/atmospherics/mains_pipe/split3/disconnect(obj/machinery/atmospherics/reference)
	if(reference == supply_node)
		supply_node = null
	else if(reference == scrubbers_node)
		scrubbers_node = null
	else if(reference == aux_node)
		aux_node = null
	else
		return ..()

// Passes the network through to the other side.
/obj/machinery/atmospherics/mains_pipe/split3/network_expand(datum/pipe_network/new_network, obj/machinery/atmospherics/reference)
	if(reference == supply_node)
		return supply.network_expand(new_network, src)
	if(reference == scrubbers_node)
		return scrubbers.network_expand(new_network, src)
	if(reference == aux_node)
		return aux.network_expand(new_network, src)
	if(reference == supply)
		return supply_node?.network_expand(new_network, src)
	if(reference == scrubbers)
		return scrubbers_node?.network_expand(new_network, src)
	if(reference == aux)
		return aux_node?.network_expand(new_network, src)

/obj/machinery/atmospherics/mains_pipe/split3/update_icon()
	icon_state = "split-t[invisibility ? "-f" : "" ]"

/obj/machinery/atmospherics/mains_pipe/split3/return_network(obj/machinery/atmospherics/reference)
	var/obj/machinery/atmospherics/A = supply_node.return_network(reference)
	if(isnull(A))
		A = scrubbers_node.return_network(reference)
	if(isnull(A))
		A = aux_node.return_network(reference)

	return A

/obj/machinery/atmospherics/mains_pipe/split3/hidden
	level = 1
	icon_state = "split-t-f"

/obj/machinery/atmospherics/mains_pipe/split3/visible
	level = 2
	icon_state = "split-t"