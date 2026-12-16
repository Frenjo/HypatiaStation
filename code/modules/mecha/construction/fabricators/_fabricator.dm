#define MAX_QUEUED_PARTS 50

////////////////////////////////////
///// Base Robotics Fabricator /////
////////////////////////////////////
/obj/machinery/robotics_fabricator
	icon_state = "fab-idle"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE

	power_usage = alist(
		USE_POWER_IDLE = 20,
		USE_POWER_ACTIVE = 5000
	)

	req_access = list(ACCESS_ROBOTICS)

	var/time_coeff = 1.5 //can be upgraded with research
	var/resource_coeff = 1.5 //can be upgraded with research
	var/list/accepted_materials = list() // A list of /decl/material typepaths of materials this machine can accept and store.

	var/ui_title = null

	var/datum/research/files
	var/design_flag = null

	var/id
	var/syncing = FALSE // Whether this is currently syncing with the R&D consoles in the same area.

	var/datum/design/being_built = null		// The design being built right now, this is no longer in the queue.
	var/build_start_time = 0				// The world.time at which the current part was started.
	var/build_duration = 0					// How long the current part takes to build, in deciseconds.
	var/list/datum/design/queue = list()
	var/processing_queue = FALSE // If TRUE, the next part in the queue is built whenever one finishes.

	// The sets of parts that this can build, as an associative list of group names to lists of set names.
	// Set names must be unique. Any which are associated with FALSE are hidden unless this is emagged.
	var/list/part_sets = list()
	var/exosuit_group = null	// The name of the group whose sets are hidden until their chassis is known, if any.
	var/selected_set = null	// The name of the part set that's currently showing.
	var/notice = null		// The result of the last action, shown at the top of the window.

/obj/machinery/robotics_fabricator/initialise()
	. = ..()
	add_component(/datum/component/material_container, accepted_materials)
	files = new /datum/research() // Sets up the research data holder.

/obj/machinery/robotics_fabricator/Destroy()
	QDEL_NULL(files)
	being_built = null // The designs are shared by every machine, so they can't be deleted here.
	queue.Cut()
	part_sets.Cut()
	return ..()

/obj/machinery/robotics_fabricator/add_parts()
	component_parts = list(
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/manipulator(src),
		new /obj/item/stock_part/micro_laser(src),
		new /obj/item/stock_part/console_screen(src)
	)
	return TRUE

/obj/machinery/robotics_fabricator/refresh_parts()
	var/total_rating = 0
	for(var/obj/item/stock_part/matter_bin/bin in component_parts)
		total_rating += bin.rating
	GET_COMPONENT(container, /datum/component/material_container)
	container.set_max_capacity((50 MATERIAL_SHEETS) + (total_rating * (100 MATERIAL_SHEETS)))

	total_rating = 0
	for(var/obj/item/stock_part/micro_laser/laser in component_parts)
		total_rating += laser.rating
	if(total_rating >= 1)
		total_rating -= 1
	var/coeff_diff = round(initial(resource_coeff) - (initial(resource_coeff) * total_rating) / 25, 0.01)
	if(resource_coeff != coeff_diff)
		resource_coeff = coeff_diff

	total_rating = 0
	for(var/obj/item/stock_part/manipulator/manipulator in component_parts)
		total_rating += manipulator.rating
	if(total_rating >= 1)
		total_rating -= 1
	coeff_diff = round(initial(time_coeff) - (initial(time_coeff) * total_rating) / 25, 0.01)
	if(time_coeff != coeff_diff)
		time_coeff = coeff_diff

/obj/machinery/robotics_fabricator/proc/operation_allowed(mob/M)
	if(isrobot(M) || isAI(M))
		return 1
	if(!length(req_access))
		return 1
	else if(ishuman(M))
		var/mob/living/carbon/human/H = M
		for(var/ID in list(H.get_active_hand(), H.id_store, H.belt))
			if(check_access(ID))
				return 1
	FEEDBACK_ACCESS_DENIED(M)
	return 0

/obj/machinery/robotics_fabricator/check_access(obj/item/card/id/I)
	if(istype(I, /obj/item/pda))
		var/obj/item/pda/pda = I
		I = pda.id
	if(!istype(I) || !I.access) //not ID or no access
		return 0
	for(var/req in req_access)
		if(!(req in I.access)) //doesn't have this access
			return 0
	return 1

/obj/machinery/robotics_fabricator/proc/emag()
	switch(emagged)
		if(0)
			emagged = 0.5
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"DB error \[Code 0x00F1\]...\"")
			sleep(1 SECOND)
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"Attempting auto-repair...\"")
			sleep(1.5 SECONDS)
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"User DB corrupted \[Code 0x00FA\]. Truncating data structure...\"")
			sleep(3 SECONDS)
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"User DB truncated. Please contact your NanoTrasen system operator for future assistance.\"")
			req_access = null
			emagged = 1
		if(0.5)
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"DB not responding \[Code 0x0003\]...\"")
		if(1)
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"No records in User DB.\"")

