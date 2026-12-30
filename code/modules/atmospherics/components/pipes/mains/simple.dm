/obj/machinery/atmospherics/mains_pipe/simple
	name = "mains pipe"
	desc = "A one meter section of 3-line mains pipe"
	dir = SOUTH
	initialize_mains_directions = SOUTH|NORTH

/obj/machinery/atmospherics/mains_pipe/simple/New()
	nodes.len = 2
	. = ..()
	switch(dir)
		if(SOUTH, NORTH)
			initialize_mains_directions = SOUTH|NORTH
		if(EAST, WEST)
			initialize_mains_directions = EAST|WEST
		if(NORTHEAST)
			initialize_mains_directions = NORTH|EAST
		if(NORTHWEST)
			initialize_mains_directions = NORTH|WEST
		if(SOUTHEAST)
			initialize_mains_directions = SOUTH|EAST
		if(SOUTHWEST)
			initialize_mains_directions = SOUTH|WEST

/obj/machinery/atmospherics/mains_pipe/simple/atmos_initialise()
	normalise_dir()
	..() // Finds our nodes and connects the internal pipes to them.

	var/turf/T = loc			// hide if turf is not intact
	hide(T.intact)
	update_icon()

/obj/machinery/atmospherics/mains_pipe/simple/update_icon()
	if(nodes[1] && nodes[2])
		icon_state = "intact[invisibility ? "-f" : "" ]"

		//var/node1_direction = get_dir(src, node1)
		//var/node2_direction = get_dir(src, node2)

		//dir = node1_direction|node2_direction

	else
		if(!nodes[1] && !nodes[2])
			qdel(src) //TODO: silent deleting looks weird
			return
		var/have_node1 = nodes[1] ? 1 : 0
		var/have_node2 = nodes[2] ? 1 : 0
		icon_state = "exposed[have_node1][have_node2][invisibility ? "-f" : "" ]"

/obj/machinery/atmospherics/mains_pipe/simple/hidden
	level = 1
	icon_state = "intact-f"

/obj/machinery/atmospherics/mains_pipe/simple/visible
	level = 2
	icon_state = "intact"