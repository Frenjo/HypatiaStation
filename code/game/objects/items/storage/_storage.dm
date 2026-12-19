// To clarify:
// For use_to_pickup and allow_quick_gather functionality,
// see item/attackby() (/game/objects/items.dm)
// Do not remove this functionality without good reason, cough reagent_containers cough.
// -Sayu

/obj/item/storage
	name = "storage"
	icon = 'icons/obj/storage/storage.dmi'

	var/storage_type = /datum/storage // The type of storage datum to create.

	// These are only the starting settings, which are copied to the storage datum when it's created.
	// Anything which checks or changes them afterwards should use the datum instead.
	var/list/can_hold = list() //List of objects which this item can store (if set, it can't store anything else)
	var/list/cant_hold = list() //List of objects which this item can't store (in effect only if can_hold isn't set)
	var/max_w_class = WEIGHT_CLASS_SMALL //Max size of objects that this object can store (in effect only if can_hold isn't set)
	var/max_combined_w_class = 14 //The sum of the w_classes of all the items in this storage item.
	var/storage_slots = 7 //The number of storage slots in this container.
	var/use_to_pickup	//Set this to make it possible to use this item in an inverse way, so you can have the item in your hand and click items on the floor to pick them up.
	var/display_contents_with_number	//Set this to make the storage item group contents of the same type and display them as a number.
	var/allow_quick_empty	//Set this variable to allow the object to have the 'empty' verb, which dumps all the contents on the floor.
	var/allow_quick_gather	//Set this variable to allow the object to have the 'toggle mode' verb, which quickly collects all items from a tile.
	var/foldable = null	// BubbleWrap - if set, can be folded (when empty) into a sheet of cardboard
	var/use_sound = "rustle"	//sound played when used. null for no sound.

	// An associative list of typepaths of things the item will spawn with and their quantities.
	// If an entry isn't associative, the quantity is assumed to be one.
	var/list/starts_with = null

/obj/item/storage/New()
	SHOULD_CALL_PARENT(TRUE)

	. = ..()
	if(allow_quick_empty)
		verbs.Add(/obj/item/storage/verb/quick_empty)
	else
		verbs.Remove(/obj/item/storage/verb/quick_empty)

	if(allow_quick_gather)
		verbs.Add(/obj/item/storage/verb/toggle_gathering_mode)
	else
		verbs.Remove(/obj/item/storage/verb/toggle_gathering_mode)

	storage = new storage_type(src)

	// Spawns the items in the starts_with list.
	if(isnotnull(starts_with))
		for(var/type in starts_with)
			// If the entry isn't associative, then assume we just want a single one.
			var/count = starts_with[type]
			if(isnull(count))
				new type(src)
			else
				for(var/i = 0; i < count; i++)
					new type(src)

/obj/item/storage/Destroy()
	QDEL_NULL(storage)
	return ..()

/obj/item/storage/MouseDrop(obj/over_object)
	if(ishuman(usr) || isprimitive(usr)) //so monkeys can take off their backpacks -- Urist
		if(ismecha(usr.loc)) // stops inventory actions in a mech
			return

		if(over_object == usr && Adjacent(usr)) // this must come before the screen objects only block
			storage.open(usr)

		if(!(istype(over_object, /atom/movable/screen)))
			return ..()

		//makes sure that the storage is equipped, so that we can't drag it into our hand from miles away.
		//there's got to be a better way of doing this.
		if(!(loc == usr) || (isnotnull(loc) && loc.loc == usr))
			return

		if(!(usr.restrained()) && !(usr.stat))
			switch(over_object.name)
				if("r_hand")
					usr.u_equip(src)
					usr.put_in_r_hand(src)
				if("l_hand")
					usr.u_equip(src)
					usr.put_in_l_hand(src)
			add_fingerprint(usr)
			return