/*
 * get_available_part_sets()
 *
 * Returns every part set that can currently be shown, as an associative list of set names to lists of known designs.
 * Sets with nothing in them are left out, along with exosuits that don't have their chassis yet.
 */
/obj/machinery/robotics_fabricator/proc/get_available_part_sets()
	RETURN_TYPE(/list)

	var/list/designs_by_set = list()
	for(var/design_type in files.known_designs)
		var/datum/design/D = files.get_design(design_type, design_flag)
		for(var/set_name in D?.categories)
			if(isnull(designs_by_set[set_name]))
				designs_by_set[set_name] = list()
			designs_by_set[set_name] += D

	. = list()
	for(var/group_name in part_sets)
		var/list/set_names = part_sets[group_name]
		for(var/set_name in set_names)
			if(isnotnull(set_names[set_name]) && !files.show_hidden_designs)
				continue
			var/list/datum/design/designs = designs_by_set[set_name]
			if(!length(designs) || (group_name == exosuit_group && !has_chassis(designs)))
				continue
			.[set_name] = designs

// Returns TRUE if any of the provided designs are for an exosuit's chassis.
/obj/machinery/robotics_fabricator/proc/has_chassis(list/datum/design/designs)
	for_no_type_check(var/datum/design/D, designs)
		if(ispath(D.build_path, /obj/item/mecha_part/chassis))
			return TRUE
	return FALSE

/obj/machinery/robotics_fabricator/get_examine_text()
	. = ..()
	if(isnotnull(being_built))
		var/obj/part = being_built.build_path
		. += SPAN_INFO("It's building \a [initial(part.name)].")
	else
		. += SPAN_INFO("Nothing is being built.")

/*
 * build_part()
 *
 * Starts building the provided design, as long as nothing else is being built and there are enough materials.
 * Returns TRUE if it was started, otherwise returns FALSE.
 */
/obj/machinery/robotics_fabricator/proc/build_part(datum/design/D)
	if(isnotnull(being_built) || (stat & (NOPOWER | BROKEN)))
		return FALSE
	var/list/used_materials = calculate_materials_with_coeff(D) // Syncing can change the costs while building.
	GET_COMPONENT(container, /datum/component/material_container)
	if(!container.has_materials(used_materials))
		return FALSE

	being_built = D
	container.remove_materials(used_materials)
	build_start_time = world.time
	build_duration = get_construction_time_w_coeff(D)
	add_overlay("fab-active")
	update_power_state(USE_POWER_ACTIVE)
	spawn(build_duration)
		if(!GC_DESTROYED(src))
			finish_part(used_materials)
	return TRUE

// Creates whatever was being built, then moves on to the next part if the queue is being processed.
/obj/machinery/robotics_fabricator/proc/finish_part(list/used_materials)
	var/datum/design/D = being_built
	being_built = null
	update_power_state(USE_POWER_IDLE)
	remove_overlay("fab-active")

	var/obj/item/output = new D.build_path()
	output.forceMove(get_step(src, SOUTH))
	output.matter_amounts = used_materials
	visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"The following has been completed: [output.name] is built.\"")

	if(processing_queue)
		process_queue()
	global.PCnanoui.update_uis(src)

// Adds one or more copies of the provided design to the end of the queue, stopping if it fills up.
/obj/machinery/robotics_fabricator/proc/add_to_queue(datum/design/D, amount = 1)
	for(var/i in 1 to amount)
		if(length(queue) >= MAX_QUEUED_PARTS)
			notice = "The queue is full."
			return
		queue += D

/*
 * process_queue()
 *
 * Starts building the first part in the queue, or stops processing the queue if that isn't possible.
 * Does nothing if something is already being built.
 * finish_part() calls this again afterwards, so the queue carries on until it's empty or something stops it.
 */
/obj/machinery/robotics_fabricator/proc/process_queue()
	if(isnotnull(being_built))
		return

	processing_queue = FALSE
	if(!length(queue))
		visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"Queue processing finished successfully\".")
		notice = "Queue finished."
		return

	if(build_part(queue[1]))
		processing_queue = TRUE
		queue.Cut(1, 2)
	else if(!(stat & (NOPOWER | BROKEN)))
		visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"Not enough resources. Queue processing stopped\".")
		notice = "Not enough materials for the next part, so the queue has stopped."

// Updates the cost and time multipliers using the synced tech levels.
// Returns a description of anything that changed, or null if nothing did.
/obj/machinery/robotics_fabricator/proc/update_tech()
	if(isnull(files))
		return
	for(var/tech_type, tech_level in files.tech_levels)
		if(tech_level > 1)
			var/diff
			switch(tech_type) //bad, bad formulas
				if(/decl/tech/materials)
					var/pmat = 0//Calculations to make up for the fact that these parts and tech modify the same thing
					for(var/obj/item/stock_part/micro_laser/Ml in component_parts)
						pmat += Ml.rating
					if(pmat >= 1)
						pmat -= 1//So the equations don't have to be reworked, upgrading a single part from T1 to T2 is == to 1 tech level
					diff = round(initial(resource_coeff) - (initial(resource_coeff) * (tech_level + pmat)) / 25, 0.01)
					if(resource_coeff != diff)
						resource_coeff = diff
						. += " Production efficiency increased."
				if(/decl/tech/programming)
					var/ptime = 0
					for(var/obj/item/stock_part/manipulator/Ma in component_parts)
						ptime += Ma.rating
					if(ptime >= 2)
						ptime -= 2
					diff = round(initial(time_coeff) - (initial(time_coeff) * (tech_level + ptime)) / 25, 0.1)
					if(time_coeff != diff)
						time_coeff = diff
						. += " Production routines updated."

