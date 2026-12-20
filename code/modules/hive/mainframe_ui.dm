/*
 * Hive Mainframe Window
 *
 * Everything for the mainframe's NanoUI window, which uses nano/templates/hive_mainframe.tmpl and nano/css/hive_mainframe.css.
 * Each structure provides its own page for the Base tab, see structures/_structure.dm.
 */
/mob/living/silicon/hive_mainframe
	var/ui_tab = "hivebots"
	var/mob/living/silicon/robot/hivebot/picked_hivebot = null
	var/obj/machinery/hive/picked_structure_type = /obj/machinery/hive/generator

	var/atom/movable/viewed_thing = null // The hivebot or structure that we're looking through, if there is one.

/mob/living/silicon/hive_mainframe/verb/open_window()
	set category = PANEL_SILICON_COMMANDS
	set name = "Open Window"
	set desc = "Manage your hivebots and base."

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
		"tab" = ui_tab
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
	if(ui_tab == "hivebots")
		add_hivebot_ui_data(.)
	else
		add_base_ui_data(.)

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
		data["assembling"] = "[max(0, round((replacement_finish_time - world.time) / (1 SECOND)))] seconds left"

/mob/living/silicon/hive_mainframe/proc/add_base_ui_data(alist/data)
	data["base_power"] = hive.get_power_status()
	data["structures"] = list()
	for(var/obj/machinery/hive/structure_type as anything in subtypesof(/obj/machinery/hive))
		var/obj/machinery/hive/structure = hive.get_structure(structure_type)
		data["structures"] += list(alist(
			"id" = "[structure_type]",
			"name" = structure_type::name,
			"icon" = isnull(structure) ? get_type_icon_css(structure_type) : get_icon_css(structure.icon, structure.icon_state),
			"status" = isnull(structure) ? "Not Built" : structure.get_ui_status(),
			"built" = isnotnull(structure),
			"picked" = structure_type == picked_structure_type
		))

	var/obj/machinery/hive/picked_structure = hive.get_structure(picked_structure_type)
	data["structure"] = isnull(picked_structure) ? get_unbuilt_ui_data(picked_structure_type) : picked_structure.get_ui_data(src)

// Returns the page for a structure that we haven't built yet.
/mob/living/silicon/hive_mainframe/proc/get_unbuilt_ui_data(obj/machinery/hive/structure_type)
	RETURN_TYPE(/alist)

	var/alist/cost = hive.get_kit_cost(structure_type)
	var/list/datum/component/material_container/containers = hive.get_material_containers()
	. = alist(
		"type" = "[structure_type]",
		"name" = structure_type::name,
		"desc" = structure_type::ui_desc,
		"icon" = get_type_icon_css(structure_type),
		"status" = "Not Built",
		"built" = FALSE,
		"cost" = list(),
		"affordable" = hive.has_materials(cost, containers)
	)
	for_no_type_check(var/decl/material/material_type, hive.accepted_materials) // Alists aren't in order.
		var/amount = cost[material_type]
		if(isnull(amount))
			continue
		.["cost"] += list(alist(
			"text" = get_material_text(material_type, amount),
			"icon" = get_type_icon_css(material_type::sheet_path),
			"enough" = hive.get_material_amount(material_type, containers) >= amount
		))

/mob/living/silicon/hive_mainframe/proc/get_power_ui_bar()
	RETURN_TYPE(/alist)

	GET_COMPONENT(node, /datum/component/hive_node)
	var/obj/machinery/hive/generator/generator = hive.get_structure(/obj/machinery/hive/generator)
	if(isnull(generator))
		return get_hive_bar("Power", 0, "Emergency")
	if(generator.is_working() && !node.has_power)
		return generator.get_fuel_bar("Power", "Disconnected")
	return generator.get_fuel_bar("Power", node.has_power ? null : "Emergency")

// Returns a warning about our power to show above everything else, or null if it's fine.
/mob/living/silicon/hive_mainframe/proc/get_ui_notice()
	var/obj/machinery/hive/generator/generator = hive.get_structure(/obj/machinery/hive/generator)
	if(isnull(generator))
		return null
	if(!generator.is_on)
		return "The generator is switched off!"
	if(!generator.is_working())
		return "The generator is out of fuel!"
	GET_COMPONENT(node, /datum/component/hive_node)
	return node.has_power ? null : "We aren't connected to the generator!"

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

// Returns the data for one of the window's bars, which show a percentage unless they're given some text.
/proc/get_hive_bar(label, percent, text = null, amount = null, bar_class = null)
	RETURN_TYPE(/alist)

	percent = clamp(round(percent), 0, 100)
	if(isnull(bar_class))
		bar_class = percent > 60 ? "good" : (percent > 25 ? "average" : "bad")
	return alist(
		"label" = label,
		"percent" = percent,
		"text" = text || "[percent]%",
		"amount" = amount,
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
		"viewed" = mainframe.viewed_thing == src
	)

/*
 * Buttons
 */
/mob/living/silicon/hive_mainframe/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(user != src || stat != CONSCIOUS)
		return

	if(topic.has("tab"))
		ui_tab = topic.get("tab") == "base" ? "base" : "hivebots"

	else if(topic.has("pick_hivebot"))
		picked_hivebot = locate(topic.get("pick_hivebot")) in hive.hivebots

	else if(topic.has("pick_structure"))
		var/structure_type = topic.get_path("pick_structure")
		if(structure_type in subtypesof(/obj/machinery/hive))
			picked_structure_type = structure_type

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

	else if(topic.has("make_kit"))
		var/structure_type = topic.get_path("make_kit")
		if(structure_type in subtypesof(/obj/machinery/hive))
			var/obj/item/hive_kit/kit = hive.make_kit(structure_type)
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