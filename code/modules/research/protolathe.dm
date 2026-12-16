/*
Protolathe

Similar to an autolathe, you load glass and metal sheets (but not other objects) into it to be used as raw materials for the stuff
it creates. All the menus and other manipulation commands are in the R&D console.

Note: Must be placed west/left of and R&D console to function.

*/
/obj/machinery/r_n_d/protolathe
	name = "protolathe"
	icon_state = "protolathe"
	atom_flags = ATOM_FLAG_OPEN_CONTAINER

	build_type = DESIGN_TYPE_PROTOLATHE
	build_animation = "protolathe_n"

/obj/machinery/r_n_d/protolathe/initialise()
	add_component(/datum/component/material_container, list(
		/decl/material/iron, /decl/material/steel, /decl/material/plastic, /decl/material/glass,
		/decl/material/silver, /decl/material/gold, /decl/material/diamond, /decl/material/uranium,
		/decl/material/plasma, /decl/material/bananium, /decl/material/adamantine
	), FALSE)
	. = ..()

/obj/machinery/r_n_d/protolathe/add_parts()
	component_parts = list(
		new /obj/item/circuitboard/protolathe(src),
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/matter_bin(src),
		new /obj/item/stock_part/manipulator(src),
		new /obj/item/stock_part/manipulator(src),
		new /obj/item/reagent_holder/glass/beaker(src),
		new /obj/item/reagent_holder/glass/beaker(src)
	)
	return TRUE

/obj/machinery/r_n_d/protolathe/refresh_parts()
	var/total_rating = 0
	for(var/obj/item/reagent_holder/glass/container in component_parts)
		total_rating += container.reagents.maximum_volume
	create_reagents(total_rating) // Holder for the reagents used as materials.
	total_rating = 0
	for(var/obj/item/stock_part/matter_bin/bin in component_parts)
		total_rating += bin.rating
	GET_COMPONENT(container, /datum/component/material_container)
	container.set_max_capacity(total_rating * 75000)

/obj/machinery/r_n_d/protolathe/on_panel_toggled(mob/user)
	. = ..()
	icon_state = panel_open ? "protolathe_t" : "protolathe"

/obj/machinery/r_n_d/protolathe/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE
	if(I.is_open_container())
		return TRUE

	if(panel_open)
		to_chat(user, SPAN_WARNING("You can't load \the [src] while it's opened."))
		return TRUE

	if(!linked_console)
		to_chat(user, SPAN_WARNING("\The [src] must be linked to an R&D console first!"))
		return TRUE

	if(!istype(I, /obj/item/stack/sheet))
		to_chat(user, SPAN_WARNING("You cannot insert this item into \the [src]!"))
		return TRUE

	var/obj/item/stack/sheet/sheets = I
	GET_COMPONENT(container, /datum/component/material_container)
	if(!container.can_contain(sheets.material.type))
		to_chat(user, SPAN_WARNING("\The [src] cannot accept this material!"))
		return TRUE
	if(!container.can_add_amount(sheets.material.type, sheets.perunit))
		to_chat(user, SPAN_WARNING("\The [src]'s material bin is full. Please remove material before adding more."))
		return TRUE

	add_overlay("protolathe_[sheets.material.icon_prefix]")
	busy = TRUE
	if(do_after(user, 1.6 SECONDS))
		var/sheets_added = container.add_sheets(sheets)
		to_chat(user, SPAN_INFO("You add [sheets_added] sheets to \the [src]."))
		use_power(max(1000, (sheets.perunit * sheets_added) / 10))
	else
		to_chat(user, SPAN_WARNING("You fail to insert the [sheets.name] into \the [src]."))
	busy = FALSE
	remove_overlay("protolathe_[sheets.material.icon_prefix]")

	build_next() // The queue might have been waiting for these.
	update_console()
	return TRUE