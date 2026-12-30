// Three-way.
/obj/machinery/atmospherics/mains_pipe/manifold
	name = "mains manifold pipe"
	desc = "A manifold composed of mains pipes"
	dir = SOUTH
	initialize_mains_directions = EAST|NORTH|WEST
	volume = 105

/obj/machinery/atmospherics/mains_pipe/manifold/New()
	nodes.len = 3
	. = ..()
	initialize_mains_directions = (NORTH|SOUTH|EAST|WEST) & ~dir

/obj/machinery/atmospherics/mains_pipe/manifold/atmos_initialise()
	..() // Finds our nodes and connects the internal pipes to them.

	var/turf/T = loc			// hide if turf is not intact
	hide(T.intact)
	update_icon()

/obj/machinery/atmospherics/mains_pipe/manifold/update_icon()
	icon_state = "manifold[invisibility ? "-f" : "" ]"

/obj/machinery/atmospherics/mains_pipe/manifold/hidden
	level = 1
	icon_state = "manifold-f"

/obj/machinery/atmospherics/mains_pipe/manifold/visible
	level = 2
	icon_state = "manifold"

// Four-way.
/obj/machinery/atmospherics/mains_pipe/manifold4w
	name = "mains 4-way manifold pipe"
	desc = "A manifold composed of mains pipes"
	dir = SOUTH
	initialize_mains_directions = EAST|NORTH|WEST|SOUTH
	volume = 105

/obj/machinery/atmospherics/mains_pipe/manifold4w/New()
	nodes.len = 4
	. = ..()

/obj/machinery/atmospherics/mains_pipe/manifold4w/atmos_initialise()
	..() // Finds our nodes and connects the internal pipes to them.

	var/turf/T = loc			// hide if turf is not intact
	hide(T.intact)
	update_icon()

/obj/machinery/atmospherics/mains_pipe/manifold4w/update_icon()
	icon_state = "manifold4w[invisibility ? "-f" : "" ]"

/obj/machinery/atmospherics/mains_pipe/manifold4w/hidden
	level = 1
	icon_state = "manifold4w-f"

/obj/machinery/atmospherics/mains_pipe/manifold4w/visible
	level = 2
	icon_state = "manifold4w"