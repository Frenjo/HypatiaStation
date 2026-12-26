/obj/machinery/atmospherics/unary/cold_sink/freezer
	name = "gas cooling system"
	icon = 'icons/obj/Cryogenic2.dmi'
	icon_state = "freezer_0"

	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/gas_cooler
	current_heat_capacity = 1000

/obj/machinery/atmospherics/unary/cold_sink/freezer/initialise()
	. = ..()
	initialize_directions = dir

/obj/machinery/atmospherics/unary/cold_sink/freezer/atmos_initialise()
	. = ..()
	if(isnotnull(node))
		return

	var/node_connect = dir

	for(var/obj/machinery/atmospherics/target in get_step(src, node_connect))
		if(target.initialize_directions & get_dir(target, src))
			node = target
			break

	update_icon()

/obj/machinery/atmospherics/unary/cold_sink/freezer/update_icon()
	if(node)
		if(on)
			icon_state = "freezer_1"
		else
			icon_state = "freezer"
	else
		icon_state = "freezer_0"

/obj/machinery/atmospherics/unary/cold_sink/freezer/attack_ai(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/cold_sink/freezer/attack_paw(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/cold_sink/freezer/attack_hand(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/cold_sink/freezer/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	// this is the data which will be sent to the ui
	var/alist/data = alist(
		"on" = on,
		"gasPressure" = round(air_contents.return_pressure()),
		"gasTemperature" = round(air_contents.temperature),
		"minGasTemperature" = round(T0C - 200),
		"maxGasTemperature" = round(T20C),
		"targetGasTemperature" = round(current_temperature)
	)

	var/temp_class = "good"
	if(air_contents.temperature > (T0C - 20))
		temp_class = "bad"
	else if(air_contents.temperature < (T0C - 20) && air_contents.temperature > (T0C - 100))
		temp_class = "average"
	data["gasTemperatureClass"] = temp_class

	// update the ui if it exists, returns null if no ui is passed/found
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		// the ui does not exist, so we'll create a new() one
		// for a list of parameters and their descriptions see the code docs in \code\modules\nano\nanoui.dm
		ui = new /datum/nanoui(user, src, ui_key, "freezer.tmpl", "Gas Cooling System", 440, 300)
		// when the ui is first opened this is the data it will use
		ui.set_initial_data(data)
		// open the new ui window
		ui.open()
		// auto update every Master Controller tick
		ui.set_auto_update()

/obj/machinery/atmospherics/unary/cold_sink/freezer/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("toggleStatus"))
		on = !on
		update_icon()

	else if(topic.has("temp"))
		var/amount = topic.get_num("temp")
		if(amount > 0)
			current_temperature = min(T20C, current_temperature + amount)
		else
			current_temperature = max((T0C - 200), current_temperature + amount)