// Copies research from every networked R&D console in the same area. This doesn't use the R&D servers.
/obj/machinery/robotics_fabricator/proc/sync()
	syncing = TRUE
	spawn(3 SECONDS)
		if(!GC_DESTROYED(src))
			finish_sync()

/obj/machinery/robotics_fabricator/proc/finish_sync()
	syncing = FALSE
	var/found_console = FALSE
	var/existing_designs = count_known_designs()
	var/area/A = GET_AREA(src)
	for(var/obj/machinery/computer/rdconsole/RDC in A.machines_list)
		if(RDC.sync)
			found_console = TRUE
			files.copy_from(RDC.files)

	if(found_console)
		var/new_designs = count_known_designs() - existing_designs
		var/tech_changes = update_tech()
		notice = "Synced with the R&D consoles in this area. [new_designs || "No"] new design\s.[tech_changes]"
		if(new_designs || tech_changes)
			visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"Successfully synchronised with an R&D console. New data processed.\"")
	else
		notice = "Couldn't find a networked R&D console in this area."
		visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"Error! Couldn't find a networked R&D console in this area.\"")
	global.PCnanoui.update_uis(src)

// Returns the number of known designs that this can build.
/obj/machinery/robotics_fabricator/proc/count_known_designs()
	. = 0
	for(var/design_type in files.known_designs)
		if(isnotnull(files.get_design(design_type, design_flag)))
			.++

/obj/machinery/robotics_fabricator/attack_hand(mob/user)
	if(..())
		return
	if(!operation_allowed(user))
		return
	var/turf/exit = get_step(src, SOUTH)
	if(exit.density)
		visible_message("[icon2html(src, viewers(src))] <b>[src]</b> beeps, \"Error! Part outlet is obstructed\".")
		return
	user.set_machine(src)
	ui_interact(user)

/obj/machinery/robotics_fabricator/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged > 0)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE

	emag()
	files.show_hidden_designs = TRUE
	files.refresh_research()
	global.PCnanoui.update_uis(src)
	return TRUE

/obj/machinery/robotics_fabricator/on_panel_toggled(mob/user)
	icon_state = panel_open ? "fab-o" : "fab-idle"

/obj/machinery/robotics_fabricator/attack_by(obj/item/I, mob/user)
	if(!istype(I, /obj/item/stack/sheet))
		return ..()
	var/obj/item/stack/sheet/stack = I
	if(isnull(stack.material))
		return ..()

	if(panel_open)
		to_chat(user, SPAN_WARNING("You can't load \the [src] while it's opened."))
		return TRUE
	GET_COMPONENT(container, /datum/component/material_container)
	if(!container.can_contain(stack.material.type))
		to_chat(user, SPAN_WARNING("\The [src] cannot accept [stack.name]!"))
		return TRUE
	if(!container.can_add_amount(stack.material.type, stack.material.per_unit))
		to_chat(user, SPAN_WARNING("\The [src] cannot hold more [stack.name]."))
		return TRUE

	add_overlay("fab-load-[stack.material.icon_prefix]")
	if(do_after(user, 1 SECOND))
		to_chat(user, SPAN_INFO("You insert [container.add_sheets(stack)] [stack.name] into \the [src]."))
	else
		to_chat(user, SPAN_WARNING("You fail to insert the [stack.name] into \the [src]."))
	remove_overlay("fab-load-[stack.material.icon_prefix]")
	global.PCnanoui.update_uis(src)
	return TRUE

// Returns TRUE if the internal container has all of the required material amounts.
/obj/machinery/robotics_fabricator/proc/has_materials(datum/design/D)
	GET_COMPONENT(container, /datum/component/material_container)
	return container.has_materials(calculate_materials_with_coeff(D))

// Helper procs related to calculating material and time coefficients.
/obj/machinery/robotics_fabricator/proc/calculate_materials_with_coeff(datum/design/D)
	. = list()
	for(var/material_type in D.materials)
		.[material_type] = get_resource_cost_w_coeff(D, material_type)

/obj/machinery/robotics_fabricator/proc/get_resource_cost_w_coeff(datum/design/D, material_type, roundto = 1)
	return round(D.materials[material_type] * resource_coeff, roundto)

/obj/machinery/robotics_fabricator/proc/get_construction_time_w_coeff(datum/design/D, roundto = 1)
	return round(D.build_time * time_coeff, roundto)