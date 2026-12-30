/*
 * Pipe Fittings
 *
 * Every kind of pipe or pipe machine that can be held as an item, fastened to the floor with a wrench, and taken apart again.
 * These also make up the pipe dispenser's menu.
 */
/decl/pipe_fitting
	parent_type = /decl/dispenser_fitting

	var/name = "pipe" // The item is called this followed by "fitting".
	var/icon_state = "simple"
	var/constructed_path = null // The type of machine that this turns into, which is also used to find the right fitting when taking one apart.

	var/ends = PIPE_END_FRONT | PIPE_END_BACK // The ends which connect to regular pipes.
	var/heat_ends = 0 // The ends which connect to heat exchanging pipes.
	var/rotation = PIPE_ROTATE_ANY
	var/bent_type = null // The bent version of this fitting, if there is one.

	var/keeps_colour = FALSE // Whether the machine gets the colour of the item.
	var/keeps_name = TRUE // Whether the machine keeps its old name after being taken apart and fastened again.
	var/hides_under_floors = TRUE // Whether the machine goes underneath floor tiles if it's built on plating.
	var/fits_in_girders = FALSE

	min_pipe_layer = PIPE_LAYER_MIN
	max_pipe_layer = PIPE_LAYER_MAX

/decl/pipe_fitting/dispense(atom/location, dir = dispenser_dir, colour = null, pipe_layer = PIPE_LAYER_DEFAULT)
	var/obj/item/pipe/pipe = new /obj/item/pipe(location, type, dir, pipe_layer)
	if(keeps_colour)
		pipe.color = colour
	return pipe

/decl/pipe_fitting/can_place_at(turf/location, mob/user)
	. = ..()
	if(. && !fits_in_girders && (locate(/obj/structure/girder) in location))
		to_chat(user, SPAN_WARNING("That doesn't fit into a girder."))
		return FALSE

/decl/pipe_fitting/get_ui_icon(dir = dispenser_dir)
	return get_icon_css(/obj/item/pipe::icon, icon_state, dir = dir)

/decl/pipe_fitting/get_allowed_dir(dir)
	switch(rotation)
		if(PIPE_ROTATE_TWO_WAY)
			if(dir == SOUTH)
				return NORTH
			if(dir == WEST)
				return EAST
		if(PIPE_ROTATE_ONE_WAY)
			return SOUTH
		if(PIPE_ROTATE_DIAGONAL)
			if(dir in GLOBL.cardinal)
				return dir | turn(dir, 90)
	return dir

// Returns all of the directions that the provided ends point in, for a pipe or disposal fitting facing dir.
/proc/get_pipe_end_directions(dir, which_ends)
	. = 0
	if(!dir)
		return
	if(which_ends & PIPE_END_FRONT)
		. |= dir
	if(which_ends & PIPE_END_BACK)
		. |= turn(dir, 180)
	if(which_ends & PIPE_END_CLOCKWISE)
		. |= turn(dir, -90)
	if(which_ends & PIPE_END_ANTICLOCKWISE)
		. |= turn(dir, 90)

// Returns TRUE if nothing that's already built on the provided turf is in the way, otherwise tells the user what is.
/decl/pipe_fitting/proc/has_room_at(turf/location, dir, pipe_layer, mob/user)
	var/obj/machinery/atmospherics/machine_type = constructed_path
	var/is_device = !ispath(constructed_path, /obj/machinery/atmospherics/pipe)
	var/pipe_directions = get_pipe_end_directions(dir, ends | heat_ends)
	for(var/obj/machinery/atmospherics/machine in location)
		if((machine.initialize_directions & pipe_directions) && (machine.is_on_pipe_layer(pipe_layer) || machine_type::joins_layers)) // Matches at least one direction on either type of pipe.
			to_chat(user, SPAN_WARNING("There is already a pipe at that location."))
			return FALSE
		if(is_device && machine.pipe_layer != pipe_layer && !istype(machine, /obj/machinery/atmospherics/pipe)) // Pipes can go past a device, but two of them would overlap.
			to_chat(user, SPAN_WARNING("\The [machine] is in the way."))
			return FALSE
	return TRUE

