/*
 * Hive Mainframe Window
 *
 * Everything for the mainframe's NanoUI window, which uses nano/templates/hive_mainframe.tmpl and nano/css/hive_mainframe.css.
 * Each structure provides its own page for the Base tab, see structures/_structure.dm.
 */
/mob/living/silicon/hive_mainframe
	var/ui_tab = "hivebots"
	var/mob/living/silicon/robot/hivebot/picked_hivebot = null
	var/decl/hive_blueprint/picked_blueprint = null
	var/obj/machinery/hive/picked_structure = null // Which one we're looking at, for anything that we can have several of.
	var/decl/hive_system/picked_system = null

	var/atom/movable/viewed_thing = null // The hivebot or structure that we're looking through, if there is one.

/mob/living/silicon/hive_mainframe/verb/open_window()
	set category = PANEL_SILICON_COMMANDS
	set name = "Open Window"
	set desc = "Manage your hivebots, base and systems."

	ui_interact(src)

/mob/living/silicon/hive_mainframe/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(user != src) // They've taken control of a hivebot.
		ui?.close()
		return

	var/alist/data = get_ui_data()
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		var/title = name == initial(name) ? "Hive Mainframe" : "Hive Mainframe \"[name]\""
		ui = new /datum/nanoui(user, src, ui_key, "hive_mainframe.tmpl", title, 910, 660)
		ui.add_stylesheet("fabrication.css")
		ui.add_stylesheet("exosuit.css")
		ui.add_stylesheet("hivebot.css")
		ui.add_stylesheet("hive_mainframe.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

/mob/living/silicon/hive_mainframe/get_nanoui_status(mob/user)
	return user == src && stat == CONSCIOUS ? STATUS_INTERACTIVE : STATUS_DISABLED

/*
 * Data
 */
/mob/living/silicon/hive_mainframe/proc/get_ui_data()
	RETURN_TYPE(/alist)

	. = alist(
		"icon" = get_icon_css(icon, icon_state),
		"viewing" = isnotnull(viewed_thing),
		"bars" = list(
			get_hive_bar("Integrity", health / maxHealth * 100, null, "[round(max(health, 0))] / [maxHealth]"),
			get_power_ui_bar()
		),
		"capacity" = 0,
		"materials" = list(),
		"laws" = get_law_ui_data(),
		"notice" = get_ui_notice(),
		"call" = get_call_ui_data(),
		"tab" = ui_tab,
		"tabs" = get_tab_ui_data()
	)
	var/list/datum/component/material_container/containers = hive.get_material_containers()
	for_no_type_check(var/datum/component/material_container/container, containers)
		.["capacity"] += container.get_total_type_capacity(/decl/material/steel) / (1 MATERIAL_SHEET)
	for_no_type_check(var/decl/material/material_type, hive.accepted_materials)
		.["materials"] += list(alist(
			"id" = "[material_type]",
			"name" = material_type::name,
			"icon" = get_type_icon_css(material_type::sheet_path),
			"sheets" = floor(hive.get_material_amount(material_type, containers) / material_type::per_unit)
		))
	if(ui_tab == "purpose" && !hive.can_choose_purpose())
		ui_tab = "hivebots"
		.["tab"] = ui_tab
	switch(ui_tab)
		if("hivebots")
			add_hivebot_ui_data(.)
		if("base")
			add_base_ui_data(.)
		if("systems")
			add_system_ui_data(.)
		if("crew")
			add_crew_ui_data(.)
		if("purpose")
			add_purpose_ui_data(.)

/mob/living/silicon/hive_mainframe/proc/get_tab_ui_data()
	RETURN_TYPE(/list)

	var/ready = 0 // How many systems are waiting to be picked.
	if(isnull(hive.recovering_system))
		for_no_type_check(var/decl/hive_system/system, GET_DECL_SUBTYPE_INSTANCES(/decl/hive_system))
			if(!hive.has_system(system.type) && hive.is_system_available(system))
				ready++
	. = list(
		alist("id" = "hivebots", "name" = "Hivebots"),
		alist("id" = "base", "name" = "Base"),
		alist("id" = "systems", "name" = ready ? "Systems ([ready])" : "Systems"),
		alist("id" = "crew", "name" = "Crew")
	)
	if(hive.can_choose_purpose())
		. += list(alist("id" = "purpose", "name" = "Purpose"))

/mob/living/silicon/hive_mainframe/proc/add_hivebot_ui_data(alist/data)
	if(!(picked_hivebot in hive.hivebots))
		picked_hivebot = length(hive.hivebots) ? hive.hivebots[1] : null

	data["hivebots"] = list()
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hive.hivebots)
		data["hivebots"] += list(alist(
			"id" = "\ref[hivebot]",
			"name" = hivebot.name,
			"icon" = get_icon_css(hivebot.icon, hivebot.icon_state),
			"model" = hivebot.model?.display_name,
			"health" = "[hivebot.get_health_percent()]%",
			"picked" = hivebot == picked_hivebot
		))
	data["hivebot"] = picked_hivebot?.get_ui_data(src)
	data["assembling"] = null
	if(isnotnull(replacement_finish_time))
		data["assembling"] = get_replacement_text()

