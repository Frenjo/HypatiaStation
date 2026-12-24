/*
 * Hivebot Mainframe Window
 *
 * Everything for the mainframe's NanoUI window, which uses nano/templates/hivebot_mainframe.tmpl and nano/css/hivebot_mainframe.css.
 * Each structure provides its own page for the Hive tab, see structures/_structure.dm. Kits are made with the build bar, see mainframe_hud.dm.
 */
/mob/living/silicon/hivebot_mainframe
	var/ui_tab = "hive"
	var/atom/movable/picked_thing = null // The hivebot or structure whose page we're looking at. If it's null then it's our own.
	var/decl/hivebot_system/picked_system = null

	var/atom/movable/viewed_thing = null // The hivebot, structure or implant that we're looking through, if there is one.

/mob/living/silicon/hivebot_mainframe/verb/open_window()
	set category = PANEL_SILICON_COMMANDS
	set name = "Open Window"
	set desc = "Manage your hivebots, base and systems."

	ui_interact(src)

// The button which does the same thing.
/datum/action/open_hivebot_window
	name = "Open Window"
	check_flags = ACTION_CHECK_CONSCIOUS
	button_icon = 'icons/hud/silicon_action.dmi'
	button_icon_state = "hivebot_main"

/datum/action/open_hivebot_window/trigger()
	. = ..()
	if(!.)
		return
	var/mob/living/silicon/hivebot_mainframe/mainframe = owner
	mainframe.ui_interact(mainframe)

