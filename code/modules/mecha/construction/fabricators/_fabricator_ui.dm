/*
 * Robotics Fabricator Window
 *
 * Everything for the NanoUI window, which uses nano/templates/fabricator.tmpl and nano/css/fabrication.css.
 * Everyone using the same fabricator shares the same selected part set.
 */
#define MAX_BUILD_AMOUNT 5 // The most copies of a part that can be queued at once.

/obj/machinery/robotics_fabricator/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(stat & (BROKEN | NOPOWER))
		return

	var/list/available_sets = get_available_part_sets()
	if(!(selected_set in available_sets))
		selected_set = length(available_sets) ? available_sets[1] : null

	GET_COMPONENT(container, /datum/component/material_container)
	var/alist/data = alist(
		"notice" = notice,
		"syncing" = syncing,
		"groups" = get_set_group_data(available_sets),
		"selected_set" = selected_set,
		"parts" = get_part_data(selected_set && available_sets[selected_set], container),
		"materials" = get_material_data(container),
		"material_max" = round(container.get_total_type_capacity(accepted_materials[1]) / SHEET_MATERIAL_AMOUNT, 0.1)
	)
	add_queue_data(data, container)

	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "fabricator.tmpl", ui_title, 1120, 845)
		ui.add_stylesheet("fabrication.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// Returns the data for the list of part sets, leaving out any groups which would be empty.
/obj/machinery/robotics_fabricator/proc/get_set_group_data(list/available_sets)
	RETURN_TYPE(/list)

	. = list()
	for(var/group_name in part_sets)
		var/list/set_names = part_sets[group_name]
		var/list/sets = list()
		for(var/set_name in set_names)
			if(isnull(available_sets[set_name]))
				continue
			sets += list(alist(
				"name" = set_name,
				"parts" = length(available_sets[set_name]),
				"emag_only" = isnotnull(set_names[set_name])
			))
		if(length(sets))
			. += list(alist("name" = group_name, "sets" = sets))

// Returns the data for each part in the selected set.
/obj/machinery/robotics_fabricator/proc/get_part_data(list/datum/design/designs, datum/component/material_container/container)
	RETURN_TYPE(/list)

	. = list()
	for_no_type_check(var/datum/design/D, designs)
		var/obj/part = D.build_path
		var/list/costs = list()
		var/has_enough = TRUE
		var/list/required_materials = calculate_materials_with_coeff(D)
		for_no_type_check_assoc(var/decl/material/material_type, material_amount, required_materials)
			var/enough = container.can_remove_amount(material_type, material_amount)
			if(!enough)
				has_enough = FALSE
			costs += list(alist("text" = get_material_text(material_type, material_amount), "enough" = enough))
		. += list(alist(
			"id" = "[D.type]",
			"name" = capitalize(part::name),
			"desc" = part::desc,
			"icon" = get_type_icon_css(part),
			"costs" = costs,
			"time" = get_duration_text(get_construction_time_w_coeff(D)),
			"can_build" = has_enough && isnull(being_built)
		))

// Returns the data for each stored material.
/obj/machinery/robotics_fabricator/proc/get_material_data(datum/component/material_container/container)
	RETURN_TYPE(/list)

	. = list()
	var/list/stored_materials = container.get_all_materials()
	for_no_type_check_assoc(var/decl/material/material_type, material_amount, stored_materials)
		var/sheet_count = material_amount / material_type::per_unit
		. += list(alist(
			"id" = "[material_type]",
			"name" = material_type::name,
			"colour" = material_type::colour_code,
			"amount" = round(sheet_count, 0.01),
			"one" = sheet_count >= 1,
			"ten" = sheet_count >= 10
		))

// Adds the data for the part being built, and for everything in the queue.
/obj/machinery/robotics_fabricator/proc/add_queue_data(alist/data, datum/component/material_container/container)
	if(isnotnull(being_built))
		var/obj/current_part = being_built.build_path
		var/elapsed_time = min(world.time - build_start_time, build_duration)
		data["building"] = alist(
			"name" = capitalize(current_part::name),
			"progress" = round(100 * elapsed_time / build_duration),
			"left" = get_duration_text(build_duration - elapsed_time)
		)
	else
		data["building"] = null

	var/list/queued_parts = list()
	var/list/needed_materials = list()
	var/queue_duration = 0
	for_no_type_check(var/datum/design/D, queue)
		var/obj/part = D.build_path
		var/list/required_materials = calculate_materials_with_coeff(D)
		for(var/material_type, material_amount in required_materials)
			needed_materials[material_type] += material_amount
		queue_duration += get_construction_time_w_coeff(D)
		queued_parts += list(alist(
			"name" = capitalize(part::name),
			"enough" = container.has_materials(required_materials)
		))

	var/list/missing_materials = list()
	for_no_type_check_assoc(var/decl/material/material_type, material_amount, needed_materials)
		var/missing_amount = material_amount - container.get_type_amount(material_type)
		if(missing_amount > 0)
			missing_materials += get_material_text(material_type, missing_amount)

	data["queue"] = queued_parts
	data["queue_full"] = length(queue) >= MAX_QUEUED_PARTS
	data["queue_time"] = get_duration_text(queue_duration)
	data["queue_missing"] = jointext(missing_materials, ", ")
	data["processing"] = processing_queue

// Returns an amount of a material as text, in sheets.
/obj/machinery/robotics_fabricator/proc/get_material_text(decl/material/material_type, amount)
	return "[round(amount / material_type::per_unit, 0.01)] [lowertext(material_type::name)]"

/obj/machinery/robotics_fabricator/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("part_set"))
		selected_set = topic.get_str("part_set") // This is checked by ui_interact().
		return

	notice = null
	if(topic.has("build"))
		var/datum/design/D = files.get_design(topic.get_path("build"), design_flag)
		if(isnotnull(D) && !build_part(D)) // The window could be out of date.
			notice = "That can't be built right now."

	else if(topic.has("add_to_queue"))
		var/datum/design/D = files.get_design(topic.get_path("add_to_queue"), design_flag)
		if(isnotnull(D))
			add_to_queue(D, clamp(round(topic.get_num("amount") || 1), 1, MAX_BUILD_AMOUNT))

	else if(topic.has("partset_to_queue"))
		var/list/available_sets = get_available_part_sets()
		for_no_type_check(var/datum/design/D, available_sets[topic.get_str("partset_to_queue")])
			add_to_queue(D)

	else if(topic.has("remove_from_queue"))
		var/index = topic.get_num("remove_from_queue")
		if(index in 1 to length(queue))
			queue.Cut(index, index + 1)

	else if(topic.has("queue_move"))
		var/index = topic.get_num("index")
		var/new_index = index + topic.get_num("queue_move")
		if((index in 1 to length(queue)) && (new_index in 1 to length(queue)))
			queue.Swap(index, new_index)

	else if(topic.has("clear_queue"))
		queue.Cut()

	else if(topic.has("process_queue"))
		if(length(queue))
			process_queue()

	else if(topic.has("sync"))
		if(!syncing)
			sync()

	else if(topic.has("eject_sheets"))
		var/decl/material/material_type = topic.get_path("eject_sheets")
		GET_COMPONENT(container, /datum/component/material_container)
		if(container.can_contain(material_type))
			var/ejected_amount = container.eject_sheets(material_type, clamp(round(topic.get_num("amount") || 1), 1, /obj/item/stack/sheet::max_amount))
			notice = "Ejected [ejected_amount] sheet\s of [lowertext(material_type::name)]."

#undef MAX_BUILD_AMOUNT
#undef MAX_QUEUED_PARTS