/mob/living/silicon/hive_mainframe/proc/add_base_ui_data(alist/data)
	data["base_power"] = hive.get_power_status()
	data["structures"] = list()
	picked_blueprint ||= GET_DECL_INSTANCE(/decl/hive_blueprint/generator)
	for_no_type_check(var/decl/hive_blueprint/blueprint, GET_DECL_SUBTYPE_INSTANCES(/decl/hive_blueprint))
		var/obj/machinery/hive/structure = hive.get_structure(blueprint.structure_type)
		data["structures"] += list(alist(
			"id" = "[blueprint.type]",
			"name" = blueprint.structure_type::name,
			"icon" = isnull(structure) ? get_type_icon_css(blueprint.structure_type) : get_icon_css(structure.icon, structure.icon_state),
			"status" = get_structure_status(blueprint),
			"built" = isnotnull(structure),
			"picked" = blueprint == picked_blueprint
		))

	if(!(picked_structure in hive.structures) || !istype(picked_structure, picked_blueprint.structure_type))
		picked_structure = hive.get_structure(picked_blueprint.structure_type)
	if(isnull(picked_structure))
		data["structure"] = get_unbuilt_ui_data(picked_blueprint)
		return
	data["structure"] = picked_structure.get_ui_data(src)
	data["structure"]["desc"] = picked_blueprint.description
	if(picked_blueprint.max_count > 1)
		add_several_ui_data(data["structure"])

// Returns the status of a type of structure, for the list of everything that we can build.
/mob/living/silicon/hive_mainframe/proc/get_structure_status(decl/hive_blueprint/blueprint)
	var/obj/machinery/hive/structure = hive.get_structure(blueprint.structure_type)
	if(isnull(structure))
		return hive.can_make_structure(blueprint) ? "Not Built" : "Not Recovered"
	if(blueprint.max_count > 1)
		return "[hive.count_structures(blueprint.structure_type)] / [blueprint.max_count] Built"
	return structure.get_ui_status()

// Adds everything that's needed to look at and build more than one of a type of structure.
/mob/living/silicon/hive_mainframe/proc/add_several_ui_data(alist/data)
	data["several"] = list()
	var/number = 1
	for_no_type_check(var/obj/machinery/hive/structure, hive.structures)
		if(istype(structure, picked_blueprint.structure_type))
			data["several"] += list(alist(
				"id" = "\ref[structure]",
				"name" = "[structure.name] [number++]",
				"status" = structure.get_ui_status(),
				"picked" = structure == picked_structure
			))
	if(hive.can_have_more(picked_blueprint))
		data["kit"] = get_kit_ui_data(picked_blueprint)

// Returns the page for a structure that we haven't built yet.
/mob/living/silicon/hive_mainframe/proc/get_unbuilt_ui_data(decl/hive_blueprint/blueprint)
	RETURN_TYPE(/alist)

	return alist(
		"name" = blueprint.structure_type::name,
		"desc" = blueprint.description,
		"icon" = get_type_icon_css(blueprint.structure_type),
		"status" = get_structure_status(blueprint),
		"built" = FALSE,
		"kit" = get_kit_ui_data(blueprint)
	)

// Returns the button and cost for making a structure's kit.
/mob/living/silicon/hive_mainframe/proc/get_kit_ui_data(decl/hive_blueprint/blueprint)
	RETURN_TYPE(/alist)

	var/can_make = hive.can_make_structure(blueprint)
	return alist(
		"type" = "[blueprint.type]",
		"cost" = get_cost_ui_data(blueprint.kit_cost),
		"available" = can_make && hive.has_materials(blueprint.kit_cost),
		"reason" = can_make ? null : "Recover [blueprint.required_system::name] first."
	)

