/obj/item/clothing/gloves/attack_tool(obj/item/tool, mob/user)
	//add wires
	if(iscable(tool))
		if(!can_modify(user))
			return TRUE
		if(clipped)
			to_chat(user, SPAN_NOTICE("\The [src] are too badly mangled for wiring."))
			return TRUE
		if(wired)
			to_chat(user, SPAN_NOTICE("\The [src] are already wired."))
			return TRUE

		var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(cable.do_job(tool, user, src, message = SPAN_NOTICE("You wrap some wires around \the [src]."), amount = 2) && cable.use_up(tool, 2))
			wired = TRUE
			siemens_coefficient = 3.0
			update_icon()
		return TRUE

	if(iswirecutter(tool))
		if(can_modify(user) && can_cut(user))
			var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(wirecutters.do_job(tool, user, src, volume = 100))
				cut_up(user)
		return TRUE

	return ..()

/obj/item/clothing/gloves/attack_by(obj/item/I, mob/user)
	//add cell
	if(istype(I, /obj/item/cell))
		if(!can_modify(user))
			return TRUE
		if(!wired)
			to_chat(user, SPAN_NOTICE("\The [src] need to be wired first."))
		else if(isnull(cell))
			user.drop_item()
			I.forceMove(src)
			cell = I
			to_chat(user, SPAN_NOTICE("You attach \the [cell] to \the [src]."))
			update_icon()
		else
			to_chat(user, SPAN_NOTICE("\A [cell] is already attached to \the [src]."))
		return TRUE

	if(istype(I, /obj/item/scalpel))
		if(can_modify(user) && can_cut(user))
			playsound(src, 'sound/items/Wirecutter.ogg', 100, 1)
			cut_up(user)
		return TRUE

	return ..()

// Returns TRUE if these can have anything added to them or cut off of them, otherwise tells the user why not.
/obj/item/clothing/gloves/proc/can_modify(mob/user)
	return TRUE

// Stunglove overlays don't work nicely with these.
/obj/item/clothing/gloves/boxing/can_modify(mob/user)
	to_chat(user, SPAN_NOTICE("That won't work.")) //i'm not putting my lips on that!
	return FALSE

// Returns TRUE if there's anything left to cut off of these, otherwise tells the user.
/obj/item/clothing/gloves/proc/can_cut(mob/user)
	if(isnull(cell) && !wired && clipped)
		to_chat(user, SPAN_NOTICE("\The [src] have already been clipped!"))
		return FALSE
	return TRUE

// Cuts off the cell, then the wires, and then the fingertips.
/obj/item/clothing/gloves/proc/cut_up(mob/user)
	//stunglove stuff
	if(isnotnull(cell))
		cell.updateicon()
		to_chat(user, SPAN_NOTICE("You cut \the [cell] away from \the [src]."))
		cell.forceMove(GET_TURF(src))
		cell = null
		update_icon()
		return

	if(wired) //wires disappear into the void because fuck that shit
		wired = FALSE
		siemens_coefficient = initial(siemens_coefficient)
		to_chat(user, SPAN_NOTICE("You cut the wires away from \the [src]."))
		update_icon()
		return

	//clipping fingertips
	user.visible_message(
		SPAN_WARNING("[user] cuts the fingertips off of \the [src]."),
		SPAN_WARNING("You cut the fingertips off of \the [src].")
	)
	clipped = TRUE
	name = "mangled [name]"
	desc = "[desc]<br>They have had the fingertips cut off of them."
	if("exclude" in species_restricted)
		species_restricted -= /decl/species/soghun
		species_restricted -= /decl/species/tajaran

/obj/item/clothing/gloves/update_icon()
	..()
	cut_overlays()
	if(wired)
		add_overlay("gloves_wire")
	if(cell)
		add_overlay("gloves_cell")