/*
 * Disposal Fittings
 *
 * Every kind of disposal pipe or machine that can be fastened to the floor and welded in place, or cut free again.
 * These also make up the disposal pipe dispenser's menu.
 */
/decl/disposal_fitting
	var/name = "pipe" // What this is called in messages.
	var/icon_state = null // The icon state of the finished pipe or machine.
	var/construct_icon_state = null // The icon state before it's been welded in place.
	var/constructed_path = null // What this turns into when it's welded in place.

	var/ends = 0 // The ends which connect to other disposal pipes.
	var/under_floor = TRUE // Whether this goes underneath the floor. Anything that doesn't needs a trunk below it instead.
	var/flipped_type = null // The type of fitting that this turns into when it's flipped, if it's different.

	// Where the fitting goes in the dispenser's menu. Any without an order aren't in the menu.
	var/dispenser_order = null
	var/dispenser_name = null

// Returns the icon state to use before this has been welded in place.
/decl/disposal_fitting/proc/get_construct_icon_state(anchored)
	return construct_icon_state

// Creates and returns the finished pipe or machine, in the same place as the construct that it's made from.
/decl/disposal_fitting/proc/build(obj/structure/disposalconstruct/construct)
	RETURN_TYPE(/obj)

	var/obj/built = new constructed_path(construct.loc)
	construct.transfer_fingerprints_to(built)
	return built

// Returns the type of fitting that a disposal pipe turns into when it's cut free.
/proc/get_disposal_fitting_type(obj/structure/disposalpipe/pipe)
	for_no_type_check(var/decl/disposal_fitting/pipe/fitting, GET_DECL_SUBTYPE_INSTANCES(/decl/disposal_fitting/pipe))
		if(isnotnull(fitting.icon_state) && fitting.icon_state == pipe.base_icon_state)
			return fitting.type
	return /decl/disposal_fitting/pipe/straight

/*
 * Pipes
 */
/decl/disposal_fitting/pipe/build(obj/structure/disposalconstruct/construct)
	var/obj/structure/disposalpipe/pipe = ..()
	pipe.base_icon_state = icon_state
	pipe.set_dir(construct.dir)
	pipe.dpdir = get_pipe_end_directions(construct.dir, ends)
	pipe.updateicon()
	return pipe

/decl/disposal_fitting/pipe/straight
	icon_state = "pipe-s"
	construct_icon_state = "conpipe-s"
	constructed_path = /obj/structure/disposalpipe/segment
	ends = PIPE_END_FRONT | PIPE_END_BACK

	dispenser_order = 1
	dispenser_name = "Pipe"

/decl/disposal_fitting/pipe/bent
	icon_state = "pipe-c"
	construct_icon_state = "conpipe-c"
	constructed_path = /obj/structure/disposalpipe/segment
	ends = PIPE_END_FRONT | PIPE_END_CLOCKWISE

	dispenser_order = 2
	dispenser_name = "Bent Pipe"

/decl/disposal_fitting/pipe/junction
	icon_state = "pipe-j1"
	construct_icon_state = "conpipe-j1"
	constructed_path = /obj/structure/disposalpipe/junction
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_CLOCKWISE
	flipped_type = /decl/disposal_fitting/pipe/junction/flipped

	dispenser_order = 3
	dispenser_name = "Junction"

/decl/disposal_fitting/pipe/junction/flipped
	icon_state = "pipe-j2"
	construct_icon_state = "conpipe-j2"
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_ANTICLOCKWISE
	flipped_type = /decl/disposal_fitting/pipe/junction

	dispenser_order = null

/decl/disposal_fitting/pipe/y_junction
	icon_state = "pipe-y"
	construct_icon_state = "conpipe-y"
	constructed_path = /obj/structure/disposalpipe/junction
	ends = PIPE_END_FRONT | PIPE_END_CLOCKWISE | PIPE_END_ANTICLOCKWISE

	dispenser_order = 4
	dispenser_name = "Y-Junction"

/decl/disposal_fitting/pipe/trunk
	icon_state = "pipe-t"
	construct_icon_state = "conpipe-t"
	constructed_path = /obj/structure/disposalpipe/trunk
	ends = PIPE_END_FRONT

	dispenser_order = 5
	dispenser_name = "Trunk"

/decl/disposal_fitting/pipe/sorting
	name = "sorting pipe"
	icon_state = "pipe-j1s"
	construct_icon_state = "conpipe-j1s"
	constructed_path = /obj/structure/disposalpipe/sortjunction
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_CLOCKWISE
	flipped_type = /decl/disposal_fitting/pipe/sorting/flipped

/decl/disposal_fitting/pipe/sorting/build(obj/structure/disposalconstruct/construct)
	var/obj/structure/disposalpipe/sortjunction/pipe = ..()
	pipe.updatedir()
	return pipe

/decl/disposal_fitting/pipe/sorting/flipped
	icon_state = "pipe-j2s"
	construct_icon_state = "conpipe-j2s"
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_ANTICLOCKWISE
	flipped_type = /decl/disposal_fitting/pipe/sorting

/decl/disposal_fitting/pipe/up
	icon_state = "pipe-u"
	construct_icon_state = "pipe-u"
	constructed_path = /obj/structure/disposalpipe/up
	ends = PIPE_END_FRONT

	dispenser_order = 9
	dispenser_name = "Upwards"

/decl/disposal_fitting/pipe/down
	icon_state = "pipe-d"
	construct_icon_state = "pipe-d"
	constructed_path = /obj/structure/disposalpipe/down
	ends = PIPE_END_FRONT

	dispenser_order = 10
	dispenser_name = "Downwards"

/*
 * Machines
 */
/decl/disposal_fitting/bin
	name = "disposal bin"
	icon_state = "disposal"
	construct_icon_state = "condisposal"
	constructed_path = /obj/machinery/disposal
	under_floor = FALSE

	dispenser_order = 6
	dispenser_name = "Bin"

/decl/disposal_fitting/bin/get_construct_icon_state(anchored)
	return anchored ? icon_state : construct_icon_state

/decl/disposal_fitting/bin/build(obj/structure/disposalconstruct/construct)
	var/obj/machinery/disposal/bin = ..()
	bin.mode = 0 // Starts with the pump off.
	return bin

/decl/disposal_fitting/outlet
	name = "disposal outlet"
	icon_state = "outlet"
	construct_icon_state = "outlet"
	constructed_path = /obj/structure/disposaloutlet
	under_floor = FALSE

	dispenser_order = 7
	dispenser_name = "Outlet"

/decl/disposal_fitting/outlet/build(obj/structure/disposalconstruct/construct)
	var/obj/structure/disposaloutlet/outlet = ..()
	outlet.set_dir(construct.dir)
	var/obj/structure/disposalpipe/trunk/trunk = locate() in construct.loc
	trunk?.linked = outlet
	return outlet

/decl/disposal_fitting/chute
	name = "delivery chute"
	icon_state = "intake"
	construct_icon_state = "intake"
	constructed_path = /obj/machinery/disposal/delivery_chute
	under_floor = FALSE

	dispenser_order = 8
	dispenser_name = "Chute"

/decl/disposal_fitting/chute/build(obj/structure/disposalconstruct/construct)
	var/obj/machinery/disposal/delivery_chute/chute = ..()
	chute.set_dir(construct.dir)
	return chute