/*
 * Thermomachines
 *
 * Heats or cools the gas in whatever it's connected to towards a set temperature.
 */
/obj/machinery/atmospherics/unary/thermomachine
	icon = 'icons/obj/Cryogenic2.dmi'
	density = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE

	var/base_icon_state = null
	var/ui_title = null

	var/on = FALSE

	var/current_temperature = T20C
	var/min_temperature = T20C
	var/max_temperature = T20C
	var/current_heat_capacity = 1000

/obj/machinery/atmospherics/unary/thermomachine/update_icon()
	if(isnotnull(node))
		icon_state = on ? "[base_icon_state]_1" : base_icon_state
	else
		icon_state = "[base_icon_state]_0"

/obj/machinery/atmospherics/unary/thermomachine/process()
	..()
	if(!on || isnull(network))
		return 0
	var/air_heat_capacity = air_contents.heat_capacity()
	var/combined_heat_capacity = current_heat_capacity + air_heat_capacity
	var/old_temperature = air_contents.temperature

	if(combined_heat_capacity > 0)
		var/combined_energy = current_temperature * current_heat_capacity + air_heat_capacity * air_contents.temperature
		air_contents.temperature = combined_energy / combined_heat_capacity

	//todo: have current temperature affected. require power to change current temperature again

	if(abs(old_temperature - air_contents.temperature) > 1)
		network.update = TRUE
	return 1

/obj/machinery/atmospherics/unary/thermomachine/attack_ai(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/thermomachine/attack_paw(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/thermomachine/attack_hand(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/thermomachine/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	// this is the data which will be sent to the ui
	var/alist/data = alist(
		"on" = on,
		"gasPressure" = round(air_contents.return_pressure()),
		"gasTemperature" = round(air_contents.temperature),
		"minGasTemperature" = round(min_temperature),
		"maxGasTemperature" = round(max_temperature),
		"targetGasTemperature" = round(current_temperature),
		"gasTemperatureClass" = get_temperature_class()
	)

	// update the ui if it exists, returns null if no ui is passed/found
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		// the ui does not exist, so we'll create a new() one
		// for a list of parameters and their descriptions see the code docs in \code\modules\nano\nanoui.dm
		ui = new /datum/nanoui(user, src, ui_key, "freezer.tmpl", ui_title, 440, 300)
		// when the ui is first opened this is the data it will use
		ui.set_initial_data(data)
		// open the new ui window
		ui.open()
		// auto update every Master Controller tick
		ui.set_auto_update()

// Returns the colour that the gas' temperature is shown in, which is the name of one of NanoUI's classes.
/obj/machinery/atmospherics/unary/thermomachine/proc/get_temperature_class()
	return "normal"

/obj/machinery/atmospherics/unary/thermomachine/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("toggleStatus"))
		on = !on
		update_icon()

	else if(topic.has("temp"))
		current_temperature = clamp(current_temperature + topic.get_num("temp"), min_temperature, max_temperature)

/*
 * Gas Cooling System
 */
/obj/machinery/atmospherics/unary/thermomachine/freezer
	name = "gas cooling system"
	desc = "Cools gas when connected to pipe network"
	icon_state = "freezer_0"

	board_path = /obj/item/circuitboard/gas_cooler

	base_icon_state = "freezer"
	ui_title = "Gas Cooling System"
	min_temperature = T0C - 200

/obj/machinery/atmospherics/unary/thermomachine/freezer/get_temperature_class()
	if(air_contents.temperature > T0C - 20)
		return "bad"
	if(air_contents.temperature > T0C - 100)
		return "average"
	return "good"

/*
 * Gas Heating System
 */
/obj/machinery/atmospherics/unary/thermomachine/heater
	name = "gas heating system"
	desc = "Heats gas when connected to pipe network"
	icon_state = "heater_0"

	board_path = /obj/item/circuitboard/gas_heater

	base_icon_state = "heater"
	ui_title = "Gas Heating System"
	max_temperature = T20C + 280

/obj/machinery/atmospherics/unary/thermomachine/heater/get_temperature_class()
	return air_contents.temperature > T20C + 40 ? "bad" : "normal"