/mob/living/silicon/hive_mainframe/proc/get_cost_ui_data(alist/cost)
	RETURN_TYPE(/list)

	. = list()
	var/list/datum/component/material_container/containers = hive.get_material_containers()
	for_no_type_check(var/decl/material/material_type, hive.accepted_materials) // Alists aren't in order.
		var/amount = cost[material_type]
		if(isnull(amount))
			continue
		. += list(alist(
			"text" = get_material_text(material_type, amount),
			"icon" = get_type_icon_css(material_type::sheet_path),
			"enough" = hive.get_material_amount(material_type, containers) >= amount
		))

/mob/living/silicon/hive_mainframe/proc/add_system_ui_data(alist/data)
	var/list/decl/hive_system/systems = GET_DECL_SUBTYPE_INSTANCES(/decl/hive_system)
	if(isnull(picked_system))
		picked_system = hive.recovering_system || systems[1]

	data["awake"] = "Awake for [get_minutes_text(floor(hive.awake_time / (1 MINUTE)))]"
	data["systems"] = list()
	for_no_type_check(var/decl/hive_system/system, systems)
		data["systems"] += list(alist(
			"id" = "[system.type]",
			"name" = system.name,
			"status" = get_system_status(system),
			"available" = hive.is_system_available(system),
			"picked" = system == picked_system
		))

	var/progress = hive.system_progress[picked_system.type] || 0
	var/is_recovered = hive.has_system(picked_system.type)
	var/is_recovering = hive.recovering_system == picked_system
	var/is_available = hive.is_system_available(picked_system)
	var/reason = null
	if(!is_available)
		reason = "This comes back to you the longer that you're awake, even without power."
	else if(!hive.has_full_power())
		GET_COMPONENT(node, /datum/component/hive_node)
		reason = node.is_connected() ? "There isn't enough power to make any progress." : "This only makes progress while the mainframe is connected to some power."
	else if(!is_recovering && isnotnull(hive.recovering_system))
		reason = "Only one can be recovered at a time. [hive.recovering_system.name] would stop, but keep its progress."
	data["system"] = alist(
		"id" = "[picked_system.type]",
		"name" = picked_system.name,
		"desc" = picked_system.description,
		"status" = get_system_status(picked_system),
		"recovered" = is_recovered,
		"recovering" = is_recovering,
		"available" = is_available,
		"started" = progress > 0,
		"progress" = progress / picked_system.recovery_time * 100,
		"progress_text" = "[round(progress / (1 MINUTE), 0.1)] of [get_minutes_text(picked_system.recovery_time / (1 MINUTE))] of power",
		"progress_class" = is_recovering && !hive.has_full_power() ? "average" : "good",
		"reason" = reason,
		"research" = get_research_text(picked_system.circuit_tech),
		"made_circuit" = (picked_system.type in hive.made_circuits),
		"cost" = get_cost_ui_data(hive.circuit_cost),
		"affordable" = hive.has_materials(hive.circuit_cost)
	)

/mob/living/silicon/hive_mainframe/proc/get_system_status(decl/hive_system/system)
	if(hive.has_system(system.type))
		return "Recovered"
	if(hive.recovering_system == system)
		return hive.has_full_power() ? "Recovering" : "Paused"
	if(!hive.is_system_available(system))
		return "In [get_minutes_text(ceil((system.available_time - hive.awake_time) / (1 MINUTE)))]"
	return hive.system_progress[system.type] ? "Started" : "Available"

/mob/living/silicon/hive_mainframe/proc/add_crew_ui_data(alist/data)
	data["heard_channels"] = jointext(list(CHANNEL_COMMON) + hive.get_heard_channels(), ", ")
	data["spoken_channels"] = isnull(hive.get_online_relay()) ? "Nothing" : CHANNEL_COMMON
	data["shared_ids"] = list()
	for_no_type_check(var/obj/item/card/id/id_card, hive.get_shared_ids())
		data["shared_ids"] += list(alist(
			"name" = id_card.registered_name,
			"job" = id_card.assignment,
			"access" = english_list(get_id_departments(id_card), "Nothing")
		))

/proc/get_minutes_text(minutes)
	return "[minutes] minute\s"