/mob/living/silicon/hivebot_mainframe/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(user != src) // They've taken control of a hivebot.
		ui?.close()
		return

	var/alist/data = get_ui_data()
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		var/title = name == initial(name) ? "HIVEBot Mainframe" : "HIVEBot Mainframe \"[name]\""
		ui = new /datum/nanoui(user, src, ui_key, "hivebot_mainframe.tmpl", title, 910, 660)
		ui.add_stylesheet("fabrication.css")
		ui.add_stylesheet("exosuit.css")
		ui.add_stylesheet("hivebot.css")
		ui.add_stylesheet("hivebot_mainframe.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// Opens our window on the page of one of our hivebots or structures.
/mob/living/silicon/hivebot_mainframe/proc/open_page(atom/movable/thing)
	ui_tab = "hive"
	picked_thing = thing
	ui_interact(src)

/mob/living/silicon/hivebot_mainframe/get_nanoui_status(mob/user)
	return user == src && stat == CONSCIOUS ? STATUS_INTERACTIVE : STATUS_DISABLED

/*
 * Data
 */
/mob/living/silicon/hivebot_mainframe/proc/get_ui_data()
	RETURN_TYPE(/alist)

	. = alist(
		"viewing" = isnotnull(viewed_thing),
		"at_radar" = isnotnull(get_camera_radar()),
		"bars" = list(
			get_integrity_ui_bar(),
			get_power_ui_bar()
		),
		"capacity" = 0,
		"materials" = list(),
		"notice" = get_ui_notice(),
		"tab" = ui_tab,
		"tabs" = get_tab_ui_data()
	)
	var/list/datum/component/material_container/containers = hivebot_hive.get_material_containers()
	for_no_type_check(var/datum/component/material_container/container, containers)
		.["capacity"] += container.get_total_type_capacity(/decl/material/steel) / (1 MATERIAL_SHEET)
	for_no_type_check(var/decl/material/material_type, hivebot_hive.accepted_materials)
		.["materials"] += list(alist(
			"id" = "[material_type]",
			"name" = material_type::name,
			"icon" = get_type_icon_css(material_type::sheet_path),
			"sheets" = floor(hivebot_hive.get_material_amount(material_type, containers) / material_type::per_unit)
		))
	switch(ui_tab)
		if("hive")
			add_hive_ui_data(.)
		if("systems")
			add_system_ui_data(.)
		if("crew")
			add_crew_ui_data(.)
		if("orders")
			.["laws"] = get_law_ui_data()
			.["call"] = get_call_ui_data()
			if(hivebot_hive.can_choose_purpose())
				add_purpose_ui_data(.)

/mob/living/silicon/hivebot_mainframe/proc/get_tab_ui_data()
	RETURN_TYPE(/list)

	var/ready = 0 // How many systems are waiting to be picked.
	if(isnull(hivebot_hive.recovering_system))
		for_no_type_check(var/decl/hivebot_system/system, GET_DECL_SUBTYPE_INSTANCES(/decl/hivebot_system))
			if(!hivebot_hive.has_system(system.type) && hivebot_hive.is_system_available(system))
				ready++
	var/orders_name = "Orders"
	if(hivebot_hive.call_state == HIVEBOT_CALL_RUNNING)
		orders_name = "Orders (Calling)"
	else if(hivebot_hive.can_choose_purpose())
		orders_name = "Orders (1)"
	return list(
		alist("id" = "hive", "name" = "Hive"),
		alist("id" = "systems", "name" = ready ? "Systems ([ready])" : "Systems"),
		alist("id" = "crew", "name" = "Crew"),
		alist("id" = "orders", "name" = orders_name)
	)

// Adds a tile for ourselves and each of our hivebots and structures, and the page for whichever is picked.
/mob/living/silicon/hivebot_mainframe/proc/add_hive_ui_data(alist/data)
	var/list/hivebot_tiles = list(get_tile_ui_data(src, "Mainframe", round(health / maxHealth * 100), null, FALSE))
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebot_hive.hivebots)
		hivebot_tiles += list(get_tile_ui_data(hivebot, hivebot.name, hivebot.get_health_percent(), isnull(hivebot.cell) ? null : round(hivebot.cell.percent()), hivebot.stat == DEAD, hivebot.get_ui_icon()))
	var/list/structure_tiles = list()
	for_no_type_check(var/obj/machinery/hivebot/structure, hivebot_hive.structures)
		structure_tiles += list(get_tile_ui_data(structure, structure.get_label(), round(structure.health / structure.max_health * 100), structure.get_ui_charge(), structure.has_ui_problem()))

	data["groups"] = list(
		alist(
			"name" = "Hivebots",
			"text" = "[hivebot_hive.count_hivebots()] / [hivebot_hive.get_max_hivebots()]",
			"tiles" = hivebot_tiles,
			"note" = isnull(replacement_finish_time) ? null : "Assembling a hivebot, [get_replacement_text()]."
		),
		alist(
			"name" = "Structures",
			"text" = "[length(structure_tiles)] built",
			"tiles" = structure_tiles,
			"note" = length(structure_tiles) ? null : "We haven't built anything yet."
		)
	)
	if(length(hivebot_hive.summoned))
		var/list/summoned_tiles = list()
		for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, hivebot_hive.summoned)
			summoned_tiles += list(get_tile_ui_data(hivebot, hivebot.get_label(), round(hivebot.health / hivebot.maxHealth * 100), null, hivebot.has_ui_problem(), hivebot.get_ui_icon()))
		data["groups"] += list(alist(
			"name" = "Summoned Hivebots",
			"text" = "[length(summoned_tiles)] / [HIVEBOT_MAX_SUMMONED]",
			"tiles" = summoned_tiles,
			"note" = null
		))

	if(picked_thing in hivebot_hive.hivebots)
		var/mob/living/silicon/robot/hivebot/hivebot = picked_thing
		data["hivebot"] = hivebot.get_ui_data(src)
	else if(picked_thing in hivebot_hive.structures)
		var/obj/machinery/hivebot/structure = picked_thing
		data["structure"] = structure.get_ui_data(src)
	else if(picked_thing in hivebot_hive.summoned)
		var/mob/living/simple/hostile/hivebot/summoned/hivebot = picked_thing
		data["structure"] = hivebot.get_ui_data(src)
	else
		data["structure"] = alist(
			"name" = "Mainframe",
			"desc" = "This is us. If it's destroyed, we have to move to a hivebot, and can't come back.",
			"icon" = get_icon_css(icon, icon_state),
			"status" = "Awake",
			"problem" = FALSE,
			"bars" = list(get_integrity_ui_bar()),
			"parts" = list(),
			"holds_materials" = TRUE
		)
		data["mainframe"] = alist( // For our buttons.
			"can_control" = !!length(get_available_shells()),
			"has_radar" = !!length(hivebot_hive.get_online_structures(/obj/machinery/hivebot/radar))
		)

