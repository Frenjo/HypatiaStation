/*
 * R&D Console Window
 *
 * Everything for the NanoUI window, which uses nano/templates/rdconsole.tmpl, nano/css/fabrication.css and nano/css/research.css.
 * Everyone using the same console shares the same screen, and only the data for that screen is sent.
 * The research screen is in rdconsole_nodes.dm.
 */
// These are also used by the template.
#define SCREEN_MAIN "main"
#define SCREEN_LOCKED "locked"
#define SCREEN_RESEARCH "research"
#define SCREEN_DISK "disk"
#define SCREEN_PROTOLATHE "protolathe"
#define SCREEN_IMPRINTER "imprinter"

#define MAX_BAR_LEVEL 10 // The level at which the bars are full.
#define MAX_BUILD_AMOUNT 5 // The most copies of a design that can be ordered at once.

/obj/machinery/computer/rdconsole
	var/screen = SCREEN_MAIN		// Which screen is currently showing.
	var/notice = null				// The result of the last action, shown at the top of the window.
	var/decl/hierarchy/tech_category/selected_category = /decl/hierarchy/tech_category/science // The typepath of the category of designs that's currently showing.
	var/alist/last_categories = alist() // The typepath of each department = that of the category which was last open in it.
	var/alist/open_sections = alist("analyser" = TRUE, "disk" = TRUE, "settings" = FALSE, "links" = FALSE) // Which parts of the main menu are unfolded.

