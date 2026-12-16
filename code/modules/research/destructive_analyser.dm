//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:33

/*
Destructive Analyser

It is used to destroy hand-held objects and advance technological research. Controls are in the linked R&D console.

Note: Must be placed within 3 tiles of the R&D Console
*/
/obj/machinery/r_n_d/destructive_analyser
	name = "destructive analyser"
	icon_state = "d_analyser"

	var/obj/item/loaded_item = null
	var/decon_mod = 1

/obj/machinery/r_n_d/destructive_analyser/add_parts()
	component_parts = list(
		new /obj/item/circuitboard/destructive_analyser(src),
		new /obj/item/stock_part/scanning_module(src),
		new /obj/item/stock_part/manipulator(src),
		new /obj/item/stock_part/micro_laser(src)
	)
	return TRUE

/obj/machinery/r_n_d/destructive_analyser/refresh_parts()
	var/total_rating = 0
	for(var/obj/item/stock_part/part in src)
		total_rating += part.rating * 0.1
	total_rating = clamp(total_rating, 0, 1)
	decon_mod = total_rating

/obj/machinery/r_n_d/destructive_analyser/meteorhit()
	qdel(src)
	return

/obj/machinery/r_n_d/destructive_analyser/on_panel_toggled(mob/user)
	. = ..()
	icon_state = panel_open ? "d_analyser_t" : "d_analyser"

// Empties the machine and returns whatever was in it, which still needs to be moved or deleted.
/obj/machinery/r_n_d/destructive_analyser/proc/unload_item()
	RETURN_TYPE(/obj/item)

	var/obj/item/item = loaded_item
	loaded_item = null
	icon_state = "d_analyser"
	return item

/obj/machinery/r_n_d/destructive_analyser/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	if(panel_open)
		to_chat(user, SPAN_WARNING("You can't load \the [src] while it's opened."))
		return TRUE

	if(!linked_console)
		to_chat(user, SPAN_WARNING("\The [src] must be linked to an R&D console first!"))
		return TRUE

	if(isnotnull(loaded_item))
		return TRUE
	if(isrobot(user)) // Don't put your module items in there!
		return TRUE

	if(!I.origin_tech)
		to_chat(user, SPAN_WARNING("This doesn't seem to have a tech origin!"))
		return TRUE
	var/list/temp_tech = I.origin_tech
	if(!length(temp_tech))
		to_chat(user, SPAN_WARNING("You cannot deconstruct this item!"))
		return TRUE
	if(I.reliability < 90 && !I.crit_fail)
		to_chat(user, SPAN_WARNING("This item is neither reliable enough nor broken enough to learn from."))
		return TRUE

	busy = TRUE
	loaded_item = I
	user.drop_item()
	I.forceMove(src)
	to_chat(user, SPAN_INFO("You add \the [I] to \the [src]!"))
	flick("d_analyser_la", src)
	spawn(10)
		icon_state = "d_analyser_l"
		busy = FALSE
		update_console()
	return TRUE