// Builds the machine on the provided turf and connects it to its neighbours.
// Returns FALSE if it couldn't be built because there was nothing to connect it to.
/decl/pipe_fitting/proc/build(turf/location, dir, colour, custom_name, pipe_layer = PIPE_LAYER_DEFAULT)
	var/obj/machinery/atmospherics/machine = new constructed_path(location)
	machine.pipe_layer = pipe_layer
	if(keeps_colour)
		machine.color = colour
	if(keeps_name && custom_name)
		machine.name = custom_name
	machine.set_dir(dir)
	if(hides_under_floors)
		machine.level = location.intact ? 2 : 1

	initialise_immediately(machine) // It needs its own air and area before it can join a network.
	if(GC_DESTROYED(machine)) // Most pipes delete themselves if there's nothing to connect to.
		return FALSE
	machine.connect_to_neighbours()
	return !GC_DESTROYED(machine)

// Returns the type of fitting that a machine turns into when it's taken apart.
/proc/get_pipe_fitting_type(obj/machinery/atmospherics/machine)
	var/decl/pipe_fitting/closest = null
	for_no_type_check(var/decl/pipe_fitting/fitting, GET_DECL_SUBTYPE_INSTANCES(/decl/pipe_fitting))
		// Bent fittings build the same machine as their straight versions, so they're checked for afterwards.
		if(isnull(fitting.constructed_path) || fitting.rotation == PIPE_ROTATE_DIAGONAL)
			continue
		if(istype(machine, fitting.constructed_path) && (isnull(closest) || ispath(fitting.constructed_path, closest.constructed_path)))
			closest = fitting

	if(isnull(closest))
		return /decl/pipe_fitting/simple
	if(isnotnull(closest.bent_type) && !(machine.initialize_directions in list(NORTH | SOUTH, EAST | WEST)))
		return closest.bent_type
	return closest.type

// Anything that's wider than a pipe.
/decl/pipe_fitting/device
	min_pipe_layer = PIPE_LAYER_DEVICE_MIN
	max_pipe_layer = PIPE_LAYER_DEVICE_MAX

/*
 * Regular Pipes
 */
/decl/pipe_fitting/simple
	name = "pipe"
	icon_state = "simple"
	constructed_path = /obj/machinery/atmospherics/pipe/simple
	rotation = PIPE_ROTATE_TWO_WAY
	bent_type = /decl/pipe_fitting/simple/bent
	keeps_colour = TRUE
	keeps_name = FALSE
	fits_in_girders = TRUE

	dispenser_order = 1
	dispenser_name = "Pipe"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/simple/bent
	name = "bent pipe"
	ends = PIPE_END_FRONT
	rotation = PIPE_ROTATE_DIAGONAL
	bent_type = null

	dispenser_order = 2
	dispenser_name = "Bent Pipe"
	dispenser_dir = NORTHEAST

