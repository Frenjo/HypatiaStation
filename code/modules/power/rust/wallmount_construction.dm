// Originally from code/WorkInProgress/Cael_Aislinn/Rust/wallmount_construction.dm.
/*
 * R-UST Wall Mounts
 *
 * Things for the R-UST engine which are built into a wall, and share the same way of being put together and taken apart.
 */
/obj/item/frame/rust
	icon = 'icons/obj/machines/rust.dmi'
	w_class = WEIGHT_CLASS_BULKY
	refund_amt = 12
	refund_type = /obj/item/stack/sheet/plasteel
	reverse = TRUE

/obj/item/frame/rust/can_build_at(turf/location, direction, mob/user)
	return TRUE

/obj/item/frame/rust/fuel_assembly_port
	name = "Fuel Assembly Port frame"
	icon_state = "port2"
	build_machine_type = /obj/machinery/rust_wallmount/fuel_assembly_port

/obj/item/frame/rust/fuel_compressor
	name = "Fuel Compressor frame"
	icon_state = "fuel_compressor0"
	build_machine_type = /obj/machinery/rust_wallmount/fuel_compressor

/obj/machinery/rust_wallmount
	icon = 'icons/obj/machines/rust.dmi'
	anchored = TRUE

	var/opened = TRUE // Whether the maintenance cover is open.
	var/has_module = FALSE
	var/has_cables = FALSE

	var/open_icon_state
	var/closed_icon_state

	var/module_type // The circuit module that this needs.
	var/frame_type // What's left once this has been cut away from the wall.

/obj/machinery/rust_wallmount/New(turf/loc, ndir, building = FALSE)
	. = ..()
	if(building)
		set_dir(ndir)
	else
		has_module = TRUE
		has_cables = TRUE
		opened = FALSE
	icon_state = opened ? open_icon_state : closed_icon_state
	// This allows it to be embedded in a wall, yet still inside an area.
	offset_to_wall(dir, 32)

// Returns TRUE if the maintenance cover can be opened, otherwise tells the user why not.
/obj/machinery/rust_wallmount/proc/can_open_cover(mob/user)
	return TRUE

/obj/machinery/rust_wallmount/attack_tool(obj/item/tool, mob/user)
	if(iscrowbar(tool))
		if(opened && has_module)
			remove_module(tool, user)
		else
			toggle_cover(tool, user)
		return TRUE

	if(!opened)
		return ..()

	if(iscable(tool) && !has_cables)
		var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(cable.do_job(tool, user, src, 2 SECONDS, SPAN_NOTICE("You start adding cables to \the [src]..."), amount = 10) && opened && !has_cables && cable.use_up(tool, 10))
			user.visible_message(
				SPAN_NOTICE("[user] adds cables to \the [src]."),
				SPAN_NOTICE("You add cables to \the [src].")
			)
			has_cables = TRUE
		return TRUE

	if(iswirecutter(tool) && has_cables)
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, 5 SECONDS, SPAN_NOTICE("You begin to cut the cables from \the [src]...")) && opened && has_cables)
			new /obj/item/stack/cable_coil(loc, 10)
			user.visible_message(
				SPAN_NOTICE("[user] cuts the cabling inside \the [src]."),
				SPAN_NOTICE("You cut the cabling inside \the [src].")
			)
			has_cables = FALSE
		return TRUE

	if(iswelder(tool) && !has_module && !has_cables)
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(tool, user, src, 5 SECONDS, SPAN_NOTICE("You start welding \the [src]..."), amount = 3) && opened && !has_module && !has_cables && welder.use_up(tool, 3))
			new frame_type(loc)
			user.visible_message(
				SPAN_NOTICE("[user] cuts \the [src] away from the wall."),
				SPAN_NOTICE("You cut \the [src] away from the wall."),
				SPAN_WARNING("You hear welding.")
			)
			qdel(src)
		return TRUE

	return ..()

/obj/machinery/rust_wallmount/attack_by(obj/item/I, mob/user)
	if(opened && !has_module && istype(I, module_type))
		to_chat(user, SPAN_NOTICE("You begin inserting the circuit board into \the [src]."))
		playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
		if(do_after(user, 1 SECOND) && opened && !has_module && !GC_DESTROYED(I))
			has_module = TRUE
			to_chat(user, SPAN_NOTICE("You insert the circuit board into \the [src]."))
			qdel(I)
		return TRUE

	return ..()

/obj/machinery/rust_wallmount/proc/remove_module(obj/item/tool, mob/user)
	var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!crowbar.do_job(tool, user, src, 5 SECONDS, SPAN_NOTICE("You begin removing the circuit board from \the [src]."))) //lpeters - fixed grammar issues
		return
	if(!opened || !has_module)
		return

	user.visible_message(
		SPAN_NOTICE("[user] removes the circuit board from \the [src]."),
		SPAN_NOTICE("You remove the circuit board from \the [src]."),
		SPAN_INFO("You hear something being pried apart.") // TODO: Possibly change this once all the tool sound messages are standardised.
	)
	new module_type(loc)
	has_module = FALSE

/obj/machinery/rust_wallmount/proc/toggle_cover(obj/item/tool, mob/user)
	if(!opened && !can_open_cover(user))
		return
	var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!crowbar.do_job(tool, user, src, message = SPAN_NOTICE("You [opened ? "close" : "open"] the maintenance cover on \the [src].")))
		return

	opened = !opened
	icon_state = opened ? open_icon_state : closed_icon_state