/*
Every cycle, the pump uses the air in air_in to try and make air_out the perfect pressure.

node1, air1, network1 correspond to input
node2, air2, network2 correspond to output

Thus, the two variables affect pump operation are set in New():
	air1.volume
		This is the volume of gas available to the pump that may be transfered to the output
	air2.volume
		Higher quantities of this cause more air to be perfected later
			but overall network volume is also increased as this increases...
*/

/obj/machinery/atmospherics/binary/pump/volume
	icon = 'icons/obj/atmospherics/volume_pump.dmi'
	icon_state = "intact_off"

	name = "volumetric gas pump"
	desc = "A volumetric pump"

	var/transfer_rate = 200
	var/max_transfer_rate = 200

/obj/machinery/atmospherics/binary/pump/volume/on
	on = TRUE
	icon_state = "intact_on"

/obj/machinery/atmospherics/binary/pump/volume/process()
	if(stat & (NOPOWER|BROKEN))
		return

	if(!on || transfer_rate <= 0)
		return 0

	var/input_starting_pressure = air1.return_pressure()
	var/output_starting_pressure = air2.return_pressure()
	// Pump mechanism just won't do anything if the pressure is too high/too low
	if((input_starting_pressure < 0.01) || (output_starting_pressure > 9000))
		return 1

	var/transfer_ratio = transfer_rate / air1.volume
	var/datum/gas_mixture/removed = air1.remove_ratio(transfer_ratio)

	air2.merge(removed)

	if(isnotnull(network1))
		network1.update = TRUE
	if(isnotnull(network2))
		network2.update = TRUE

	return 1

/obj/machinery/atmospherics/binary/pump/volume/broadcast_status()
	if(isnull(radio_connection))
		return FALSE

	var/datum/signal/signal = new /datum/signal()
	signal.transmission_method = TRANSMISSION_RADIO
	signal.source = src
	signal.data = list(
		"tag" = id_tag,
		"device" = "APV",
		"power" = on,
		"transfer_rate" = transfer_rate,
		"sigtype" = "status"
	)
	radio_connection.post_signal(src, signal)

	return TRUE

	// Commented this out due to NanoUI port. -Frenjo
	/*interact(mob/user as mob)
		var/dat = {"<b>Power: </b><a href='byond://?src=\ref[src];power=1'>[on?"On":"Off"]</a><br>
					<b>Desirable output flow: </b>
					[round(transfer_rate,1)]l/s | <a href='byond://?src=\ref[src];set_transfer_rate=1'>Change</a>
					"}

		SHOW_BROWSER(user, "<HEAD><TITLE>[src.name] control</TITLE></HEAD><TT>[dat]</TT>", "window=atmo_pump")
		onclose(user, "atmo_pump")*/

/obj/machinery/atmospherics/binary/pump/volume/receive_setting(datum/signal/signal)
	var/new_transfer_rate = signal.data["set_transfer_rate"]
	if(isnotnull(new_transfer_rate))
		transfer_rate = clamp(text2num(new_transfer_rate), 0, air1.volume)

/obj/machinery/atmospherics/binary/pump/volume/change_setting(mob/user, setting)
	switch(setting)
		if("min")
			transfer_rate = 0
		if("max")
			transfer_rate = max_transfer_rate
		if("set")
			var/new_transfer_rate = input(user, "Enter new output volume (0 - [max_transfer_rate]l/s)", "Flow Control", transfer_rate) as num
			transfer_rate = clamp(new_transfer_rate, 0, max_transfer_rate)

// Porting this to NanoUI, it looks way better honestly. -Frenjo
/obj/machinery/atmospherics/binary/pump/volume/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(stat & BROKEN)
		return

	var/alist/data = alist(
		"on" = on,
		"target_transfer_rate" = round(transfer_rate),
		"max_transfer_rate" = max_transfer_rate
	)

	// Ported most of this by studying SMES code. -Frenjo
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "volume_gas_pump.tmpl", "Volumetric Gas Pump", 470, 290)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()