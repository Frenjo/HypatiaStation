/obj/machinery/atmospherics/binary/pump/passive_gate
	//Tries to achieve target pressure at output (like a normal pump) except
	//	Uses no power but can not transfer gases from a low pressure area to a high pressure area
	icon = 'icons/obj/atmospherics/passive_gate.dmi'
	icon_state = "intact_off"

	name = "passive gate"
	desc = "A one-way air valve that does not require power"

/obj/machinery/atmospherics/binary/pump/passive_gate/process()
	build_network() // This works without any power, so it can't use the parent's process().
	if(!on)
		return 0

	var/output_starting_pressure = air2.return_pressure()
	var/input_starting_pressure = air1.return_pressure()

	if(output_starting_pressure >= min(target_pressure, input_starting_pressure - 10))
		//No need to pump gas if target is already reached or input pressure is too low
		//Need at least 10 KPa difference to overcome friction in the mechanism
		return 1

	//Calculate necessary moles to transfer using PV = nRT
	if(air1.total_moles > 0 && air1.temperature > 0)
		var/pressure_delta = min(target_pressure - output_starting_pressure, (input_starting_pressure - output_starting_pressure) / 2)
		//Can not have a pressure delta that would cause output_pressure > input_pressure

		var/transfer_moles = pressure_delta * air2.volume / (air1.temperature * R_IDEAL_GAS_EQUATION)

		//Actually transfer the gas
		var/datum/gas_mixture/removed = air1.remove(transfer_moles)
		air2.merge(removed)

		if(isnotnull(network1))
			network1.update = TRUE

		if(isnotnull(network2))
			network2.update = TRUE

/obj/machinery/atmospherics/binary/pump/passive_gate/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	var/dat = {"<b>Power: </b><a href='byond://?src=\ref[src];power=[on ? "off" : "on"]'>[on?"On":"Off"]</a><br>
				<b>Desirable output pressure: </b>
				[round(target_pressure, 0.1)]kPa | <a href='byond://?src=\ref[src];set_press=set'>Change</a>
				"}

	SHOW_BROWSER(user, "<HEAD><TITLE>[src.name] control</TITLE></HEAD><TT>[dat]</TT>", "window=atmo_pump")
	onclose(user, "atmo_pump")

/obj/machinery/atmospherics/binary/pump/passive_gate/can_unwrench(mob/user)
	if(on)
		to_chat(user, SPAN_WARNING("You cannot unwrench this [src], turn it off first."))
		return FALSE
	return ..()