// Returns a time in seconds, or in minutes if there's at least one.
/proc/get_seconds_or_minutes_text(time)
	return time < 1 MINUTE ? "[round(time / (1 SECOND))] second\s" : get_minutes_text(round(time / (1 MINUTE), 0.1))

// Returns a description of what something costs, such as "10 steel and 5 glass".
/proc/get_cost_text(alist/cost)
	var/list/descriptions = list()
	for_no_type_check(var/decl/material/material_type, /datum/hive::accepted_materials) // Alists aren't in order.
		if(cost[material_type])
			descriptions += get_material_text(material_type, cost[material_type])
	return english_list(descriptions)

// Returns a description of some tech levels, such as "Magnets 5 and Programming 5".
/proc/get_research_text(alist/tech_levels)
	var/list/descriptions = list()
	for_no_type_check(var/decl/tech/tech, GET_DECL_SUBTYPE_INSTANCES(/decl/tech)) // Alists aren't in order.
		if(tech_levels[tech.type])
			descriptions += "[tech.short_name] [tech_levels[tech.type]]"
	return english_list(descriptions)

/mob/living/silicon/hive_mainframe/proc/get_power_ui_bar()
	RETURN_TYPE(/alist)

	GET_COMPONENT(node, /datum/component/hive_node)
	var/obj/machinery/hive/power_source/generator/generator = hive.get_structure(/obj/machinery/hive/power_source/generator)
	if(node.is_connected() && !node.powernet.generator_share)
		var/obj/machinery/hive/power_source/source = null
		for(var/obj/machinery/hive/power_source/possible_source in hive.structures)
			var/datum/component/hive_node/source_node = possible_source.power_node
			if(!source_node.supply || source_node.burns_fuel || source_node.powernet != node.powernet)
				continue
			if(isnull(source) || possible_source.ui_priority > source.ui_priority)
				source = possible_source
		if(isnotnull(source))
			return get_hive_bar("Power", 100, "<span class='hiveName'>[source.name]</span>", get_kilowatt_text(node.powernet.avail))
	if(isnull(generator))
		return get_hive_bar("Power", 0, "Emergency")
	if(generator.is_working() && !node.is_connected())
		return generator.get_fuel_bar("Power", "Disconnected")
	return generator.get_fuel_bar("Power", node.is_connected() ? null : "Emergency")

// Returns a warning about our power to show above everything else, or null if it's fine.
/mob/living/silicon/hive_mainframe/proc/get_ui_notice()
	GET_COMPONENT(node, /datum/component/hive_node)
	if(node.is_connected())
		return node.powernet.missing_power ? "There isn't enough power! We need another [get_kilowatt_text(node.powernet.missing_power)]." : null
	if(isnotnull(hive.get_powernet()))
		return "We aren't connected to any power!"

	var/highest_priority = -1
	for(var/obj/machinery/hive/power_source/source in hive.structures)
		var/problem = source.get_supply_problem()
		if(isnotnull(problem) && source.ui_priority > highest_priority)
			. = problem
			highest_priority = source.ui_priority

/mob/living/silicon/hive_mainframe/proc/get_law_ui_data()
	RETURN_TYPE(/list)

	. = list()
	if(isnotnull(laws.zeroth))
		. += list(alist("number" = "0", "text" = laws.zeroth))
	for(var/law in laws.ion)
		. += list(alist("number" = "?", "text" = law))
	var/number = 1
	for(var/law in laws.inherent + laws.supplied)
		if(length(law))
			. += list(alist("number" = "[number++]", "text" = law))

// Returns the data for one of the window's bars, which show a percentage unless they're given some text. The amount goes on the right.
/proc/get_hive_bar(label, percent, text = null, amount = null, bar_class = null)
	RETURN_TYPE(/alist)

	percent = clamp(round(percent), 0, 100)
	if(isnull(bar_class))
		bar_class = percent > 60 ? "good" : (percent > 25 ? "average" : "bad")
	text ||= "[percent]%"
	if(isnotnull(amount))
		text += "<span class='exoAmount'>[amount]</span>"
	return alist(
		"label" = label,
		"percent" = percent,
		"text" = text,
		"bar_class" = bar_class
	)

/*
 * Hivebots
 */
// Returns how far we are from being destroyed, as a percentage.
/mob/living/silicon/robot/hivebot/proc/get_health_percent()
	var/death_health = get_death_health()
	return clamp(round((health - death_health) / (maxHealth - death_health) * 100), 0, 100)