/obj/machinery/computer/rdconsole/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(stat & (BROKEN | NOPOWER))
		return

	// Someone might have ejected or unlinked whatever this screen was for.
	switch(screen)
		if(SCREEN_DISK)
			if(isnull(loaded_disk))
				screen = SCREEN_MAIN
		if(SCREEN_PROTOLATHE)
			if(isnull(linked_lathe))
				screen = SCREEN_MAIN
		if(SCREEN_IMPRINTER)
			if(isnull(linked_imprinter))
				screen = SCREEN_MAIN

	var/shown_screen = locked ? SCREEN_LOCKED : screen
	var/alist/data = alist(
		"screen" = shown_screen,
		"notice" = notice,
		"linked" = alist(
			"analyser" = isnotnull(linked_destroy),
			"lathe" = isnotnull(linked_lathe),
			"imprinter" = isnotnull(linked_imprinter)
		)
	)
	switch(shown_screen)
		if(SCREEN_MAIN)
			add_main_data(data)
		if(SCREEN_RESEARCH)
			add_research_data(data)
		if(SCREEN_DISK)
			add_disk_screen_data(data)
		if(SCREEN_PROTOLATHE)
			add_build_data(data, linked_lathe)
		if(SCREEN_IMPRINTER)
			add_build_data(data, linked_imprinter)

	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "rdconsole.tmpl", "R&D Console", 1120, 845)
		ui.add_stylesheet("fabrication.css")
		ui.add_stylesheet("research.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// Adds the data for the main menu.
/obj/machinery/computer/rdconsole/proc/add_main_data(alist/data)
	data["levels"] = get_level_data()
	data["ready_count"] = files.count_ready_nodes()
	data["networked"] = sync
	data["syncing"] = syncing
	data["open"] = open_sections
	data["devices"] = list(
		alist("id" = "analyser", "name" = "Destructive Analyser", "linked" = isnotnull(linked_destroy)),
		alist("id" = "lathe", "name" = "Protolathe", "linked" = isnotnull(linked_lathe)),
		alist("id" = "imprinter", "name" = "Circuit Imprinter", "linked" = isnotnull(linked_imprinter))
	)
	data["analyser"] = get_analyser_data()
	data["disk"] = get_disk_data()

// Returns the level of every tech. Secret techs are left out until they've been researched.
/obj/machinery/computer/rdconsole/proc/get_level_data()
	var/list/levels = list()
	for_no_type_check(var/decl/tech/tech, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
		var/level = files.tech_levels[tech.type]
		if(!level)
			continue
		levels += list(alist(
			"id" = "[tech.type]",
			"name" = tech.short_name,
			"level" = level,
			"max" = max(level, MAX_BAR_LEVEL)
		))
	return levels

// Returns what's in the destructive analyser and what would be learned from it, or null if it's empty.
/obj/machinery/computer/rdconsole/proc/get_analyser_data()
	var/obj/item/item = linked_destroy?.loaded_item
	if(isnull(item))
		return null

	var/list/techs = list()
	for_no_type_check(var/decl/tech/tech, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
		var/item_level = item.origin_tech[tech.type]
		if(!item_level)
			continue
		var/current_level = files.tech_levels[tech.type]
		techs += list(alist(
			"name" = tech.short_name,
			"level" = item_level,
			"max" = max(item_level, MAX_BAR_LEVEL),
			"current" = current_level,
			"new" = can_learn_techs_from(item) ? files.get_improved_level(tech.type, item_level) : current_level
		))
	return alist(
		"name" = item.name,
		"icon" = get_icon_css(item.icon, item.icon_state),
		"busy" = linked_destroy.busy,
		"techs" = techs
	)

// Returns the contents of the loaded disk, or null if there isn't one.
/obj/machinery/computer/rdconsole/proc/get_disk_data()
	if(istype(loaded_disk, /obj/item/disk/tech))
		var/obj/item/disk/tech/tech_disk = loaded_disk
		var/decl/tech/stored_tech = tech_disk.stored
		return alist(
			"type" = "tech",
			"label" = "Technology Disk",
			"name" = isnull(stored_tech) ? null : stored_tech::short_name,
			"detail" = "Level [tech_disk.stored_level]"
		)

	if(istype(loaded_disk, /obj/item/disk/design))
		var/obj/item/disk/design/design_disk = loaded_disk
		var/datum/design/blueprint = design_disk.blueprint
		return alist(
			"type" = "design",
			"label" = "Design Disk",
			"name" = blueprint?.short_name,
			"detail" = isnull(blueprint) ? null : get_machine_names(blueprint)
		)

	return null

// Adds the data for choosing what to copy to a disk.
/obj/machinery/computer/rdconsole/proc/add_disk_screen_data(alist/data)
	data["disk"] = get_disk_data()
	if(istype(loaded_disk, /obj/item/disk/tech))
		data["levels"] = get_level_data()
		return

	var/list/groups = list()
	for(var/group_name, group_designs in select_design_groups(data))
		var/list/design_data = list()
		for_no_type_check(var/datum/design/design, group_designs)
			design_data += list(get_design_data(design))
		groups += list(alist("name" = group_name, "designs" = design_data))
	data["groups"] = groups

// Returns the data for a single design, for screens which can't build it.
/obj/machinery/computer/rdconsole/proc/get_design_data(datum/design/design)
	return alist(
		"id" = "[design.type]",
		"name" = design.short_name,
		"icon" = get_type_icon_css(design.build_path),
		"machine" = get_machine_names(design)
	)

// Adds the data for building things with the provided machine.
/obj/machinery/computer/rdconsole/proc/add_build_data(alist/data, obj/machinery/r_n_d/machine)
	GET_COMPONENT_FROM(container, /datum/component/material_container, machine)

	var/list/groups = list()
	for(var/group_name, group_designs in select_design_groups(data, machine.build_type))
		var/list/design_data = list()
		for_no_type_check(var/datum/design/design, group_designs)
			design_data += list(get_build_design_data(design, machine, container))
		groups += list(alist("name" = group_name, "designs" = design_data))
	data["groups"] = groups

	data["materials"] = container.get_ui_data()
	data["material_total"] = round(container.get_total_amount() / SHEET_MATERIAL_AMOUNT, 0.1)
	data["material_max"] = round(container.get_total_capacity() / SHEET_MATERIAL_AMOUNT, 0.1)

	var/list/reagents = list()
	for_no_type_check(var/datum/reagent/reagent, machine.reagents.reagent_list)
		reagents += list(alist(
			"id" = "[reagent.type]",
			"name" = reagent.name,
			"amount" = round(reagent.volume, 0.1)
		))
	data["reagents"] = reagents
	data["reagent_total"] = round(machine.reagents.total_volume, 0.1)
	data["reagent_max"] = machine.reagents.maximum_volume

	var/list/queue = list()
	for_no_type_check(var/datum/build_order/order, machine.build_queue)
		queue += list(alist("id" = "\ref[order]", "name" = order.design.short_name))
	data["queue"] = queue
	data["building"] = machine.currently_building?.design.short_name
	data["problem"] = (length(queue) && isnull(machine.currently_building)) ? machine.get_queue_problem() : null

// Returns the data for a single design that the provided machine can build.
/obj/machinery/computer/rdconsole/proc/get_build_design_data(datum/design/design, obj/machinery/r_n_d/machine, datum/component/material_container/container)
	var/list/costs = list()
	var/buildable_amount = MAX_BUILD_AMOUNT
	for(var/material_type, material_amount in design.materials)
		var/stored_amount
		var/cost_text
		if(ispath(material_type, /decl/material))
			var/decl/material/material = material_type
			stored_amount = container.get_type_amount(material_type)
			cost_text = "[material::name] [round(material_amount / material::per_unit, 0.01)]"
		else
			var/datum/reagent/reagent = material_type
			stored_amount = machine.reagents.get_reagent_amount(material_type)
			cost_text = "[reagent::name] [material_amount]u"
		costs += list(alist("text" = cost_text, "enough" = stored_amount >= material_amount))
		buildable_amount = min(buildable_amount, floor(stored_amount / material_amount))
	return alist(
		"id" = "[design.type]",
		"name" = design.short_name,
		"icon" = get_type_icon_css(design.build_path),
		"costs" = costs,
		"can_build" = buildable_amount >= 1,
		"can_build_max" = buildable_amount >= MAX_BUILD_AMOUNT
	)

/*
 * select_design_groups()
 *
 * Adds a tab to the data for every category with known designs in it, and makes sure that one of them is selected.
 * If a DESIGN_TYPE_* flag is provided, then only designs which can be built that way are included.
 * Returns the designs in the selected category, as an associative list of group names to lists of designs.
 */
/obj/machinery/computer/rdconsole/proc/select_design_groups(alist/data, build_type = null)
	RETURN_TYPE(/list)

	var/alist/used_categories = alist() // /decl/hierarchy/tech_category/* = TRUE
	var/list/datum/design/other_designs = list()
	for(var/design_type in files.known_designs)
		var/datum/design/design = files.get_design(design_type, build_type)
		if(isnull(design))
			continue
		if(isnull(design.tech_node))
			other_designs.Add(design)
			used_categories[/decl/hierarchy/tech_category/other] = TRUE
		else
			used_categories[design.tech_node.category] = TRUE

	var/list/categories = list()
	for_no_type_check(var/decl/hierarchy/tech_category/category, GET_DECL_SUBTYPE_INSTANCES(/decl/hierarchy/tech_category))
		if(used_categories[category.type])
			categories[category] = 0

	var/decl/hierarchy/tech_category/selected = add_category_tabs(data, categories, selected_category)
	if(isnull(selected))
		return list()
	selected_category = selected.type
	if(selected.type == /decl/hierarchy/tech_category/other)
		return list("[selected.name]" = other_designs)
	return get_category_groups(selected, build_type)

/*
 * add_category_tabs()
 *
 * Adds a tab to the data for every department with any of the provided categories in it, and for each one in the selected department.
 * The categories are an associative list, with the number to show on each one's tab. Departments show the total of theirs.
 * Returns the category with the wanted typepath, or if that isn't one of them then the first from the same department.
 */
/obj/machinery/computer/rdconsole/proc/add_category_tabs(alist/data, list/categories, decl/hierarchy/tech_category/wanted_type)
	RETURN_TYPE(/decl/hierarchy/tech_category)

	if(!length(categories))
		return null

	var/decl/hierarchy/tech_category/wanted = GET_DECL_INSTANCE(wanted_type)
	var/decl/hierarchy/tech_category/selected = null
	var/list/department_counts = list()
	for(var/decl/hierarchy/tech_category/category in categories)
		var/decl/hierarchy/tech_category/department = category.get_department()
		department_counts[department] += categories[category]
		if(category == wanted || (isnull(selected) && department == wanted.get_department()))
			selected = category
	selected ||= categories[1]

	var/decl/hierarchy/tech_category/selected_department = selected.get_department()
	last_categories[selected_department.type] = selected.type

	var/list/department_tabs = list()
	for(var/decl/hierarchy/tech_category/department in department_counts)
		department_tabs += list(alist(
			"id" = "[department.type]",
			"name" = department.name,
			"count" = department_counts[department],
			"selected" = (department == selected_department)
		))
	data["departments"] = department_tabs

	var/list/category_tabs = list()
	for(var/decl/hierarchy/tech_category/category in categories)
		if(category.get_department() != selected_department)
			continue
		category_tabs += list(alist(
			"id" = "[category.type]",
			"name" = category.name,
			"count" = categories[category],
			"selected" = (category == selected)
		))
	data["categories"] = category_tabs
	data["selected_category"] = "[selected.type]"
	return selected

// Returns the typepath of the category that an action is trying to open, or null if it isn't for opening one.
// Opening a department goes back to whichever of its categories was last open. This might not be visible, which is checked by add_category_tabs().
/obj/machinery/computer/rdconsole/proc/get_topic_category(datum/topic_input/topic)
	var/category_type = null
	if(topic.has("category"))
		category_type = topic.get_path("category")
	else if(topic.has("department"))
		var/department_type = topic.get_path("department")
		category_type = last_categories[department_type] || department_type
	return ispath(category_type, /decl/hierarchy/tech_category) ? category_type : null

// Returns the known designs from each node in a category, as an associative list of node names to lists of designs.
/obj/machinery/computer/rdconsole/proc/get_category_groups(decl/hierarchy/tech_category/category, build_type = null)
	RETURN_TYPE(/list)

	. = list()
	for_no_type_check(var/decl/tech_node/node, category.nodes)
		var/list/datum/design/node_designs = list()
		for(var/design_type in node.designs)
			var/datum/design/design = files.get_design(design_type, build_type)
			if(isnotnull(design))
				node_designs.Add(design)
		if(length(node_designs))
			.[node.name] = node_designs

// Returns the names of every machine which can build the provided design.
/obj/machinery/computer/rdconsole/proc/get_machine_names(datum/design/design)
	var/static/list/machine_names = list(
		"Protolathe" = DESIGN_TYPE_PROTOLATHE,
		"Circuit Imprinter" = DESIGN_TYPE_IMPRINTER,
		"Exosuit Fabricator" = DESIGN_TYPE_MECHFAB,
		"Robotic Fabricator" = DESIGN_TYPE_ROBOFAB,
		"Autolathe" = DESIGN_TYPE_AUTOLATHE
	)
	var/list/names = list()
	for(var/machine_name in machine_names)
		if(design.build_type & machine_names[machine_name])
			names.Add(machine_name)
	return jointext(names, ", ")

// Building things doesn't need access, so it's only checked for the actions which do.
/obj/machinery/computer/rdconsole/can_access_topic(mob/user)
	return TRUE

// Returns TRUE if the user can use everything on the console, otherwise tells them that they can't and returns FALSE.
/obj/machinery/computer/rdconsole/proc/check_user_access(mob/user)
	if(emagged || allowed(user))
		return TRUE
	FEEDBACK_ACCESS_DENIED(user)
	return FALSE

/obj/machinery/computer/rdconsole/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(locked)
		if(topic.has("unlock") && check_user_access(user))
			locked = FALSE
	else
		if(!topic.has("toggle"))
			notice = null
		if(!handle_public_topic(user, topic) && check_user_access(user))
			handle_restricted_topic(user, topic)

// Handles the actions which anyone can use.
// Returns TRUE if the action was one of them, even if it couldn't be done.
/obj/machinery/computer/rdconsole/proc/handle_public_topic(mob/user, datum/topic_input/topic)
	if(topic.has("screen"))
		var/new_screen = topic.get_str("screen")
		if(!(new_screen in list(SCREEN_MAIN, SCREEN_RESEARCH, SCREEN_PROTOLATHE, SCREEN_IMPRINTER)))
			return FALSE
		screen = new_screen
		return TRUE

	if(topic.has("toggle"))
		var/section = topic.get_str("toggle")
		if(isnotnull(open_sections[section]))
			open_sections[section] = !open_sections[section]
		return TRUE

	if(screen == SCREEN_RESEARCH)
		return handle_research_topic(topic)

	var/new_category = get_topic_category(topic)
	if(isnotnull(new_category))
		selected_category = new_category
		return TRUE

	switch(screen)
		if(SCREEN_PROTOLATHE)
			return handle_machine_topic(user, topic, linked_lathe)
		if(SCREEN_IMPRINTER)
			return handle_machine_topic(user, topic, linked_imprinter)
	return FALSE

// Handles the actions on a machine's own screen.
// Returns TRUE if the action was one of them, even if it couldn't be done.
/obj/machinery/computer/rdconsole/proc/handle_machine_topic(mob/user, datum/topic_input/topic, obj/machinery/r_n_d/machine)
	if(isnull(machine))
		return FALSE

	if(topic.has("build"))
		var/datum/design/design = files.get_design(topic.get_path("build"))
		if(isnotnull(design))
			machine.queue_design(design, clamp(round(topic.get_num("amount") || 1), 1, MAX_BUILD_AMOUNT), user)
		return TRUE

	if(topic.has("cancel"))
		var/datum/build_order/order = topic.get_type("cancel", /datum/build_order)
		if(order in machine.build_queue)
			LAZYREMOVE(machine.build_queue, order)
		return TRUE

	if(topic.has("eject_sheets"))
		GET_COMPONENT_FROM(container, /datum/component/material_container, machine)
		notice = container.eject_from_topic(topic)
		return TRUE

	if(topic.has("purge"))
		var/datum/reagent/reagent_type = topic.get_path("purge")
		if(machine.reagents.has_reagent(reagent_type))
			machine.reagents.del_reagent(reagent_type)
			notice = "Purged all [lowertext(reagent_type::name)]."
		return TRUE

	if(topic.has("purge_all"))
		machine.reagents.clear_reagents()
		notice = "Purged all reagents."
		return TRUE

	return FALSE

// Handles the actions which need access, this must already have been checked.
/obj/machinery/computer/rdconsole/proc/handle_restricted_topic(mob/user, datum/topic_input/topic)
	if(topic.has("screen"))
		if(topic.get_str("screen") == SCREEN_DISK && isnotnull(loaded_disk))
			screen = SCREEN_DISK

	else if(topic.has("research"))
		research_node(get_topic_node(topic, "research"))

	else if(topic.has("analyse"))
		try_analyse(user)

	else if(topic.has("eject_item"))
		if(isnotnull(linked_destroy?.loaded_item) && !linked_destroy.busy)
			linked_destroy.unload_item().forceMove(linked_destroy.loc)

	else if(topic.has("disk_upload"))
		upload_disk()

	else if(topic.has("disk_copy"))
		copy_to_disk(topic.get_path("disk_copy"))

	else if(topic.has("disk_clear"))
		clear_disk()

	else if(topic.has("disk_eject"))
		if(isnotnull(loaded_disk))
			loaded_disk.forceMove(loc)
			loaded_disk = null

	else if(topic.has("sync"))
		if(sync && !syncing)
			sync_with_network()

	else if(topic.has("toggle_sync")) // Prevents the console from being synced by other consoles. Can still send data.
		sync = !sync
		notice = sync ? "Connected to the research network." : "Disconnected from the research network."

	else if(topic.has("lock"))
		locked = TRUE
		screen = SCREEN_MAIN

	else if(topic.has("reset"))
		try_reset(user)

	else if(topic.has("find_devices"))
		sync_devices()
		notice = "Linked to any free devices nearby."

	else if(topic.has("disconnect"))
		switch(topic.get_str("disconnect"))
			if("analyser")
				unlink_device(linked_destroy)
			if("lathe")
				unlink_device(linked_lathe)
			if("imprinter")
				unlink_device(linked_imprinter)

// Asks for confirmation before analysing the loaded item.
/obj/machinery/computer/rdconsole/proc/try_analyse(mob/user)
	var/obj/item/item = linked_destroy?.loaded_item
	if(isnull(item) || linked_destroy.busy)
		return
	if(alert(user, "Proceeding will destroy \the [item].", "Destructive Analyser", "Proceed", "Cancel") != "Proceed")
		return
	// Anything could have happened while they were deciding.
	if(!can_still_use(user) || isnull(linked_destroy) || linked_destroy.busy || linked_destroy.loaded_item != item)
		return
	analyse_item()

// Asks for confirmation before resetting the database.
/obj/machinery/computer/rdconsole/proc/try_reset(mob/user)
	if(alert(user, "Are you sure you want to reset the R&D console's database? Data lost cannot be recovered.", "R&D Console Database Reset", "Continue", "Cancel") != "Continue")
		return
	if(can_still_use(user))
		reset_database()

// Returns TRUE if the user can still use the console after having been asked something.
/obj/machinery/computer/rdconsole/proc/can_still_use(mob/user)
	if(GC_DESTROYED(src) || GC_DESTROYED(user) || locked)
		return FALSE
	return can_handle_topic(user) && check_user_access(user)

// Adds the data from the loaded disk to the database.
/obj/machinery/computer/rdconsole/proc/upload_disk()
	if(istype(loaded_disk, /obj/item/disk/tech))
		var/obj/item/disk/tech/tech_disk = loaded_disk
		if(isnull(tech_disk.stored))
			return
		files.add_tech(tech_disk.stored, tech_disk.stored_level)
	else if(istype(loaded_disk, /obj/item/disk/design))
		var/obj/item/disk/design/design_disk = loaded_disk
		if(isnull(design_disk.blueprint))
			return
		files.add_design(design_disk.blueprint, design_disk.reliability_mod)
	else
		return
	files.add_hidden_designs()
	grief_protection() // Update centcom too.
	notice = "Uploaded from the disk."

// Copies a tech or design from the database to the loaded disk.
/obj/machinery/computer/rdconsole/proc/copy_to_disk(copied_type)
	if(istype(loaded_disk, /obj/item/disk/tech))
		if(!files.tech_levels[copied_type])
			return
		var/obj/item/disk/tech/tech_disk = loaded_disk
		tech_disk.stored = copied_type
		tech_disk.stored_level = files.tech_levels[copied_type]
	else if(istype(loaded_disk, /obj/item/disk/design))
		var/datum/design/design = files.get_design(copied_type)
		if(isnull(design))
			return
		var/obj/item/disk/design/design_disk = loaded_disk
		design_disk.blueprint = design
		design_disk.reliability_mod = files.reliability_mods[copied_type] || 0
	else
		return
	screen = SCREEN_MAIN
	notice = "Copied to the disk."

// Erases everything on the loaded disk.
/obj/machinery/computer/rdconsole/proc/clear_disk()
	if(istype(loaded_disk, /obj/item/disk/tech))
		var/obj/item/disk/tech/tech_disk = loaded_disk
		tech_disk.stored = null
		tech_disk.stored_level = 0
	else if(istype(loaded_disk, /obj/item/disk/design))
		var/obj/item/disk/design/design_disk = loaded_disk
		design_disk.blueprint = null
		design_disk.reliability_mod = 0

#undef SCREEN_MAIN
#undef SCREEN_LOCKED
#undef SCREEN_RESEARCH
#undef SCREEN_DISK
#undef SCREEN_PROTOLATHE
#undef SCREEN_IMPRINTER

#undef MAX_BAR_LEVEL
#undef MAX_BUILD_AMOUNT