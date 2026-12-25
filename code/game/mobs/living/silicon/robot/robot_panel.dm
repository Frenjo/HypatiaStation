/*
 * Robot Panel
 *
 * Everything for the window that the panel button opens, which uses nano/templates/robot_panel.tmpl and nano/css/robot_panel.css.
 * Everything in here is instead of a verb, see silicon_verbs.dm for those.
 */
/mob/living/silicon/robot
	var/panel_tab = "status" // Either "status", "parts" or "network".

/mob/living/silicon/robot/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(user != src) // They've stopped controlling us.
		ui?.close()
		return

	check_law_changes()
	var/alist/data = get_panel_data()
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "robot_panel.tmpl", "[braintype] Panel", 640, 490)
		ui.add_stylesheet("fabrication.css")
		ui.add_stylesheet("exosuit.css")
		ui.add_stylesheet("hivebot.css")
		ui.add_stylesheet("robot_panel.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

/mob/living/silicon/robot/get_nanoui_status(mob/user)
	return user == src && stat != DEAD ? STATUS_INTERACTIVE : STATUS_DISABLED

/*
 * Data
 */
/mob/living/silicon/robot/proc/get_panel_data()
	RETURN_TYPE(/alist)

	var/alist/network = get_network_ui_data()
	. = alist(
		"theme" = get_panel_theme(),
		"tab" = panel_tab,
		"network" = network
	)
	switch(panel_tab)
		if("status")
			.["name"] = name
			.["icon"] = get_ui_icon()
			.["model"] = model.display_name
			.["bars"] = list(
				get_ui_bar("Integrity", get_health_percent()),
				isnull(cell) ? get_ui_bar("Charge", 0, "No Power Cell") : get_ui_bar("Charge", cell.percent(), null, "[round(cell.charge)] / [cell.maxcharge]")
			)
			.["lights"] = !!luminosity
			.["sensors"] = on_station_network ? get_sensor_ui_data() : null
			.["pda"] = isnull(rbPDA) ? null : alist("ringer" = !rbPDA.silent, "receiver" = !rbPDA.toff)
			.["alerts"] = can_see_alerts()
			.["manifest"] = on_station_network
			.["law_problem"] = get_law_sync_problem()
			.["laws"] = get_law_ui_data()
		if("parts")
			.["can_diagnose"] = is_component_functioning(ROBOT_SLOT_DIAGNOSIS_UNIT)
			.["parts"] = get_part_ui_data()
			.["diagnostics"] = get_diagnostic_ui_data(network)

// Returns the colours that our panel uses, either "syndicate", "hivebot" or null for the standard ones.
/mob/living/silicon/robot/proc/get_panel_theme()
	return istype(model, /obj/item/robot_model/syndicate) ? "syndicate" : null

// Returns our health for showing in windows.
/mob/living/silicon/robot/proc/get_health_percent()
	return clamp(round(health / maxHealth * 100), 0, 100)

// Returns the CSS for showing us in a window.
/mob/living/silicon/robot/proc/get_ui_icon()
	return get_icon_css(icon, icon_state, is_lit() ? list(get_eyes_state()) : null)

// Shells show the alerts of whoever is controlling them.
/mob/living/silicon/robot/proc/can_see_alerts()
	return shell_controller ? shell_controller.on_station_network : on_station_network

/mob/living/silicon/robot/proc/get_sensor_ui_data()
	RETURN_TYPE(/list)

	return list(
		alist("name" = "Off", "mode" = 0, "selected" = !sensor_mode),
		alist("name" = "Medical", "mode" = SILICON_HUD_MEDICAL, "selected" = sensor_mode == SILICON_HUD_MEDICAL),
		alist("name" = "Security", "mode" = SILICON_HUD_SECURITY, "selected" = sensor_mode == SILICON_HUD_SECURITY)
	)

/mob/living/silicon/robot/proc/get_part_ui_data()
	RETURN_TYPE(/list)

	. = list()
	for(var/component_name in components)
		var/datum/robot_component/component = components[component_name]
		var/is_installed = component.installed == ROBOT_COMPONENT_INSTALLED
		var/condition = "Working"
		var/condition_class = "exoGood"
		if(!is_installed)
			condition = component.installed == ROBOT_COMPONENT_BROKEN ? "Destroyed" : "Missing"
			condition_class = "exoBad"
		else if(!component.toggled)
			condition = "Turned off"
			condition_class = "fabMuted"
		else if(!component.is_powered())
			condition = "No power"
			condition_class = "exoBad"
		else if(component.brute_damage || component.electronics_damage)
			condition = "Damaged"
			condition_class = "fabMissing"
		. += list(alist(
			"id" = component_name,
			"name" = capitalize(component.get_display_name()),
			"condition" = condition,
			"condition_class" = condition_class,
			"brute" = is_installed ? round(component.brute_damage, 0.1) : "-",
			"electronics" = is_installed ? round(component.electronics_damage, 0.1) : "-",
			"power" = component.get_energy_consumption() || "-",
			"toggleable" = component.toggleable,
			"installed" = is_installed,
			"toggled" = component.toggled
		))

/mob/living/silicon/robot/proc/get_diagnostic_ui_data(alist/network)
	RETURN_TYPE(/list)

	. = list(
		alist("name" = "[network["label"]] link", "text" = network["status"], "good" = network["online"]),
		get_law_sync_ui_data()
	)
	if(isnotnull(camera))
		var/is_camera_working = camera.can_use() && !scrambledcodes
		. += list(alist("name" = "Camera", "text" = is_camera_working ? "Working" : "Not working", "good" = is_camera_working))
	. += list(
		alist("name" = "Movement", "text" = lockcharge ? "Locked down" : "Working", "good" = !lockcharge),
		alist("name" = "Maintenance cover", "text" = opened ? "Open" : (locked ? "Locked" : "Unlocked"), "good" = !opened && locked)
	)

/mob/living/silicon/robot/proc/get_law_sync_ui_data()
	RETURN_TYPE(/alist)

	if(isnotnull(get_law_sync_problem()))
		return alist("name" = "Law sync", "text" = "Signal lost", "good" = FALSE)
	var/is_syncing = isnotnull(shell_controller) || lawupdate
	return alist("name" = "Law sync", "text" = is_syncing ? "Working" : "Turned off", "good" = is_syncing)

// Returns who we're linked to, and everybody else who is.
/mob/living/silicon/robot/proc/get_network_ui_data()
	RETURN_TYPE(/alist)

	. = alist(
		"label" = "AI",
		"tab_name" = "Network",
		"name" = connected_ai?.name,
		"status" = "Not connected",
		"online" = FALSE,
		"members" = list()
	)
	if(isnull(connected_ai))
		if(wires.IsIndexCut(BORG_WIRE_AI_CONTROL))
			.["status"] = "Wire cut"
		return
	if(!has_ai_signal())
		.["status"] = "Signal lost"
		return
	.["status"] = "Online"
	.["online"] = TRUE
	if(panel_tab != "network")
		return
	for_no_type_check(var/mob/living/silicon/robot/robby, connected_ai.connected_robots)
		.["members"] += list(robby.get_member_ui_data())

// Returns how we're shown to everybody else on our network.
/mob/living/silicon/robot/proc/get_member_ui_data()
	RETURN_TYPE(/alist)

	var/problem = null
	if(stat == DEAD)
		problem = "Not responding"
	else if(lockcharge)
		problem = "Locked down"
	else if(is_empty_shell())
		problem = "Empty [shell_noun]"
	return alist(
		"name" = name,
		"icon" = get_ui_icon(),
		"model" = model.display_name,
		"problem" = problem,
		"bars" = list(
			get_ui_bar("Integrity", stat == DEAD ? 0 : get_health_percent()),
			isnull(cell) ? get_ui_bar("Charge", 0, "No cell") : get_ui_bar("Charge", cell.percent())
		)
	)

/*
 * Buttons
 */
/mob/living/silicon/robot/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(user != src || stat == DEAD)
		return

	if(topic.has("panel_tab"))
		var/tab = topic.get("panel_tab")
		if(tab in list("status", "parts", "network"))
			panel_tab = tab

	else if(topic.has("toggle_lights"))
		toggle_lights()

	else if(topic.has("sensor_mode"))
		var/mode = topic.get_num("sensor_mode")
		if(on_station_network && (mode in list(0, SILICON_HUD_SECURITY, SILICON_HUD_MEDICAL)))
			set_sensor_mode(mode)

	else if(topic.has("send_message"))
		rbPDA?.pick_message_target()

	else if(topic.has("message_log"))
		rbPDA?.show_message_log()

	else if(topic.has("toggle_ringer"))
		rbPDA?.toggle_ringer()

	else if(topic.has("toggle_receiver"))
		rbPDA?.toggle_receiver()

	else if(topic.has("radio_settings"))
		radio_menu()

	else if(topic.has("view_alerts"))
		if(can_see_alerts())
			show_alerts()

	else if(topic.has("view_manifest"))
		if(on_station_network)
			show_station_manifest()

	else if(topic.has("choose_laws"))
		state_laws_verb()

	else if(topic.has("toggle_part"))
		var/datum/robot_component/component = components[topic.get("toggle_part")]
		if(isnotnull(component) && component.toggleable && component.installed == ROBOT_COMPONENT_INSTALLED)
			component.toggled = !component.toggled
			to_chat(src, SPAN_WARNING("You [component.toggled ? "enable" : "disable"] your [component.get_display_name()]."))