// Returns why our mainframe can't take control of us, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_control_problem(mob/living/silicon/hive_mainframe/mainframe)
	if(autonomous)
		return "It has a mind of its own."
	if(on_offer)
		return "Its autonomy is being activated."
	if(!mainframe.hive.is_in_range(src))
		return "It's out of range."
	if(!has_power)
		return "It's out of power."
	return can_be_controlled_by(mainframe) ? null : "It isn't responding."

// Returns why our cover can't be locked or unlocked, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_cover_problem()
	if(!hive.is_in_range(src))
		return "It's out of range."
	return opened ? "Its cover is open." : null

// Returns our page for the Hivebots tab.
/mob/living/silicon/robot/hivebot/proc/get_ui_data(mob/living/silicon/hive_mainframe/mainframe)
	RETURN_TYPE(/alist)

	var/area/place = GET_AREA(src)
	return alist(
		"id" = "\ref[src]",
		"name" = name,
		"icon" = get_icon_css(icon, icon_state),
		"model" = model?.display_name,
		"place" = istype(loc, /obj/machinery/hive) ? capitalize(loc.name) : place?.name,
		"bars" = list(
			get_hive_bar("Health", get_health_percent()),
			isnull(cell) ? get_hive_bar("Power cell", 0, "No Power Cell") : get_hive_bar("Power cell", cell.percent())
		),
		"problem" = get_control_problem(mainframe),
		"cover_problem" = get_cover_problem(),
		"locked" = !!locked,
		"in_range" = hive.is_in_range(src),
		"viewed" = mainframe.viewed_thing == src,
		"reset_problem" = get_reset_problem(mainframe),
		"autonomous" = autonomous,
		"on_offer" = on_offer,
		"can_reclaim" = can_reclaim(),
		"offer_problem" = get_offer_problem(mainframe),
		"can_warp" = isnotnull(hive.get_structure(/obj/machinery/hive/warp_beacon)),
		"warp_problem" = get_mainframe_warp_problem(mainframe)
	)

// Returns why our mainframe can't warp us home, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_mainframe_warp_problem(mob/living/silicon/hive_mainframe/mainframe)
	if(isnotnull(key) && mainframe.deployed_shell != src)
		return "Somebody else is inside it."
	return get_warp_problem()

/*
 * Buttons
 */
