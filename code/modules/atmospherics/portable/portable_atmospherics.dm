/obj/machinery/portable_atmospherics
	name = "atmoalter"

	power_state = USE_POWER_OFF

	var/datum/gas_mixture/air_contents

	var/obj/machinery/atmospherics/unary/portables_connector/connected_port
	var/obj/item/tank/holding

	var/volume = 0
	var/destroyed = FALSE

	var/maximum_pressure = 90 * ONE_ATMOSPHERE

/obj/machinery/portable_atmospherics/New()
	. = ..()
	air_contents = new /datum/gas_mixture(volume)
	air_contents.temperature = T20C

/obj/machinery/portable_atmospherics/initialise()
	. = ..()
	var/obj/machinery/atmospherics/unary/portables_connector/port = locate() in loc
	if(isnotnull(port))
		connect(port)
		update_icon()

/obj/machinery/portable_atmospherics/Destroy()
	disconnect() // This has to happen first, as it takes our gas out of the pipe network.
	QDEL_NULL(air_contents)
	QDEL_NULL(holding)
	return ..()

/obj/machinery/portable_atmospherics/return_air()
	return air_contents

/obj/machinery/portable_atmospherics/process()
	if(isnull(connected_port)) //only react when pipe_network will ont it do it for you
		//Allow for reactions
		air_contents.react()
	else
		update_icon()

/obj/machinery/portable_atmospherics/update_icon()
	return null

/obj/machinery/portable_atmospherics/proc/connect(obj/machinery/atmospherics/unary/portables_connector/new_port)
	//Make sure not already connected to something else
	if(isnotnull(connected_port) || isnull(new_port) || isnotnull(new_port.connected_device))
		return FALSE

	//Make sure are close enough for a valid connection
	if(new_port.loc != loc)
		return FALSE

	//Perform the connection
	connected_port = new_port
	connected_port.connected_device = src

	anchored = TRUE //Prevent movement

	//Actually enforce the air sharing
	var/datum/pipe_network/network = connected_port.return_network(src)
	if(isnotnull(network) && !network.gases.Find(air_contents))
		network.gases.Add(air_contents)
		network.update = TRUE

	return TRUE

/obj/machinery/portable_atmospherics/proc/disconnect()
	if(isnull(connected_port))
		return FALSE

	connected_port.network?.gases.Remove(air_contents) // This doesn't use return_network() as that'd rebuild the whole network if it's broken.

	anchored = FALSE

	connected_port.connected_device = null
	connected_port = null

	return TRUE

/obj/machinery/portable_atmospherics/attack_tool(obj/item/tool, mob/user)
	if(istype(tool, /obj/item/gas_analyser))
		atmos_scan(tool, user, src)
		return TRUE

	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(isnotnull(connected_port))
			if(wrench.do_job(tool, user, src, message = SPAN_INFO("You disconnect [name] from the port.")))
				disconnect()
				update_icon()
			return TRUE

		var/obj/machinery/atmospherics/unary/portables_connector/possible_port = locate() in loc
		if(isnull(possible_port))
			to_chat(user, SPAN_INFO("Nothing happens."))
			return TRUE
		if(!wrench.do_job(tool, user, src))
			return TRUE
		if(!connect(possible_port))
			to_chat(user, SPAN_INFO("[name] failed to connect to the port."))
			return TRUE
		to_chat(user, SPAN_INFO("You connect [name] to the port."))
		update_icon()
		return TRUE

	return ..()

/obj/machinery/portable_atmospherics/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/tank) && !destroyed)
		if(isnotnull(holding))
			return TRUE
		user.drop_item()
		I.forceMove(src)
		holding = I
		update_icon()
		return TRUE

	return ..()