/decl/pipe_fitting/manifold
	name = "manifold"
	icon_state = "manifold"
	constructed_path = /obj/machinery/atmospherics/pipe/manifold
	ends = PIPE_END_BACK | PIPE_END_CLOCKWISE | PIPE_END_ANTICLOCKWISE
	keeps_colour = TRUE
	keeps_name = FALSE
	fits_in_girders = TRUE

	dispenser_order = 3
	dispenser_name = "Manifold"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/valve
	parent_type = /decl/pipe_fitting/device

	name = "mvalve"
	icon_state = "mvalve"
	constructed_path = /obj/machinery/atmospherics/binary/valve
	rotation = PIPE_ROTATE_TWO_WAY

	dispenser_order = 4
	dispenser_name = "Manual Valve"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/cap
	name = "pipe cap"
	icon_state = "cap"
	constructed_path = /obj/machinery/atmospherics/pipe/cap
	ends = PIPE_END_FRONT
	keeps_name = FALSE
	hides_under_floors = FALSE

	dispenser_order = 5
	dispenser_name = "Pipe Cap"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/manifold4w
	name = "4-way manifold"
	icon_state = "manifold4w"
	constructed_path = /obj/machinery/atmospherics/pipe/manifold4w
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_CLOCKWISE | PIPE_END_ANTICLOCKWISE
	rotation = PIPE_ROTATE_ONE_WAY
	keeps_colour = TRUE
	keeps_name = FALSE

	dispenser_order = 6
	dispenser_name = "4-Way Manifold"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/tvalve
	parent_type = /decl/pipe_fitting/device

	name = "t-valve"
	icon_state = "mtvalve"
	constructed_path = /obj/machinery/atmospherics/trinary/tvalve
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_CLOCKWISE

	dispenser_order = 7
	dispenser_name = "Manual T-Valve"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/up
	name = "pipe up"
	icon_state = "cap"
	constructed_path = /obj/machinery/atmospherics/pipe/zpipe/up
	ends = PIPE_END_FRONT

	dispenser_order = 8
	dispenser_name = "Upward Pipe"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/down
	name = "pipe down"
	icon_state = "cap"
	constructed_path = /obj/machinery/atmospherics/pipe/zpipe/down
	ends = PIPE_END_FRONT

	dispenser_order = 9
	dispenser_name = "Downward Pipe"
	dispenser_category = "Regular pipes"

/decl/pipe_fitting/layer_adapter
	name = "layer adapter"
	icon_state = "layer_adapter"
	constructed_path = /obj/machinery/atmospherics/pipe/layer_adapter
	rotation = PIPE_ROTATE_TWO_WAY
	keeps_colour = TRUE

	min_pipe_layer = PIPE_LAYER_DEFAULT
	max_pipe_layer = PIPE_LAYER_DEFAULT

	dispenser_order = 10
	dispenser_name = "Layer Adapter"
	dispenser_category = "Regular pipes"

/*
 * Devices
 */
/decl/pipe_fitting/connector
	parent_type = /decl/pipe_fitting/device

	name = "connector"
	icon_state = "connector"
	constructed_path = /obj/machinery/atmospherics/unary/portables_connector
	ends = PIPE_END_FRONT

	dispenser_order = 11
	dispenser_name = "Connector"
	dispenser_category = "Devices"

/decl/pipe_fitting/vent
	parent_type = /decl/pipe_fitting/device

	name = "uvent"
	icon_state = "uvent"
	constructed_path = /obj/machinery/atmospherics/unary/vent_pump
	ends = PIPE_END_FRONT

	dispenser_order = 12
	dispenser_name = "Unary Vent"
	dispenser_category = "Devices"

/decl/pipe_fitting/pump
	parent_type = /decl/pipe_fitting/device

	name = "pump"
	icon_state = "pump"
	constructed_path = /obj/machinery/atmospherics/binary/pump

	dispenser_order = 13
	dispenser_name = "Gas Pump"
	dispenser_category = "Devices"

/decl/pipe_fitting/passive_gate
	parent_type = /decl/pipe_fitting/device

	name = "passive gate"
	icon_state = "passivegate"
	constructed_path = /obj/machinery/atmospherics/binary/pump/passive_gate

	dispenser_order = 14
	dispenser_name = "Passive Gate"
	dispenser_category = "Devices"

/decl/pipe_fitting/volume_pump
	parent_type = /decl/pipe_fitting/device

	name = "volume pump"
	icon_state = "volumepump"
	constructed_path = /obj/machinery/atmospherics/binary/pump/volume

	dispenser_order = 15
	dispenser_name = "Volume Pump"
	dispenser_category = "Devices"

/decl/pipe_fitting/scrubber
	parent_type = /decl/pipe_fitting/device

	name = "scrubber"
	icon_state = "scrubber"
	constructed_path = /obj/machinery/atmospherics/unary/vent_scrubber
	ends = PIPE_END_FRONT

	dispenser_order = 16
	dispenser_name = "Scrubber"
	dispenser_category = "Devices"