/mob/living/silicon/hive_mainframe/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(user != src || stat != CONSCIOUS)
		return

	if(topic.has("tab"))
		var/tab = topic.get("tab")
		if(tab in list("hivebots", "base", "systems", "crew", "purpose"))
			ui_tab = tab

	else if(topic.has("pick_hivebot"))
		picked_hivebot = locate(topic.get("pick_hivebot")) in hive.hivebots

	else if(topic.has("pick_structure"))
		picked_blueprint = topic.get_decl("pick_structure", /decl/hive_blueprint) || picked_blueprint

	else if(topic.has("pick_number"))
		picked_structure = (locate(topic.get("pick_number")) in hive.structures) || picked_structure

	else if(topic.has("ask_call"))
		is_confirming_call = TRUE

	else if(topic.has("cancel_call"))
		is_confirming_call = FALSE

	else if(topic.has("start_call"))
		is_confirming_call = FALSE
		hive.start_call()

	else if(topic.has("stop_call"))
		is_confirming_call = FALSE
		hive.stop_call()

	else if(topic.has("ask_purpose"))
		confirming_purpose = topic.get_decl("ask_purpose", /decl/hive_purpose)

	else if(topic.has("cancel_purpose"))
		confirming_purpose = null

	else if(topic.has("choose_purpose"))
		confirming_purpose = null
		hive.choose_purpose(topic.get_decl("choose_purpose", /decl/hive_purpose))

	else if(topic.has("decrypt"))
		var/obj/machinery/hive/relay/relay = hive.get_structure(/obj/machinery/hive/relay)
		relay?.start_decrypting(topic.get("decrypt"))

	else if(topic.has("drop_channel"))
		hive.drop_channel(topic.get("drop_channel"))

	else if(topic.has("pick_system"))
		picked_system = topic.get_decl("pick_system", /decl/hive_system) || picked_system

	else if(topic.has("recover"))
		var/decl/hive_system/system = topic.get_decl("recover", /decl/hive_system)
		if(isnotnull(system))
			hive.recover_system(system)

	else if(topic.has("make_circuit"))
		var/decl/hive_system/system = topic.get_decl("make_circuit", /decl/hive_system)
		var/obj/item/hive_circuit/circuit = isnull(system) ? null : hive.make_circuit(system)
		if(isnotnull(circuit))
			to_chat(src, SPAN_INFO("You make \a [circuit]."))

	else if(topic.has("control"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("control")) in hive.hivebots
		if(isnotnull(hivebot))
			control_shell(hivebot)

	else if(topic.has("view"))
		view_thing(locate(topic.get("view")) in (hive.hivebots + hive.structures))

	else if(topic.has("stop_viewing"))
		view_thing(null)

	else if(topic.has("cover"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("cover")) in hive.hivebots
		if(isnotnull(hivebot) && isnull(hivebot.get_cover_problem()))
			hivebot.locked = !hivebot.locked
			to_chat(src, SPAN_INFO("You [hivebot.locked ? "lock" : "unlock"] [hivebot]'s cover."))

	else if(topic.has("reset_model"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("reset_model")) in hive.hivebots
		if(isnotnull(hivebot) && isnull(hivebot.get_reset_problem(src)))
			hivebot.reset_model()
			to_chat(hivebot, SPAN_NOTICE("Your model has been reset. Use your model button to pick another."))

	else if(topic.has("activate_autonomy"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("activate_autonomy")) in hive.hivebots
		if(isnotnull(hivebot) && !hivebot.on_offer && !hivebot.autonomous && isnull(hivebot.get_offer_problem(src)))
			hivebot.offer_to_ghosts()

	else if(topic.has("cancel_autonomy"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("cancel_autonomy")) in hive.hivebots
		if(isnotnull(hivebot))
			hivebot.on_offer = FALSE

	else if(topic.has("reclaim"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("reclaim")) in hive.hivebots
		hivebot?.reclaim()

	else if(topic.has("warp"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("warp")) in hive.hivebots
		if(isnotnull(hivebot) && isnull(hivebot.get_mainframe_warp_problem(src)))
			var/obj/machinery/hive/warp_beacon/beacon = hive.get_structure(/obj/machinery/hive/warp_beacon)
			spawn(0)
				beacon.warp(hivebot)

	else if(topic.has("build_hivebot"))
		var/obj/machinery/hive/fabricator/fabricator = locate(topic.get("build_hivebot")) in hive.structures
		if(istype(fabricator))
			fabricator.start_building()

	else if(topic.has("cancel_hivebot"))
		var/obj/machinery/hive/fabricator/fabricator = locate(topic.get("cancel_hivebot")) in hive.structures
		if(istype(fabricator))
			fabricator.cancel_building()

	else if(topic.has("make_kit"))
		var/decl/hive_blueprint/blueprint = topic.get_decl("make_kit", /decl/hive_blueprint)
		var/obj/item/hive_kit/kit = isnull(blueprint) ? null : hive.make_kit(blueprint)
		if(isnotnull(kit))
			to_chat(src, SPAN_INFO("You make \a [kit]."))

	else if(topic.has("drop"))
		var/decl/material/material_type = topic.get_path("drop")
		if(material_type in hive.accepted_materials)
			var/sheets = topic.has("amount") ? clamp(round(topic.get_num("amount")), 0, /obj/item/stack/sheet::max_amount) : INFINITY
			var/dropped = hive.drop_materials(material_type, sheets)
			if(dropped)
				to_chat(src, SPAN_INFO("You drop [dropped] [lowertext(material_type::name)]."))

/*
 * Viewing
 */
// Moves our view to one of our hivebots or structures, or back to us if it's null or out of range.
/mob/living/silicon/hive_mainframe/proc/view_thing(atom/movable/thing)
	viewed_thing = isnotnull(thing) && hive.is_in_range(thing) ? thing : null
	if(isnull(viewed_thing))
		reset_view(null)
	else // Nothing can be seen from inside of something else.
		reset_view(isturf(viewed_thing.loc) ? viewed_thing : viewed_thing.loc)

// Keeps our view in the right place, or brings it back if whatever we're viewing has been destroyed or has left our hive.
/mob/living/silicon/hive_mainframe/proc/check_viewed_thing()
	if(isnotnull(viewed_thing))
		view_thing((viewed_thing in (hive.hivebots + hive.structures)) ? viewed_thing : null)

// Our view is reset when our player comes back.
/mob/living/silicon/hive_mainframe/Logout()
	. = ..()
	viewed_thing = null