/mob/living/silicon/hivebot_mainframe/proc/get_tile_ui_data(atom/movable/thing, label, health_percent, charge_percent, has_problem, icon_css = null)
	RETURN_TYPE(/alist)

	return alist(
		"id" = "\ref[thing]",
		"name" = label,
		"icon" = icon_css || get_icon_css(thing.icon, thing.icon_state),
		"health" = clamp(health_percent, 0, 100),
		"health_class" = health_percent > 60 ? "" : (health_percent > 25 ? "average" : "bad"),
		"charge" = charge_percent,
		"problem" = has_problem,
		"picked" = thing == picked_thing || (thing == src && isnull(picked_thing))
	)

/mob/living/silicon/hivebot_mainframe/proc/get_cost_ui_data(alist/cost)
	RETURN_TYPE(/list)

	. = list()
	var/list/datum/component/material_container/containers = hivebot_hive.get_material_containers()
	for_no_type_check(var/decl/material/material_type, hivebot_hive.accepted_materials) // Alists aren't in order.
		var/amount = cost[material_type]
		if(isnull(amount))
			continue
		. += list(alist(
			"text" = get_material_text(material_type, amount),
			"icon" = get_type_icon_css(material_type::sheet_path),
			"enough" = hivebot_hive.get_material_amount(material_type, containers) >= amount
		))

/mob/living/silicon/hivebot_mainframe/proc/add_system_ui_data(alist/data)
	var/list/decl/hivebot_system/systems = GET_DECL_SUBTYPE_INSTANCES(/decl/hivebot_system)
	if(isnull(picked_system))
		picked_system = hivebot_hive.recovering_system || systems[1]

	data["awake"] = "Awake for [get_minutes_text(floor(hivebot_hive.awake_time / (1 MINUTE)))]"
	data["systems"] = list()
	for_no_type_check(var/decl/hivebot_system/system, systems)
		data["systems"] += list(alist(
			"id" = "[system.type]",
			"name" = system.name,
			"status" = get_system_status(system),
			"available" = hivebot_hive.is_system_available(system),
			"recovered" = hivebot_hive.has_system(system.type),
			"progress" = clamp(round(hivebot_hive.system_progress[system.type] / system.recovery_time * 100), 0, 100),
			"picked" = system == picked_system
		))

	var/progress = hivebot_hive.system_progress[picked_system.type] || 0
	var/is_recovered = hivebot_hive.has_system(picked_system.type)
	var/is_recovering = hivebot_hive.recovering_system == picked_system
	var/is_available = hivebot_hive.is_system_available(picked_system)
	var/reason = null
	if(!is_available)
		reason = "This comes back to you the longer that you're awake, even without power."
	else if(!hivebot_hive.has_full_power())
		GET_COMPONENT(node, /datum/component/hivebot_node)
		reason = node.is_connected() ? "There isn't enough power to make any progress." : "This only makes progress while the mainframe is connected to some power."
	else if(!is_recovering && isnotnull(hivebot_hive.recovering_system))
		reason = "Only one can be recovered at a time. [hivebot_hive.recovering_system.name] would stop, but keep its progress."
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
		"progress_class" = is_recovering && !hivebot_hive.has_full_power() ? "average" : "good",
		"reason" = reason,
		"research" = get_research_text(picked_system.circuit_tech),
		"made_circuit" = (picked_system.type in hivebot_hive.made_circuits),
		"cost" = get_cost_ui_data(hivebot_hive.circuit_cost),
		"affordable" = hivebot_hive.has_materials(hivebot_hive.circuit_cost)
	)

/mob/living/silicon/hivebot_mainframe/proc/get_system_status(decl/hivebot_system/system)
	if(hivebot_hive.has_system(system.type))
		return "Recovered"
	if(hivebot_hive.recovering_system == system)
		return hivebot_hive.has_full_power() ? "Recovering" : "Paused"
	if(!hivebot_hive.is_system_available(system))
		return "In [get_minutes_text(ceil((system.available_time - hivebot_hive.awake_time) / (1 MINUTE)))]"
	return hivebot_hive.system_progress[system.type] ? "Started" : "Available"

