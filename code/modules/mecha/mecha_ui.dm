/*
 * Exosuit Window
 *
 * Everything for the pilot's NanoUI window, which uses nano/templates/exosuit.tmpl and nano/css/exosuit.css.
 * Lights, air, special abilities and ejecting are on action buttons instead, see mecha_actions.dm.
 */
/obj/mecha/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(user != occupant)
		ui?.close()
		return

	var/alist/data = get_ui_data()
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "exosuit.tmpl", name, 910, get_ui_height())
		ui.add_stylesheet("fabrication.css")
		ui.add_stylesheet("exosuit.css")
		ui.add_stylesheet("chrono.css")
		ui.add_stylesheet("swarmer.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// Pilots are inside of the exosuit, so they can't always see it.
/obj/mecha/get_nanoui_status(mob/user)
	return user == occupant ? STATUS_INTERACTIVE : STATUS_DISABLED

// Returns the height that the window needs to fit everything without scrolling, including room for any damage warnings.
/obj/mecha/proc/get_ui_height()
	// The left side is always the same, but the right side depends on the equipment slots and any cargo. Three slots take up the space of four.
	return clamp(279 + (max(max_equip, 4) * 58) + get_ui_cargo_height(), 571, 760)

// Returns the height of the window's cargo compartment, if there is one.
/obj/mecha/proc/get_ui_cargo_height()
	return 0

// Returns all of the data for the window.
/obj/mecha/proc/get_ui_data()
	RETURN_TYPE(/alist)

	var/integrity = round(100 * max(health, 0) / initial(health), 0.1)
	var/cell_percent = isnull(cell) ? 0 : round(cell.percent(), 0.1)
	var/cabin_pressure = return_pressure()
	if(!(viewed_equipment in equipment))
		viewed_equipment = selected || (length(equipment) ? equipment[1] : null)

	. = alist(
		"theme" = ui_theme,
		"labels" = get_ui_labels(),
		"icon" = get_icon_css(icon, icon_state),
		"integrity" = integrity,
		"integrity_amount" = "[max(round(health), 0)] / [initial(health)]",
		"integrity_class" = get_bar_class(integrity),
		"charge" = cell_percent,
		"charge_text" = isnull(cell) ? "No Power Cell Installed" : "[cell_percent]%",
		"charge_amount" = isnull(cell) ? null : "[round(get_charge())] / [cell.maxcharge]",
		"charge_class" = get_bar_class(cell_percent),
		"systems" = get_system_ui_data(),
		"tank" = isnull(internal_tank) ? "No tank installed" : get_air_text(internal_tank.return_pressure(), internal_tank.return_temperature()),
		"cabin" = get_air_text(cabin_pressure, return_temperature()),
		"high_pressure" = cabin_pressure > WARNING_HIGH_PRESSURE,
		"frequency" = format_frequency(radio.frequency),
		"microphone" = radio.broadcasting,
		"speaker" = radio.listening,
		"equipment" = list(),
		"details" = viewed_equipment?.get_ui_details(),
		"max_equipment" = max_equip,
		"empty_slots" = list(),
		"cargo" = null,
		"dna" = dna,
		"id_upload" = add_req_access,
		"maintenance" = maint_access
	)
	for_no_type_check(var/obj/item/mecha_equipment/equip, equipment)
		.["equipment"] += list(equip.get_ui_data())
	for(var/i in length(equipment) + 1 to max_equip)
		.["empty_slots"] += i

// Returns the names which the window uses for things.
/obj/mecha/proc/get_ui_labels()
	RETURN_TYPE(/alist)

	return alist(
		"status" = "Status",
		"integrity" = "Integrity",
		"charge" = "Power cell charge",
		"tank" = "Tank",
		"cabin" = "Cabin",
		"equipment" = "Equipment"
	)

// Returns the text for each type of internal damage, first for when it's fine and then for when it's damaged.
/obj/mecha/proc/get_system_names()
	RETURN_TYPE(/alist)

	return alist(
		MECHA_INT_FIRE = list("No internal fires", "INTERNAL FIRE"),
		MECHA_INT_TEMP_CONTROL = list("Life support active", "LIFE SUPPORT SYSTEM MALFUNCTION"),
		MECHA_INT_TANK_BREACH = list("Gas tank intact", "GAS TANK BREACH"),
		MECHA_INT_CONTROL_LOST = list("Coordination calibrated", "COORDINATION SYSTEM CALIBRATION FAILURE"),
		MECHA_INT_SHORT_CIRCUIT = list("Circuits operational", "SHORT CIRCUIT")
	)

/obj/mecha/proc/get_system_ui_data()
	RETURN_TYPE(/list)

	. = list()
	var/alist/system_names = get_system_names()
	for(var/damage_flag in list(MECHA_INT_FIRE, MECHA_INT_TEMP_CONTROL, MECHA_INT_TANK_BREACH, MECHA_INT_CONTROL_LOST, MECHA_INT_SHORT_CIRCUIT)) // Alists aren't in order.
		var/list/names = system_names[damage_flag]
		var/damaged = !!(internal_damage & damage_flag)
		. += list(alist(
			"text" = names[damaged ? 2 : 1],
			"damaged" = damaged,
			"repairable" = damaged && damage_flag == MECHA_INT_CONTROL_LOST
		))

/obj/mecha/proc/get_air_text(pressure, temperature)
	return "[round(pressure, 0.01)] kPa, [round(temperature - T0C, 0.1)]&deg;C"

/obj/mecha/proc/get_bar_class(percentage)
	if(percentage < 30)
		return "bad"
	return percentage < 60 ? "average" : "good"

/obj/mecha/proc/get_log_html()
	. = "<html><head><title>[name] Log</title></head><body style='font: 13px 'Courier', monospace;'>"
	for(var/list/entry in log)
		. += {"<div style='font-weight: bold;'>[time2text(entry["time"],"DDD MMM DD hh:mm:ss")] [GLOBL.game_year]</div>
						<div style='margin-left:15px; margin-bottom:10px;'>[entry["message"]]</div>
						"}
	. += "</body></html>"

/obj/mecha/proc/output_access_dialog(obj/item/card/id/id_card, mob/user)
	if(isnull(id_card) || isnull(user))
		return
	. = {"<html>
						<head><style>
						h1 {font-size:15px;margin-bottom:4px;}
						body {color: #00ff00; background: #000000; font-family:"Courier New", Courier, monospace; font-size: 12px;}
						a {color:#0f0;}
						</style>
						</head>
						<body>
						<h1>Following keycodes are present in this system:</h1>"}
	for(var/a in operation_req_access)
		. += "[get_access_desc(a)] - <a href='byond://?src=\ref[src];del_req_access=[a];id_card=\ref[id_card]'>Delete</a>"
		. += "<br>"
	. += "<hr>"
	. += "<h1>Following keycodes were detected on portable device:</h1>"
	for(var/a in id_card.access)
		if(a in operation_req_access)
			continue
		var/a_name = get_access_desc(a)
		if(!a_name)
			continue //there's some strange access without a name
		. += "[a_name] - <a href='byond://?src=\ref[src];add_req_access=[a];id_card=\ref[id_card]'>Add</a>"
		. += "<br>"
	. += "<hr><a href='byond://?src=\ref[src];finish_req_access=1'>Finish</a> <font color='red'>(Warning! The ID upload panel will be locked. It can be unlocked only through Exosuit Interface.)</font>"
	. += "</body></html>"
	SHOW_BROWSER(user, ., "window=exosuit_add_access")
	onclose(user, "exosuit_add_access")

/obj/mecha/proc/output_maintenance_dialog(obj/item/card/id/id_card, mob/user)
	if(isnull(id_card) || isnull(user))
		return
	. = {"<html>
						<head>
						<style>
						body {color: #00ff00; background: #000000; font-family:"Courier New", Courier, monospace; font-size: 12px;}
						a {padding:2px 5px; background:#32CD32;color:#000;display:block;margin:2px;text-align:center;text-decoration:none;}
						</style>
						</head>
						<body>
						[add_req_access ? "<a href='byond://?src=\ref[src];req_access=1;id_card=\ref[id_card]'>Edit Operation Keycodes</a>" : null]
						[maint_access ? "<a href='byond://?src=\ref[src];maint_access=1;id_card=\ref[id_card]'>Initiate Maintenance Protocol</a>" : null]
						[state > 0 ? "<a href='byond://?src=\ref[src];set_internal_tank_valve=1'>Set Cabin Air Pressure</a>" : null]
						</body>
						</html>"}
	SHOW_BROWSER(user, ., "window=exosuit_maint_console")
	onclose(user, "exosuit_maint_console")