//This proc is called when you want to place an item into the storage item.
/obj/item/storage/attackby(obj/item/W, mob/user)
	..()

	if(isrobot(user))
		to_chat(user, SPAN_INFO("You're a robot. No."))
		return //Robots can't interact with storage items.

	if(!storage.can_be_inserted(W))
		return

	if(istype(W, /obj/item/tray))
		var/obj/item/tray/T = W
		if(T.calc_carry() > 0)
			if(prob(85))
				to_chat(user, SPAN_WARNING("The tray won't fit in [src]."))
				return
			else
				W.forceMove(user.loc)
				if(user.s_active != storage)
					user.client?.screen.Remove(W)
				W.dropped(user)
				to_chat(user, SPAN_WARNING("God damnit!"))

	W.add_fingerprint(user)
	storage.handle_item_insertion(W)

/obj/item/storage/dropped(mob/user)
	return

/obj/item/storage/attack_hand(mob/user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.l_pocket == src && !H.get_active_hand())	//Prevents opening if it's in a pocket.
			H.put_in_hands(src)
			H.l_pocket = null
			return
		if(H.r_pocket == src && !H.get_active_hand())
			H.put_in_hands(src)
			H.r_pocket = null
			return

	if(loc == user)
		storage.open(user)
	else
		..()
		for(var/mob/M in range(1))
			if(M.s_active == storage)
				storage.close(M)
	add_fingerprint(user)

/obj/item/storage/verb/toggle_gathering_mode()
	set category = null
	set name = "Switch Gathering Method"

	if(loc != usr)
		return

	storage.collection_mode = !storage.collection_mode
	switch(storage.collection_mode)
		if(1)
			to_chat(usr, SPAN_INFO("[src] now picks up all items in a tile at once."))
		if(0)
			to_chat(usr, SPAN_INFO("[src] now picks up one item at a time."))

/obj/item/storage/verb/quick_empty()
	set category = null
	set name = "Empty Contents"

	if((!ishuman(usr) && (loc != usr)) || usr.stat || usr.restrained())
		return

	storage.quick_empty(usr)

/obj/item/storage/emp_act(severity)
	if(!isliving(loc))
		for(var/obj/O in contents)
			O.emp_act(severity)
	..()

// BubbleWrap - A box can be folded up to make card
/obj/item/storage/attack_self(mob/user)
	//Clicking on itself will empty it, if it has the verb to do that.
	if(user.get_active_hand() == src)
		if(verbs.Find(/obj/item/storage/verb/quick_empty))
			quick_empty()
			return

	// Otherwise we'll try to fold it.
	if(!ispath(foldable))
		return
	if(length(contents))
		to_chat(user, SPAN_WARNING("You can't fold \the [src] with items still inside!"))
		return

	var/found = FALSE
	// Close any open UI windows first
	for(var/mob/M in range(1))
		if(M.s_active == storage)
			storage.close(M)
		if(M == user)
			found = TRUE
	if(!found)	// User is too far away
		return
	// Now make the cardboard
	to_chat(user, SPAN_NOTICE("You fold \the [src] flat."))
	new foldable(GET_TURF(src))
	qdel(src)
//BubbleWrap END

/obj/item/storage/hear_talk(mob/M, text)
	for_no_type_check(var/atom/movable/mover, src)
		if(isobj(mover))
			var/obj/O = mover
			O.hear_talk(M, text)

//Returns the storage depth of an atom. This is the number of storage items the atom is contained in before reaching toplevel (the area).
//Returns -1 if the atom was not found on container.
/atom/proc/storage_depth(atom/container)
	var/depth = 0
	var/atom/cur_atom = src

	while(cur_atom && !(cur_atom in container.contents))
		if(isarea(cur_atom))
			return -1
		if(istype(cur_atom.loc, /obj/item/storage))
			depth++
		cur_atom = cur_atom.loc

	if(isnull(cur_atom))
		return -1	//inside something with a null loc.

	return depth

//Like storage depth, but returns the depth to the nearest turf
//Returns -1 if no top level turf (a loc was null somewhere, or a non-turf atom's loc was an area somehow).
/atom/proc/storage_depth_turf()
	var/depth = 0
	var/atom/cur_atom = src

	while(cur_atom && !isturf(cur_atom))
		if(isarea(cur_atom))
			return -1
		if(istype(cur_atom.loc, /obj/item/storage))
			depth++
		cur_atom = cur_atom.loc

	if(isnull(cur_atom))
		return -1	//inside something with a null loc.

	return depth