/mob/living/silicon/hivebot_mainframe/proc/add_crew_ui_data(alist/data)
	add_implant_ui_data(data)
	add_link_ui_data(data)
	data["heard_channels"] = jointext(list(CHANNEL_COMMON) + hivebot_hive.get_heard_channels(), ", ")
	data["spoken_channels"] = !length(hivebot_hive.get_online_relays()) ? "Nothing" : CHANNEL_COMMON
	data["shared_ids"] = list()
	for_no_type_check(var/obj/item/card/id/id_card, hivebot_hive.get_shared_ids())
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
	for_no_type_check(var/decl/material/material_type, /datum/hivebot_hive::accepted_materials) // Alists aren't in order.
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

/mob/living/silicon/hivebot_mainframe/proc/get_integrity_ui_bar()
	RETURN_TYPE(/alist)

	return get_hivebot_bar("Integrity", health / maxHealth * 100, null, "[round(max(health, 0))] / [maxHealth]")

/mob/living/silicon/hivebot_mainframe/proc/get_power_ui_bar()
	RETURN_TYPE(/alist)

	GET_COMPONENT(node, /datum/component/hivebot_node)
	if(!node.is_connected())
		return get_hivebot_bar("Power", 0, isnull(hivebot_hive.get_powernet()) ? "Emergency" : "Disconnected")
	var/datum/powernet/hivebot/powernet = node.powernet
	return get_hivebot_bar("Power", powernet.load / powernet.avail * 100, "Using [get_kilowatt_text(powernet.load)] of [get_kilowatt_text(powernet.avail)]", null, powernet.missing_power ? "bad" : "good")

// Returns a warning about our power to show above everything else, or null if it's fine.
/mob/living/silicon/hivebot_mainframe/proc/get_ui_notice()
	GET_COMPONENT(node, /datum/component/hivebot_node)
	if(node.is_connected())
		return node.powernet.missing_power ? "There isn't enough power! We need another [get_kilowatt_text(node.powernet.missing_power)]." : null
	if(isnotnull(hivebot_hive.get_powernet()))
		return "We aren't connected to any power!"

	var/highest_priority = -1
	for(var/obj/machinery/hivebot/power_source/source in hivebot_hive.structures)
		var/problem = source.get_supply_problem()
		if(isnotnull(problem) && source.ui_priority > highest_priority)
			. = problem
			highest_priority = source.ui_priority

/mob/living/silicon/hivebot_mainframe/proc/get_law_ui_data()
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
/proc/get_hivebot_bar(label, percent, text = null, amount = null, bar_class = null)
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

// Adds a bar for something that takes a while, and loses progress while it's paused. Its progress is from 0 to 1.
/proc/add_timed_bar_ui_data(alist/data, progress, total_time, is_paused)
	var/total_minutes = total_time / (1 MINUTE)
	data["percent"] = progress * 100
	data["bar_class"] = is_paused ? "average" : "good"
	data["bar_text"] = is_paused ? "Paused, losing progress" : "[round(progress * total_minutes, 0.1)] of [get_minutes_text(total_minutes)]"

/*
 * Hivebots
 */
// Returns how far we are from being destroyed, as a percentage.
/mob/living/silicon/robot/hivebot/proc/get_health_percent()
	var/death_health = get_death_health()
	return clamp(round((health - death_health) / (maxHealth - death_health) * 100), 0, 100)

// Returns why our cover can't be locked or unlocked, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_cover_problem()
	if(!hivebot_hive.is_in_range(src))
		return "It's out of range."
	return opened ? "Its cover is open." : null

// Returns the CSS for showing us in the window. Our eyes and tools are only there while they are on our sprite.
/mob/living/silicon/robot/hivebot/proc/get_ui_icon()
	return get_icon_css(icon, icon_state, is_lit() ? list("eyes-[icon_state]", "tools-[icon_state]") : null)

