// The names of the colours that pipes can be painted, with what each of them looks like.
GLOBAL_GLOBL_ALIST_INIT(pipe_colours, list(
	"grey" = null, "red" = COLOR_RED, "blue" = COLOR_BLUE, "cyan" = COLOR_CYAN,
	"green" = COLOR_GREEN, "yellow" = COLOR_YELLOW_PIPE, "purple" = COLOR_PURPLE_PIPE
))

/obj/machinery/atmospherics/pipe
	layer = 2.4 //under wires with their 2.44

	power_state = USE_POWER_OFF

	var/datum/gas_mixture/air_temporary //used when reconstructing a pipeline that broke
	var/datum/pipeline/parent

	var/volume = 0

	var/alert_pressure = 80 * ONE_ATMOSPHERE
	//minimum pressure before check_pressure(...) should be called

	unwrenchable = TRUE

	var/paintable = TRUE

/obj/machinery/atmospherics/pipe/Destroy()
	QDEL_NULL(parent)
	if(isnotnull(air_temporary))
		loc.assume_air(air_temporary)
	return ..()

// Pipes only need to process until they're part of a pipeline.
/obj/machinery/atmospherics/pipe/process()
	if(isnull(parent))
		..()
	else
		. = PROCESS_KILL

// Paints this with one of the colours from pipe_colours. Returns FALSE if it can't be painted.
/obj/machinery/atmospherics/pipe/proc/paint(colour, mob/user)
	if(!paintable)
		return FALSE

	color = GLOBL.pipe_colours[colour]
	user.visible_message(SPAN_NOTICE("[user] paints \the [src] [colour]."), SPAN_NOTICE("You paint \the [src] [colour]."))
	return TRUE

/obj/machinery/atmospherics/pipe/proc/pipeline_expansion()
	return null

// Pipes that can go under floors can't be seen while there's a tile over them.
/obj/machinery/atmospherics/pipe/hide(i)
	if(level == 1 && isopenturf(loc))
		invisibility = i ? 101 : 0
	update_icon()

/obj/machinery/atmospherics/pipe/get_nodes()
	return pipeline_expansion()

/obj/machinery/atmospherics/pipe/proc/check_pressure(pressure)
	//Return TRUE if parent should continue checking other pipes
	//Return null if parent should stop checking other pipes. Recall: src = null will by default return null
	return TRUE

/obj/machinery/atmospherics/pipe/return_air()
	if(isnull(parent))
		parent = new /datum/pipeline()
		parent.build_pipeline(src)

	return parent.air

/obj/machinery/atmospherics/pipe/build_network()
	if(isnull(parent))
		parent = new /datum/pipeline()
		parent.build_pipeline(src)

	return parent.return_network()

/obj/machinery/atmospherics/pipe/network_expand(datum/pipe_network/new_network, obj/machinery/atmospherics/pipe/reference)
	if(isnull(parent))
		parent = new /datum/pipeline()
		parent.build_pipeline(src)

	return parent.network_expand(new_network, reference)

/obj/machinery/atmospherics/pipe/return_network(obj/machinery/atmospherics/reference)
	if(isnull(parent))
		parent = new /datum/pipeline()
		parent.build_pipeline(src)

	return parent.return_network(reference)

// Meters come off with the pipe that they're attached to.
/obj/machinery/atmospherics/pipe/on_disassembled()
	for(var/obj/machinery/meter/meter in loc)
		if(meter.target == src)
			meter.disassemble()