// Meters aren't pipes, so these only exist to be in the menu. See /obj/item/pipe_meter.
/decl/pipe_fitting/meter
	icon_state = "meter"
	rotation = PIPE_ROTATE_ONE_WAY

	dispenser_order = 17
	dispenser_name = "Meter"
	dispenser_category = "Devices"
	dispenser_delay = 1.5 SECONDS

/decl/pipe_fitting/meter/dispense(atom/location, dir, colour, pipe_layer = PIPE_LAYER_DEFAULT)
	return new /obj/item/pipe_meter(location, pipe_layer)

/decl/pipe_fitting/filter
	parent_type = /decl/pipe_fitting/device

	name = "gas filter"
	icon_state = "filter"
	constructed_path = /obj/machinery/atmospherics/trinary/filter
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_CLOCKWISE

	dispenser_order = 18
	dispenser_name = "Gas Filter"
	dispenser_category = "Devices"

/decl/pipe_fitting/mixer
	parent_type = /decl/pipe_fitting/device

	name = "gas mixer"
	icon_state = "mixer"
	constructed_path = /obj/machinery/atmospherics/trinary/mixer
	ends = PIPE_END_FRONT | PIPE_END_BACK | PIPE_END_CLOCKWISE

	dispenser_order = 19
	dispenser_name = "Gas Mixer"
	dispenser_category = "Devices"

/*
 * Heat Exchange
 */
/decl/pipe_fitting/heat_exchanging
	name = "h/e pipe"
	icon_state = "he"
	constructed_path = /obj/machinery/atmospherics/pipe/simple/heat_exchanging
	ends = 0
	heat_ends = PIPE_END_FRONT | PIPE_END_BACK
	rotation = PIPE_ROTATE_TWO_WAY
	bent_type = /decl/pipe_fitting/heat_exchanging/bent
	keeps_name = FALSE
	hides_under_floors = FALSE

	min_pipe_layer = PIPE_LAYER_DEFAULT
	max_pipe_layer = PIPE_LAYER_DEFAULT

	dispenser_order = 20
	dispenser_name = "Pipe"
	dispenser_category = "Heat exchange"

/decl/pipe_fitting/heat_exchanging/bent
	name = "bent h/e pipe"
	heat_ends = PIPE_END_FRONT
	rotation = PIPE_ROTATE_DIAGONAL
	bent_type = null

	dispenser_order = 21
	dispenser_name = "Bent Pipe"
	dispenser_dir = NORTHEAST

/decl/pipe_fitting/heat_exchanging/junction
	name = "junction"
	icon_state = "junction"
	constructed_path = /obj/machinery/atmospherics/pipe/simple/heat_exchanging/junction
	ends = PIPE_END_BACK
	heat_ends = PIPE_END_FRONT
	rotation = PIPE_ROTATE_ANY
	bent_type = null

	dispenser_order = 22
	dispenser_name = "Junction"

/decl/pipe_fitting/heat_exchanger
	name = "heat exchanger"
	icon_state = "heunary"
	constructed_path = /obj/machinery/atmospherics/unary/heat_exchanger
	ends = PIPE_END_FRONT

	min_pipe_layer = PIPE_LAYER_DEFAULT
	max_pipe_layer = PIPE_LAYER_DEFAULT

	dispenser_order = 23
	dispenser_name = "Heat Exchanger"
	dispenser_category = "Heat exchange"

/*
 * Insulated Pipes
 */
/decl/pipe_fitting/insulated
	name = "insulated pipe"
	icon_state = "insulated"
	constructed_path = /obj/machinery/atmospherics/pipe/simple/insulated
	rotation = PIPE_ROTATE_TWO_WAY
	bent_type = /decl/pipe_fitting/insulated/bent
	keeps_name = FALSE

	dispenser_order = 24
	dispenser_name = "Pipe"
	dispenser_category = "Insulated pipes"

/decl/pipe_fitting/insulated/bent
	name = "bent insulated pipe"
	ends = PIPE_END_FRONT
	rotation = PIPE_ROTATE_DIAGONAL
	bent_type = null

	dispenser_order = 25
	dispenser_name = "Bent Pipe"
	dispenser_dir = NORTHEAST