// Returns our page for the Hive tab.
/mob/living/silicon/robot/hivebot/proc/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	RETURN_TYPE(/alist)

	var/list/warps = list()
	for(var/obj/machinery/hivebot/warp_beacon/beacon in hivebot_hive.structures)
		warps += list(alist(
			"id" = "\ref[beacon]",
			"text" = hivebot_hive.count_structures(beacon.type) > 1 ? "Warp to Beacon [beacon.number]" : "Warp Home",
			"problem" = get_mainframe_warp_problem(mainframe, beacon)
		))
	var/area/place = GET_AREA(src)
	return alist(
		"id" = "\ref[src]",
		"name" = name,
		"icon" = get_ui_icon(),
		"model" = model?.display_name,
		"place" = istype(loc, /obj/machinery/hivebot) ? capitalize(loc.name) : place?.name,
		"bars" = list(
			get_hivebot_bar("Health", get_health_percent()),
			isnull(cell) ? get_hivebot_bar("Power cell", 0, "No Power Cell") : get_hivebot_bar("Power cell", cell.percent())
		),
		"problem" = get_control_problem(mainframe),
		"cover_problem" = get_cover_problem(),
		"locked" = !!locked,
		"in_range" = hivebot_hive.is_in_range(src),
		"viewed" = mainframe.viewed_thing == src,
		"reset_problem" = get_reset_problem(mainframe),
		"autonomous" = autonomous,
		"on_offer" = on_offer,
		"can_reclaim" = can_reclaim(),
		"offer_problem" = get_offer_problem(mainframe),
		"has_interface" = isnotnull(shell_interface),
		"is_link_cut" = is_link_cut,
		"warps" = warps,
		"notes" = get_ui_notes(mainframe, warps)
	)

// Returns what our page says about each of its buttons, such as why one can't be used.
/mob/living/silicon/robot/hivebot/proc/get_ui_notes(mob/living/silicon/hivebot_mainframe/mainframe, list/alist/warps)
	RETURN_TYPE(/list)

	. = list()
	var/control_problem = get_control_problem(mainframe)
	if(isnotnull(control_problem))
		. += list(alist("name" = "Control", "text" = control_problem))
	. += list(alist("name" = "Cover", "text" = get_cover_problem() || "It has to be unlocked before anybody can open it and reach the power cell."))
	. += list(alist("name" = "Model", "text" = get_reset_problem(mainframe) || "It picks a new one after it's reset."))

	var/autonomy_text = null
	if(autonomous)
		autonomy_text = can_reclaim() ? "Its mind has been silent for a while." : "It has a mind of its own, and obeys us."
	else if(on_offer)
		autonomy_text = "Waiting for a mind to wake in it."
	else
		autonomy_text = get_offer_problem(mainframe) || "It wakes with a mind of its own, so we can no longer control it."
	. += list(alist("name" = "Autonomy", "text" = autonomy_text))

	if(isnotnull(shell_interface))
		. += list(alist("name" = "AI Link", "text" = get_link_text()))
	var/can_warp = FALSE
	for_no_type_check(var/alist/warp, warps)
		if(isnull(warp["problem"]))
			can_warp = TRUE
		else
			. += list(alist("name" = warp["text"], "text" = warp["problem"]))
	if(can_warp)
		. += list(alist("name" = "Warping", "text" = "It has to stay still while it warps."))

// Returns why our mainframe can't warp us to a beacon, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_mainframe_warp_problem(mob/living/silicon/hivebot_mainframe/mainframe, obj/machinery/hivebot/warp_beacon/beacon)
	if(isnotnull(key) && mainframe.deployed_shell != src)
		return "Somebody else is inside it."
	return beacon.get_warp_problem(src)

/*
 * Buttons
 */
