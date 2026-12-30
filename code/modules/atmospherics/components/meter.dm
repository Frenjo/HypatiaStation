/obj/machinery/meter
	name = "meter"
	desc = "A gas flow meter. It measures something."
	icon = 'icons/obj/atmospherics/meter.dmi'
	icon_state = "meterX"
	anchored = TRUE

	power_channel = ENVIRON
	power_usage = alist(
		USE_POWER_IDLE = 2,
		USE_POWER_ACTIVE = 5
	)

	var/obj/machinery/atmospherics/pipe/target = null
	var/pipe_layer = PIPE_LAYER_DEFAULT // The layer of the pipe that this reads.
	var/frequency = 0
	var/id

/obj/machinery/meter/initialise()
	. = ..()
	target = get_target()
	if(istype(target))
		offset_for_pipe_layer(src, pipe_layer, target.initialize_directions)

/obj/machinery/meter/process()
	if(isnull(target))
		icon_state = "meterX"
		return 0

	if(stat & (BROKEN | NOPOWER))
		icon_state = "meter0"
		return 0

	//use_power(5)

	var/datum/gas_mixture/environment = target.return_air()
	if(isnull(environment))
		icon_state = "meterX"
		return 0

	var/env_pressure = environment.return_pressure()
	if(env_pressure <= 0.15 * ONE_ATMOSPHERE)
		icon_state = "meter0"
	else if(env_pressure <= 1.8 * ONE_ATMOSPHERE)
		var/val = round(env_pressure / (ONE_ATMOSPHERE * 0.3) + 0.5)
		icon_state = "meter1_[val]"
	else if(env_pressure <= 30 * ONE_ATMOSPHERE)
		var/val = round(env_pressure / (ONE_ATMOSPHERE * 5) - 0.35) + 1
		icon_state = "meter2_[val]"
	else if(env_pressure <= 59 * ONE_ATMOSPHERE)
		var/val = round(env_pressure / (ONE_ATMOSPHERE * 5) - 6) + 1
		icon_state = "meter3_[val]"
	else
		icon_state = "meter4"

	if(frequency)
		var/datum/radio_frequency/radio_connection = global.CTradio.return_frequency(frequency)
		if(isnull(radio_connection))
			return

		var/datum/signal/signal = new /datum/signal()
		signal.source = src
		signal.transmission_method = TRANSMISSION_RADIO
		signal.data = list(
			"tag" = id,
			"device" = "AM",
			"pressure" = round(env_pressure),
			"sigtype" = "status"
		)
		radio_connection.post_signal(src, signal)

/obj/machinery/meter/get_examine_text()
	. = ..()
	. += status()

/obj/machinery/meter/Click()
	if(stat & (NOPOWER | BROKEN))
		return TRUE

	var/t = null
	if(get_dist(usr, src) <= 3 || isAI(usr) || istype(usr, /mob/dead))
		t += status()
	else
		to_chat(usr, SPAN_INFO_B("You are too far away."))
		return TRUE

	to_chat(usr, t)
	return TRUE

/obj/machinery/meter/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You begin to unfasten \the [src]...")))
			user.visible_message(
				"[user] unfastens \the [src].",
				SPAN_INFO("You have unfastened \the [src]."),
				"You hear a ratchet."
			)
			disassemble()
		return TRUE

	return ..()

/obj/machinery/meter/proc/status()
	var/t = ""
	if(isnotnull(target))
		var/datum/gas_mixture/environment = target.return_air()
		if(environment)
			t += "The pressure gauge reads [round(environment.return_pressure(), 0.01)] kPa; [round(environment.temperature,0.01)]&deg;K ([round(environment.temperature-T0C,0.01)]&deg;C)"
		else
			t += "The sensor error light is blinking."
	else
		t += "The connect error light is blinking."
	return t

/obj/machinery/meter/proc/get_target()
	return find_pipe_on_layer(loc, pipe_layer)

// Turns this into a meter item.
/obj/machinery/meter/proc/disassemble()
	new /obj/item/pipe_meter(loc, pipe_layer)
	qdel(src)

// Returns a pipe of the provided type which is on that layer of the provided turf, or null if there isn't one.
/proc/find_pipe_on_layer(turf/location, pipe_layer, pipe_type = /obj/machinery/atmospherics/pipe)
	RETURN_TYPE(/obj/machinery/atmospherics/pipe)

	for(var/obj/machinery/atmospherics/pipe/pipe in location)
		if(istype(pipe, pipe_type) && pipe.is_on_pipe_layer(pipe_layer))
			return pipe
	return null

// TURF METER - REPORTS A TILE'S AIR CONTENTS
/obj/machinery/meter/turf/get_target()
	return loc

/obj/machinery/meter/turf/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool)) // Turf meters can't be unfastened.
		return FALSE
	return ..()