/*
 * Autolathe Window
 *
 * Everything for the NanoUI window, which uses nano/templates/autolathe.tmpl and nano/css/fabrication.css.
 * Everyone using the same autolathe shares the same selected category.
 */
/obj/machinery/autolathe
	var/selected_category = null	// The name of the category that's currently showing.
	var/notice = null				// The result of the last action, shown at the top of the window.

	// The categories of designs, in the order that they're shown.
	var/static/list/design_categories = list(
		"Tools", "Construction", "Components", "Equipment",
		"Containers", "Medical Tools", "Materials", "Weaponry"
	)
	var/static/list/build_amounts = list(1, 10, 25, 50) // How many copies of a design can be built at once.

/obj/machinery/autolathe/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(stat & (BROKEN | NOPOWER))
		return

	var/list/designs_by_category = files.get_designs_by_category()
	var/list/categories = list()
	for(var/category in design_categories)
		var/design_count = length(designs_by_category[category])
		if(design_count)
			categories += list(alist("name" = category, "count" = design_count))
	if(!(selected_category in design_categories))
		selected_category = design_categories[1]

	GET_COMPONENT(container, /datum/component/material_container)
	var/alist/data = alist(
		"notice" = notice,
		"categories" = categories,
		"selected_category" = selected_category,
		"designs" = get_design_data(designs_by_category[selected_category], container),
		"build_amounts" = build_amounts,
		"materials" = container.get_ui_data(),
		"material_max" = round(container.get_total_type_capacity(/decl/material/steel) / SHEET_MATERIAL_AMOUNT, 0.1),
		"building" = get_building_data()
	)

	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "autolathe.tmpl", "Autolathe", 1120, 845)
		ui.add_stylesheet("fabrication.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// Returns the data for each of the provided designs.
/obj/machinery/autolathe/proc/get_design_data(list/datum/design/designs, datum/component/material_container/container)
	RETURN_TYPE(/list)

	. = list()
	for_no_type_check(var/datum/design/D, designs)
		var/obj/product = D.build_path
		// The most that can be built right now, up to the largest amount that there's a button for.
		var/buildable_amount = isnull(being_built) ? build_amounts[length(build_amounts)] : 0
		for(var/material_type, material_amount in D.materials)
			buildable_amount = min(buildable_amount, floor(container.get_type_amount(material_type) / material_amount))
		. += list(alist(
			"id" = "[D.type]",
			"name" = D.short_name,
			"desc" = product::desc,
			"icon" = get_type_icon_css(D.build_path),
			"hidden" = D.hidden,
			"costs" = container.get_cost_ui_data(D.materials),
			"buildable" = buildable_amount
		))

// Returns the data for whatever is being built, or null if nothing is.
/obj/machinery/autolathe/proc/get_building_data()
	if(isnull(being_built))
		return null
	var/elapsed_time = min(world.time - build_start_time, being_built.build_time)
	return alist(
		"name" = build_amount > 1 ? "[being_built.short_name] x[build_amount]" : being_built.short_name,
		"progress" = round(100 * elapsed_time / being_built.build_time),
		"left" = get_duration_text(being_built.build_time - elapsed_time)
	)

/obj/machinery/autolathe/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(shocked && shock(user, 50))
		return
	if(disabled || panel_open)
		notice = "Not responding."
		return

	if(topic.has("category"))
		selected_category = topic.get_str("category") // This is checked by ui_interact().
		return

	notice = null
	if(topic.has("make"))
		var/datum/design/D = files.get_design(topic.get_path("make"))
		var/amount = topic.get_num("amount")
		if(isnotnull(D) && (amount in build_amounts) && !build_design(D, amount)) // The window could be out of date.
			notice = "That can't be made right now."

	else if(topic.has("eject_sheets"))
		GET_COMPONENT(container, /datum/component/material_container)
		notice = container.eject_from_topic(topic)