/mob/living/silicon/hivebot_mainframe/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(user != src || stat != CONSCIOUS)
		return

	if(topic.has("tab"))
		var/tab = topic.get("tab")
		if(tab in list("hive", "systems", "crew", "orders"))
			ui_tab = tab

	else if(topic.has("pick"))
		picked_thing = locate(topic.get("pick")) in (hivebot_hive.hivebots + hivebot_hive.structures + hivebot_hive.summoned)

	else if(topic.has("ask_call"))
		is_confirming_call = TRUE

	else if(topic.has("cancel_call"))
		is_confirming_call = FALSE

	else if(topic.has("start_call"))
		is_confirming_call = FALSE
		hivebot_hive.start_call()

	else if(topic.has("stop_call"))
		is_confirming_call = FALSE
		hivebot_hive.stop_call()

	else if(topic.has("ask_purpose"))
		confirming_purpose = topic.get_decl("ask_purpose", /decl/hivebot_purpose)

	else if(topic.has("cancel_purpose"))
		confirming_purpose = null

	else if(topic.has("choose_purpose"))
		confirming_purpose = null
		hivebot_hive.choose_purpose(topic.get_decl("choose_purpose", /decl/hivebot_purpose))

	else if(topic.has("decrypt"))
		var/obj/machinery/hivebot/relay/relay = locate(topic.get("relay")) in hivebot_hive.structures
		if(istype(relay))
			relay.start_decrypting(topic.get("decrypt"))

	else if(topic.has("drop_channel"))
		hivebot_hive.drop_channel(topic.get("drop_channel"))

	else if(topic.has("pick_system"))
		picked_system = topic.get_decl("pick_system", /decl/hivebot_system) || picked_system

	else if(topic.has("recover"))
		var/decl/hivebot_system/system = topic.get_decl("recover", /decl/hivebot_system)
		if(isnotnull(system))
			hivebot_hive.recover_system(system)

	else if(topic.has("make_circuit"))
		var/decl/hivebot_system/system = topic.get_decl("make_circuit", /decl/hivebot_system)
		var/obj/item/hivebot_circuit/circuit = isnull(system) ? null : hivebot_hive.make_circuit(system)
		if(isnotnull(circuit))
			to_chat(src, SPAN_INFO("You make \a [circuit]."))

	else if(topic.has("control"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("control")) in hivebot_hive.hivebots
		if(isnotnull(hivebot))
			control_shell(hivebot)

	else if(topic.has("select_shell"))
		spawn(0)
			select_shell()

	else if(topic.has("view"))
		view_thing(locate(topic.get("view")) in hivebot_hive.get_viewable_things())
		var/obj/item/implant/hivebot/implant = viewed_thing
		if(istype(implant))
			implant.feel_watched()

	else if(topic.has("stop_viewing"))
		view_thing(null)

	else if(topic.has("jump_to_radar"))
		var/obj/machinery/hivebot/radar/radar = locate(topic.get("jump_to_radar")) in hivebot_hive.structures
		if(istype(radar) && radar.is_reachable())
			anchor_to_radar(radar)

	else if(topic.has("select_radar"))
		spawn(0)
			select_radar()

	else if(topic.has("leave_radar"))
		anchor_to_radar(null)

	else if(topic.has("make_implant"))
		var/obj/item/implantcase/hivebot/implant_case = hivebot_hive.make_implant()
		if(isnotnull(implant_case))
			to_chat(src, SPAN_INFO("You make \a [implant_case]."))

	else if(topic.has("make_link"))
		var/obj/item/robot_part/component/binary_communication_device/hivebot/link = hivebot_hive.make_link()
		if(isnotnull(link))
			to_chat(src, SPAN_INFO("You make \a [link]."))

	else if(topic.has("implant_link"))
		var/obj/item/implant/hivebot/implant = locate(topic.get("implant_link")) in hivebot_hive.implants
		implant?.toggle_link()

	else if(topic.has("cover"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("cover")) in hivebot_hive.hivebots
		if(isnotnull(hivebot) && isnull(hivebot.get_cover_problem()))
			hivebot.locked = !hivebot.locked
			to_chat(src, SPAN_INFO("You [hivebot.locked ? "lock" : "unlock"] [hivebot]'s cover."))

	else if(topic.has("reset_model"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("reset_model")) in hivebot_hive.hivebots
		if(isnotnull(hivebot) && isnull(hivebot.get_reset_problem(src)))
			hivebot.reset_model()
			to_chat(hivebot, SPAN_NOTICE("Your model has been reset. Use your model button to pick another."))

	else if(topic.has("ai_link"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("ai_link")) in hivebot_hive.hivebots
		hivebot?.toggle_link()

	else if(topic.has("activate_autonomy"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("activate_autonomy")) in hivebot_hive.hivebots
		if(isnotnull(hivebot) && !hivebot.on_offer && !hivebot.autonomous && isnull(hivebot.get_offer_problem(src)))
			hivebot.offer_to_ghosts()

	else if(topic.has("cancel_autonomy"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("cancel_autonomy")) in hivebot_hive.hivebots
		if(isnotnull(hivebot))
			hivebot.on_offer = FALSE

	else if(topic.has("reclaim"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("reclaim")) in hivebot_hive.hivebots
		hivebot?.reclaim()

	else if(topic.has("warp"))
		var/mob/living/silicon/robot/hivebot/hivebot = locate(topic.get("warp")) in hivebot_hive.hivebots
		var/obj/machinery/hivebot/warp_beacon/beacon = locate(topic.get("beacon")) in hivebot_hive.structures
		if(isnotnull(hivebot) && istype(beacon) && isnull(hivebot.get_mainframe_warp_problem(src, beacon)))
			spawn(0)
				beacon.warp(hivebot)

	else if(topic.has("summon"))
		var/obj/machinery/hivebot/warp_beacon/beacon = locate(topic.get("summon")) in hivebot_hive.structures
		if(istype(beacon))
			beacon.summon_hivebots(text2path(topic.get("type")))

	else if(topic.has("build_hivebot"))
		var/obj/machinery/hivebot/fabricator/fabricator = locate(topic.get("build_hivebot")) in hivebot_hive.structures
		if(istype(fabricator))
			fabricator.start_building()

	else if(topic.has("cancel_hivebot"))
		var/obj/machinery/hivebot/fabricator/fabricator = locate(topic.get("cancel_hivebot")) in hivebot_hive.structures
		if(istype(fabricator))
			fabricator.cancel_building()

	else if(topic.has("drop"))
		var/decl/material/material_type = topic.get_path("drop")
		if(material_type in hivebot_hive.accepted_materials)
			var/sheets = topic.has("amount") ? clamp(round(topic.get_num("amount")), 0, /obj/item/stack/sheet::max_amount) : INFINITY
			var/dropped = hivebot_hive.drop_materials(material_type, sheets)
			if(dropped)
				to_chat(src, SPAN_INFO("You drop [dropped] [lowertext(material_type::name)]."))

// Deselects something that isn't part of our hive any more.
/mob/living/silicon/hivebot_mainframe/proc/forget_thing(atom/movable/thing)
	if(picked_thing == thing)
		picked_thing = null
	if(thing in picked_summoned)
		picked_summoned.Remove(thing)
		update_picked_summoned()

/*
 * Viewing
 */
// Moves our view to one of our hivebots, structures or implants. If it's null or out of range, this goes back to our radar if our camera's
// anchored there, or to us if it isn't.
/mob/living/silicon/hivebot_mainframe/proc/view_thing(atom/movable/thing)
	viewed_thing = isnotnull(thing) && hivebot_hive.is_in_range(thing) ? thing : null
	var/atom/movable/view_from = viewed_thing || get_camera_radar()
	while(ismovable(view_from?.loc)) // Nothing can be seen from inside of something else.
		view_from = view_from.loc
	reset_view(view_from)
	update_radar_view()

// Keeps our view in the right place, or brings it back if we can't see through whatever we're viewing any more.
/mob/living/silicon/hivebot_mainframe/proc/check_viewed_thing()
	if(isnotnull(viewed_thing) || isnotnull(anchored_radar))
		view_thing((viewed_thing in hivebot_hive.get_viewable_things()) ? viewed_thing : null)

// Our view is reset when our player comes back.
/mob/living/silicon/hivebot_mainframe/Logout()
	. = ..()
	viewed_thing = null
	clear_radar_blips()
	order_menu = null
	clear_pick_images()