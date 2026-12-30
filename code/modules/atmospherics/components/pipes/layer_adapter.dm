/*
 * Layer Adapter
 *
 * Joins together pipes from every layer, on both sides of it.
 */
/obj/machinery/atmospherics/pipe/layer_adapter
	name = "layer adapter"
	desc = "A wide pipe that joins pipes on different layers together."
	icon = 'icons/obj/pipes/manifold.dmi'
	icon_state = "layer_adapter_map" // Shows pipes from every layer on maps, update_icon() replaces it.

	volume = 200

	dir = NORTH
	initialize_directions = NORTH | SOUTH
	level = 1

	joins_layers = TRUE

	var/list/obj/machinery/atmospherics/nodes = list()

/obj/machinery/atmospherics/pipe/layer_adapter/initialise()
	. = ..()
	initialize_directions = dir | turn(dir, 180)

/obj/machinery/atmospherics/pipe/layer_adapter/atmos_initialise()
	nodes = list()
	for(var/direction in get_node_directions(initialize_directions))
		nodes += find_nodes(direction)

	var/turf/T = loc
	hide(T.intact)

/obj/machinery/atmospherics/pipe/layer_adapter/Destroy()
	for_no_type_check(var/obj/machinery/atmospherics/node, nodes)
		node.disconnect(src)
	nodes.Cut()
	return ..()

/obj/machinery/atmospherics/pipe/layer_adapter/pipeline_expansion()
	return nodes

/obj/machinery/atmospherics/pipe/layer_adapter/disconnect(obj/machinery/atmospherics/reference)
	if(!(reference in nodes))
		return

	if(istype(reference, /obj/machinery/atmospherics/pipe))
		qdel(parent)
	nodes -= reference
	update_icon()

// Shows a stub for each pipe that's connected.
/obj/machinery/atmospherics/pipe/layer_adapter/update_icon()
	icon_state = "layer_adapter"
	cut_overlays()
	var/list/stubs = list()
	for_no_type_check(var/obj/machinery/atmospherics/node, nodes)
		stubs += get_pipe_stub(icon, "layer_adapter_[node.pipe_layer]", get_dir(src, node))
	add_overlay(stubs)