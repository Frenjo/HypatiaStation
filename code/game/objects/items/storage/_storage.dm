// To clarify:
// For use_to_pickup and allow_quick_gather functionality,
// see item/attackby() (/game/objects/items.dm)
// Do not remove this functionality without good reason, cough reagent_containers cough.
// -Sayu

/obj/item/storage
	name = "storage"
	icon = 'icons/obj/storage/storage.dmi'

	storage_type = /datum/storage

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

/obj/item/storage/dropped(mob/user)
	return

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

// Returns the storage which this is directly inside of, if there is any.
/atom/proc/get_containing_storage()
	RETURN_TYPE(/datum/storage)

	var/obj/container = loc
	return istype(container) ? container.storage : null

//Returns the storage depth of an atom. This is the number of storage items the atom is contained in before reaching toplevel (the area).
//Returns -1 if the atom was not found on container.
/atom/proc/storage_depth(atom/container)
	var/depth = 0
	var/atom/cur_atom = src

	while(cur_atom && !(cur_atom in container.contents))
		if(isarea(cur_atom))
			return -1
		if(isnotnull(cur_atom.get_containing_storage()))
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
		if(isnotnull(cur_atom.get_containing_storage()))
			depth++
		cur_atom = cur_atom.loc

	if(isnull(cur_atom))
		return -1	//inside something with a null loc.

	return depth