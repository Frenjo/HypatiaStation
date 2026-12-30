/*
Quick overview:

Pipes combine to form pipelines
Pipelines and other atmospheric objects combine to form pipe_networks
	Note: A single pipe_network represents a completely open space

Pipes -> Pipelines
Pipelines + Other Objects -> Pipe network

*/

/obj/machinery/atmospherics
	anchored = TRUE

	power_channel = ENVIRON

	// TODO: Possibly refactor and unify all of the different machinery id_tag variables into one.
	var/id_tag = null // Used by several subtypes for signal handling.

	var/nodealert = 0

	var/initialize_directions = 0
	var/pipe_color

	// Whether using a wrench on this tries to unfasten it, see can_unwrench().
	var/unwrenchable = FALSE

/obj/machinery/atmospherics/attack_tool(obj/item/tool, mob/user)
	if(unwrenchable && iswrench(tool))
		unwrench(tool, user)
		return TRUE
	return ..()

/obj/machinery/atmospherics/late_initialise()
	. = ..()
	atmos_initialise()

/obj/machinery/atmospherics/proc/atmos_initialise()
	return

// Straight pipes and valves look the same from both ends, so they only use one direction for each.
/obj/machinery/atmospherics/proc/normalise_dir()
	if(dir == (NORTH | SOUTH))
		dir = NORTH
	else if(dir == (EAST | WEST))
		dir = EAST

// Returns the machine that this connects to in the provided direction, or null if there isn't one.
/obj/machinery/atmospherics/proc/find_node(direction)
	RETURN_TYPE(/obj/machinery/atmospherics)

	for(var/obj/machinery/atmospherics/target in get_step(src, direction))
		if(target.initialize_directions & get_dir(target, src))
			return target
	return null

// Splits the provided directions into a list of separate ones, which are always in the same order.
/obj/machinery/atmospherics/proc/get_node_directions(directions)
	RETURN_TYPE(/list)

	. = list()
	for(var/direction in GLOBL.cardinal)
		if(directions & direction)
			. += direction

// Returns a list of everything that this is connected to, which can contain nulls.
/obj/machinery/atmospherics/proc/get_nodes()
	RETURN_TYPE(/list/obj/machinery/atmospherics)

	return list()

// Connects this to everything next to it after being built.
/obj/machinery/atmospherics/proc/connect_to_neighbours()
	atmos_initialise()
	if(GC_DESTROYED(src)) // Most pipes delete themselves if there's nothing to connect to.
		return

	build_network()
	for_no_type_check(var/obj/machinery/atmospherics/node, get_nodes())
		node?.atmos_initialise()
		node?.build_network()

/*
 * unwrench()
 * Called when a user tries to unfasten this with a wrench, turning it into a pipe item if they succeed.
 */
/obj/machinery/atmospherics/proc/unwrench(obj/item/tool, mob/user)
	if(!can_unwrench(user))
		return

	var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You begin to unfasten \the [src]...")))
		return

	user.visible_message(
		"[user] unfastens \the [src].",
		SPAN_INFO("You have unfastened \the [src]."),
		"You hear a ratchet."
	)
	disassemble()

/*
 * can_unwrench()
 * Returns TRUE if this can currently be unfastened, otherwise tells the user why not and returns FALSE.
 */
/obj/machinery/atmospherics/proc/can_unwrench(mob/user)
	var/turf/T = loc
	if(level == 1 && isturf(T) && T.intact)
		to_chat(user, SPAN_WARNING("You must remove the plating first."))
		return FALSE

	var/datum/gas_mixture/int_air = return_air()
	var/datum/gas_mixture/env_air = loc.return_air()
	if((int_air.return_pressure() - env_air.return_pressure()) > 2 * ONE_ATMOSPHERE)
		to_chat(user, SPAN_WARNING("You cannot unwrench [src], it is too exerted due to internal pressure."))
		add_fingerprint(user)
		return FALSE
	return TRUE

// Turns this into a pipe item.
/obj/machinery/atmospherics/proc/disassemble()
	new /obj/item/pipe(loc, make_from = src)
	on_disassembled()
	qdel(src)

// Called by disassemble() after the pipe item is created, but before this is deleted.
/obj/machinery/atmospherics/proc/on_disassembled()
	return

/obj/machinery/atmospherics/process()
	build_network()

/obj/machinery/atmospherics/proc/network_expand(datum/pipe_network/new_network, obj/machinery/atmospherics/pipe/reference)
	// Check to see if should be added to network. Add self if so and adjust variables appropriately.
	// Note don't forget to have neighbors look as well!
	return null

/obj/machinery/atmospherics/proc/build_network()
	// Called to build a network from this node
	return null

/obj/machinery/atmospherics/proc/return_network(obj/machinery/atmospherics/reference)
	// Returns pipe_network associated with connection to reference
	// Notes: should create network if necessary
	// Should never return null
	return null

/obj/machinery/atmospherics/proc/reassign_network(datum/pipe_network/old_network, datum/pipe_network/new_network)
	// Used when two pipe_networks are combining

/obj/machinery/atmospherics/proc/return_network_air(datum/pipe_network/reference)
	// Return a list of gas_mixture(s) in the object
	//		associated with reference pipe_network for use in rebuilding the networks gases list
	// Is permitted to return null

/obj/machinery/atmospherics/proc/disconnect(obj/machinery/atmospherics/reference)

/obj/machinery/atmospherics/update_icon()
	return null

/obj/machinery/atmospherics/receive_signal(datum/signal/signal)
	if(!..())
		return FALSE
	if(isnotnull(id_tag))
		if(isnull(signal.data["tag"]) || signal.data["tag"] != id_tag)
			return FALSE

	if(signal.data["sigtype"] != "command")
		return FALSE

	return TRUE