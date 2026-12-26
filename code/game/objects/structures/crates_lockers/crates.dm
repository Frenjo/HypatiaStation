//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/obj/structure/closet/crate
	name = "crate"
	desc = "A rectangular steel crate."
	icon = 'icons/obj/storage/crate.dmi'
	icon_state = "crate"
	icon_opened = "crateopen"
	icon_closed = "crate"
	climbable = 1
//	mouse_drag_pointer = MOUSE_ACTIVE_POINTER	//???

	var/rigged = 0

/obj/structure/closet/crate/can_open()
	return TRUE

/obj/structure/closet/crate/can_close()
	return TRUE

/obj/structure/closet/crate/open()
	if(src.opened)
		return FALSE
	if(!src.can_open())
		return FALSE

	if(rigged && locate(/obj/item/radio/electropack) in src)
		if(isliving(usr))
			var/mob/living/L = usr
			if(L.electrocute_act(17, src))
				make_sparks(5, TRUE, src)
				return 2

	playsound(src, 'sound/machines/click.ogg', 15, 1, -3)
	for(var/obj/O in src)
		O.forceMove(GET_TURF(src))
	icon_state = icon_opened
	src.opened = 1

	if(climbable)
		structure_shaken()

	return TRUE

/obj/structure/closet/crate/close()
	if(!src.opened)
		return FALSE
	if(!src.can_close())
		return FALSE

	playsound(src, 'sound/machines/click.ogg', 15, 1, -3)
	var/itemcount = 0
	for(var/obj/O in GET_TURF(src))
		if(itemcount >= storage_capacity)
			break
		if(O.density || O.anchored || istype(O, /obj/structure/closet))
			continue
		if(istype(O, /obj/structure/stool/bed)) //This is only necessary because of rollerbeds and swivel chairs.
			var/obj/structure/stool/bed/B = O
			if(B.buckled_mob)
				continue
		O.forceMove(src)
		itemcount++

	icon_state = icon_closed
	src.opened = 0
	return TRUE

/obj/structure/closet/crate/can_weld()
	return FALSE

/obj/structure/closet/crate/attack_tool(obj/item/tool, mob/user)
	if(iscable(tool) && !opened)
		if(rigged)
			to_chat(user, SPAN_NOTICE("[src] is already rigged!"))
			return TRUE
		var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(cable.do_job(tool, user, src, message = SPAN_NOTICE("You rig [src]."), amount = 2) && cable.use_up(tool, 2))
			rigged = 1
		return TRUE

	if(iswirecutter(tool) && !opened && rigged)
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, message = SPAN_NOTICE("You cut away the wiring."), volume = 100))
			rigged = 0
		return TRUE

	return ..()

/obj/structure/closet/crate/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	return FALSE // People don't fit in these.

// Puts one unanchored structure or machine that's on top of us inside, for crates which are big enough.
/obj/structure/closet/crate/proc/take_large_object()
	for(var/obj/structure/thing in loc)
		if(thing != src && !thing.anchored)
			thing.forceMove(src)
			return
	for(var/obj/machinery/machine in loc)
		if(!machine.anchored)
			machine.forceMove(src)
			return

/obj/structure/closet/crate/use_on_closed(obj/item/I, mob/user)
	if(iswirecutter(I))
		return FALSE

	if(istype(I, /obj/item/radio/electropack))
		if(!rigged)
			return FALSE
		to_chat(user, SPAN_NOTICE("You attach [I] to [src]."))
		user.drop_item()
		I.forceMove(src)
		return TRUE

	return ..()

/obj/structure/closet/crate/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			for(var/obj/O in src.contents)
				qdel(O)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			for(var/obj/O in src.contents)
				if(prob(50))
					qdel(O)
			qdel(src)
			return
		if(EX_ACT_LIGHT)
			if(prob(50))
				qdel(src)
			return
		else
	return