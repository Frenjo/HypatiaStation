//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31
/obj/machinery/autolathe
	name = "autolathe"
	desc = "It produces items using steel and glass."
	icon = 'icons/obj/machines/fabricators/autolathe.dmi'
	icon_state = "autolathe"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE

	power_usage = alist(
		USE_POWER_IDLE = 10,
		USE_POWER_ACTIVE = 100
	)

	var/datum/research/files

	var/hacked = FALSE
	var/disabled = FALSE
	var/shocked = FALSE

	var/datum/wires/autolathe/wires = null

	var/datum/design/being_built = null	// The design being built right now.
	var/build_amount = 0				// How many of it are being built.
	var/build_start_time = 0			// The world.time at which it was started.

/obj/machinery/autolathe/New()
	add_component(/datum/component/material_container, list(
		/decl/material/iron, /decl/material/steel,
		/decl/material/plastic, /decl/material/glass
	))
	. = ..()
	files = new /datum/research/autolathe() // Sets up the research data holder.
	wires = new /datum/wires/autolathe(src)

/obj/machinery/autolathe/Destroy()
	QDEL_NULL(files)
	QDEL_NULL(wires)
	return ..()

/obj/machinery/autolathe/add_parts()
	component_parts = list(
		new /obj/item/circuitboard/autolathe(src),
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/manipulator(src),
		new /obj/item/stock_part/console_screen(src)
	)
	return TRUE

/obj/machinery/autolathe/refresh_parts()
	var/total_rating = 0
	for(var/obj/item/stock_part/matter_bin/bin in component_parts)
		total_rating += bin.rating
	total_rating *= 25000
	GET_COMPONENT(container, /datum/component/material_container)
	container.set_max_capacity(total_rating * 2)

/obj/machinery/autolathe/proc/shock(mob/user, prb)
	if(stat & (BROKEN | NOPOWER))		// unpowered, no shock
		return 0
	if(!prob(prb))
		return 0
	make_sparks(5, TRUE, src)
	if(electrocute_mob(user, GET_AREA(src), src, 0.7))
		return 1
	else
		return 0

/obj/machinery/autolathe/attack_tool(obj/item/tool, mob/user)
	if(stat)
		return TRUE
	if(isnotnull(being_built) && (isscrewdriver(tool) || iscrowbar(tool)))
		to_chat(user, SPAN_WARNING("\The [src] is busy. Please wait for completion of the previous operation."))
		return TRUE
	if(panel_open && (iswirecutter(tool) || ismultitool(tool)))
		attack_hand(user)
		return TRUE

	return ..()

/obj/machinery/autolathe/on_panel_toggled(mob/user)
	icon_state = panel_open ? "autolathe_t" : "autolathe"
	if(panel_open)
		global.PCnanoui.close_uis(src)

/obj/machinery/autolathe/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	if(panel_open)
		to_chat(user, SPAN_WARNING("You can't load \the [src] while it's opened."))
		return TRUE

	// If it doesn't have any matter then we obviously can't recycle it.
	if(!length(I.matter_amounts))
		to_chat(user, SPAN_WARNING("\The [I] does not contain sufficient material to be accepted by \the [src]."))
		return TRUE

	GET_COMPONENT(container, /datum/component/material_container)
	for_no_type_check_assoc(var/decl/material/material_type, material_amount, I.matter_amounts)
		// If it has any matter that we can't accept, then we also can't recycle it.
		if(!container.can_contain(material_type))
			to_chat(user, SPAN_WARNING("\The [src] cannot accept \the [I]!"))
			return TRUE
		// Finally, if any of the required material storages are full, then we again can't recycle it.
		if(!container.can_add_amount(material_type, material_amount))
			to_chat(user, SPAN_WARNING("\The [src] is full. Please remove [lowertext(material_type::name)] from \the [src] in order to insert more."))
			return TRUE

	add_item(I, user)
	return TRUE

/obj/machinery/autolathe/attack_hand(mob/user)
	if(..())
		return
	if(shocked)
		shock(user, 50)

	user.set_machine(src)
	if(panel_open)
		wires.Interact(user)
	else if(disabled)
		to_chat(user, SPAN_WARNING("You press the button, but nothing happens."))
	else
		ui_interact(user)

/obj/machinery/autolathe/proc/set_hacked(new_hacked)
	hacked = new_hacked
	files.show_hidden_designs = hacked
	files.refresh_research()
	global.PCnanoui.update_uis(src)

/*
 * build_design()
 *
 * Starts building one or more copies of the provided design, as long as nothing else is being built and there are enough materials.
 * This takes the same amount of time no matter how many are being built.
 * Returns TRUE if it was started, otherwise returns FALSE.
 */
/obj/machinery/autolathe/proc/build_design(datum/design/D, amount)
	GET_COMPONENT(container, /datum/component/material_container)
	if(isnotnull(being_built) || !container.has_materials(D.materials, amount))
		return FALSE

	being_built = D
	build_amount = amount
	build_start_time = world.time
	var/total_amount_used = container.remove_materials(D.materials, amount)
	icon_state = "autolathe_n"
	power_usage[USE_POWER_ACTIVE] = max(2000, total_amount_used / 5)
	update_power_state(USE_POWER_ACTIVE)
	spawn(D.build_time)
		if(!GC_DESTROYED(src))
			finish_design()
	return TRUE

// Creates whatever was being built, as a single stack if possible.
/obj/machinery/autolathe/proc/finish_design()
	var/datum/design/D = being_built
	being_built = null
	update_power_state(USE_POWER_IDLE)
	power_usage[USE_POWER_ACTIVE] = initial(power_usage[USE_POWER_ACTIVE])
	icon_state = "autolathe"

	var/turf/output_turf = get_step(src, SOUTH)
	if(ispath(D.build_path, /obj/item/stack))
		var/obj/item/stack/output_stack = create_output(D, output_turf)
		output_stack.amount = build_amount
	else
		for(var/i in 1 to build_amount)
			create_output(D, output_turf)
	global.PCnanoui.update_uis(src)

// Creates and returns a single copy of the provided design, which can be recycled for the materials that it cost.
/obj/machinery/autolathe/proc/create_output(datum/design/D, turf/output_turf)
	var/obj/item/output = new D.build_path()
	output.forceMove(output_turf)
	for(var/material_type, material_amount in D.materials)
		output.matter_amounts[material_type] = material_amount
	return output

// Recycles the provided item, or as much of it as there's room for if it's a stack.
/obj/machinery/autolathe/proc/add_item(obj/item/I, mob/user)
	var/amount = 1
	var/list/added_materials = I.matter_amounts
	GET_COMPONENT(container, /datum/component/material_container)
	if(istype(I, /obj/item/stack))
		var/obj/item/stack/input_stack = I
		if(!do_after(user, 0.25 SECONDS))
			to_chat(user, SPAN_WARNING("You fail to insert \the [input_stack] into \the [src]."))
			return
		amount = input_stack.amount
		for(var/material_type, material_amount in added_materials)
			amount = min(amount, round(container.get_remaining_type_capacity(material_type) / material_amount))
		if(amount < 1) // It could have been filled or used up while waiting.
			return
		input_stack.use(amount)
		to_chat(user, SPAN_INFO("You insert [amount] [input_stack.singular_name]\s into \the [src]."))
	else
		to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]."))
		user.drop_from_inventory(I)
		qdel(I)

	var/total_amount_added = container.add_materials(added_materials, amount)
	use_power(max(1000, total_amount_added / 10))
	global.PCnanoui.update_uis(src)