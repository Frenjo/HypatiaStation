/*
 * Storage
 *
 * Lets an object hold items and show them to people. The items are still physically inside of the holder.
 * Storage items create this from their storage_type.
 */
/datum/storage
	var/obj/holder // The object which the items are stored inside of.

	var/list/can_hold = list() //List of objects which this can store (if set, it can't store anything else)
	var/list/cant_hold = list() //List of objects which this can't store (in effect only if can_hold isn't set)
	var/list/is_seeing = list() //List of mobs which are currently seeing the contents of this storage
	var/max_w_class = WEIGHT_CLASS_SMALL //Max size of objects that this can store (in effect only if can_hold isn't set)
	var/max_combined_w_class = 14 //The sum of the w_classes of all the items in this.
	var/storage_slots = 7 //The number of storage slots in this.
	var/atom/movable/screen/storage/boxes = null
	var/atom/movable/screen/close/closer = null
	var/use_to_pickup	//Set this to make it possible to use the holder in an inverse way, so you can have it in your hand and click items on the floor to pick them up.
	var/display_contents_with_number	//Set this to group contents of the same type and display them as a number.
	var/collection_mode = 1;  //0 = pick one at a time, 1 = pick all on tile
	var/use_sound = "rustle"	//sound played when used. null for no sound.

/datum/storage/New(obj/new_holder)
	. = ..()
	holder = new_holder
	copy_item_settings()

	boxes = new /atom/movable/screen/storage()
	boxes.name = "storage"
	boxes.master = holder
	boxes.icon_state = "block"
	boxes.screen_loc = "7,7 to 10,8"

	closer = new /atom/movable/screen/close()
	closer.master = holder
	closer.icon_state = "x"
	orient2hud()

/datum/storage/Destroy()
	close_all()
	QDEL_NULL(boxes)
	QDEL_NULL(closer)
	holder = null
	return ..()

// Storage items still set their own limits, so this copies them over.
// TODO: Remove this once each type's settings are in its own storage datum.
/datum/storage/proc/copy_item_settings()
	var/obj/item/storage/item = holder
	if(!istype(item))
		return

	can_hold = item.can_hold
	cant_hold = item.cant_hold
	max_w_class = item.max_w_class
	max_combined_w_class = item.max_combined_w_class
	storage_slots = item.storage_slots
	use_to_pickup = item.use_to_pickup
	display_contents_with_number = item.display_contents_with_number
	use_sound = item.use_sound

// Returns everything inside of this, including anything that's inside of those things.
/datum/storage/proc/return_inv()
	var/list/L = list()
	L.Add(holder.contents)

	for(var/obj/O in holder)
		L.Add(O.return_inv())
	return L

/datum/storage/proc/show_to(mob/user)
	if(user.s_active != src)
		for(var/obj/item/I in holder)
			if(I.on_found(user))
				return
	if(isnotnull(user.s_active))
		user.s_active.hide_from(user)
	user.client.screen.Remove(boxes)
	user.client.screen.Remove(closer)
	user.client.screen.Remove(holder.contents)
	user.client.screen.Add(boxes)
	user.client.screen.Add(closer)
	user.client.screen.Add(holder.contents)
	user.s_active = src
	is_seeing |= user

/datum/storage/proc/hide_from(mob/user)
	if(isnull(user.client))
		return
	user.client.screen.Remove(boxes)
	user.client.screen.Remove(closer)
	user.client.screen.Remove(holder.contents)
	if(user.s_active == src)
		user.s_active = null
	is_seeing.Remove(user)

/datum/storage/proc/open(mob/user)
	if(isnotnull(use_sound))
		playsound(holder.loc, use_sound, 50, 1, -5)

	orient2hud(user)
	user.s_active?.close(user)
	show_to(user)

/datum/storage/proc/close(mob/user)
	hide_from(user)
	user.s_active = null

/datum/storage/proc/close_all()
	for(var/mob/M in can_see_contents())
		close(M)
		. = 1

/datum/storage/proc/can_see_contents()
	var/list/cansee = list()
	for(var/mob/M in is_seeing)
		if(M.s_active == src && isnotnull(M.client))
			cansee |= M
		else
			is_seeing.Remove(M)
	return cansee

//This proc draws out the inventory and places the items on it. tx and ty are the upper left tile and mx, my are the bottm right.
//The numbers are calculated from the bottom-left The bottom-left slot being 1,1.
/datum/storage/proc/orient_objs(tx, ty, mx, my)
	var/cx = tx
	var/cy = ty
	boxes.screen_loc = "[tx]:,[ty] to [mx],[my]"
	for(var/obj/O in holder.contents)
		O.screen_loc = "[cx],[cy]"
		O.layer_to_hud()
		cx++
		if(cx > mx)
			cx = tx
			cy--
	closer.screen_loc = "[mx + 1],[my]"

//This proc draws out the inventory and places the items on it. It uses the standard position.
/datum/storage/proc/standard_orient_objs(rows, cols, list/obj/item/display_contents)
	var/cx = 4
	var/cy = 2 + rows
	boxes.screen_loc = "4:16,2:16 to [4 + cols]:16,[2 + rows]:16"

	if(display_contents_with_number)
		for(var/datum/numbered_display/ND in display_contents)
			ND.sample_object.screen_loc = "[cx]:16,[cy]:16"
			ND.sample_object.maptext = "<font color='white'>[(ND.number > 1)? "[ND.number]" : ""]</font>"
			ND.sample_object.layer_to_hud()
			cx++
			if(cx > (4 + cols))
				cx = 4
				cy--
	else
		for(var/obj/O in holder.contents)
			O.screen_loc = "[cx]:16,[cy]:16"
			O.maptext = ""
			O.layer_to_hud()
			cx++
			if(cx > (4 + cols))
				cx = 4
				cy--
	closer.screen_loc = "[4 + cols + 1]:16,2:16"

//This proc determins the size of the inventory to be displayed. Please touch it only if you know what you're doing.
/datum/storage/proc/orient2hud(mob/user)
	var/adjusted_contents = length(holder.contents)

	//Numbered contents display
	var/list/datum/numbered_display/numbered_contents
	if(display_contents_with_number)
		numbered_contents = list()
		adjusted_contents = 0
		for(var/obj/item/I in holder.contents)
			var/found = FALSE
			for(var/datum/numbered_display/ND in numbered_contents)
				if(ND.sample_object.type == I.type)
					ND.number++
					found = TRUE
					break
			if(!found)
				adjusted_contents++
				numbered_contents.Add(new /datum/numbered_display(I))

	//var/mob/living/carbon/human/H = user
	var/row_num = 0
	var/col_count = min(7, storage_slots) -1
	if(adjusted_contents > 7)
		row_num = round((adjusted_contents-1) / 7) // 7 is the maximum allowed width.
	standard_orient_objs(row_num, col_count, numbered_contents)

//This proc return 1 if the item can be picked up and 0 if it can't.
//Set the stop_messages to stop it from printing messages
/datum/storage/proc/can_be_inserted(obj/item/W, stop_messages = FALSE)
	if(!istype(W))
		return //Not an item

	if(holder.loc == W)
		return 0 //Means the item is already in the storage item
	if(length(holder.contents) >= storage_slots)
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[holder] is full, make some space."))
		return 0 //Storage item is full

	if(length(can_hold))
		var/ok = FALSE
		for(var/A in can_hold)
			if(istype(W, A))
				ok = TRUE
				break
		if(!ok)
			if(!stop_messages)
				if(istype(W, /obj/item/hand_labeler))
					return 0
				to_chat(usr, SPAN_NOTICE("[holder] cannot hold [W]."))
			return 0

	for(var/A in cant_hold) //Check for specific items which this container can't hold.
		if(istype(W, A))
			if(!stop_messages)
				to_chat(usr, SPAN_NOTICE("[holder] cannot hold [W]."))
			return 0

	if(W.w_class > max_w_class)
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[W] is too big for this [holder]."))
		return 0

	var/sum_w_class = W.w_class
	for(var/obj/item/I in holder.contents)
		sum_w_class += I.w_class //Adds up the combined w_classes which will be in the storage item if the item is added to it.

	if(sum_w_class > max_combined_w_class)
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[holder] is full, make some space."))
		return 0

	if(isnotnull(W.storage) && !can_hold_storage_item(W))
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[holder] cannot hold [W] as it's a storage item of the same size."))
		return 0 //To prevent the stacking of same sized storage items.

	return 1

// Returns TRUE if another storage item is small enough to fit in this, separately from the usual size limits.
/datum/storage/proc/can_hold_storage_item(obj/item/W)
	var/obj/item/holder_item = holder
	return !istype(holder_item) || W.w_class < holder_item.w_class

//This proc handles items being inserted. It does not perform any checks of whether an item can or can't be inserted. That's done by can_be_inserted()
//The stop_warning parameter will stop the insertion message from being displayed. It is intended for cases where you are inserting multiple items at once,
//such as when picking up all the items on a tile with one click.
/datum/storage/proc/handle_item_insertion(obj/item/W, prevent_warning = 0)
	if(!istype(W))
		return 0
	if(isnotnull(usr))
		usr.u_equip(W)
		usr.update_icons()	//update our overlays
	W.forceMove(holder)
	W.on_enter_storage(src)
	if(isnotnull(usr))
		if(usr.s_active != src)
			usr.client?.screen.Remove(W)
		W.dropped(usr)
		holder.add_fingerprint(usr)

		if(!prevent_warning && !istype(W, /obj/item/gun/energy/crossbow))
			for(var/mob/M in viewers(usr, null))
				if(M == usr)
					to_chat(usr, SPAN_NOTICE("You put \the [W] into [holder]."))
				else if(M in range(1)) //If someone is standing close enough, they can tell what it is...
					M.show_message(SPAN_NOTICE("[usr] puts [W] into [holder]."))
				else if(W?.w_class >= 3.0) //Otherwise they can only see large or normal items from a distance...
					M.show_message(SPAN_NOTICE("[usr] puts [W] into [holder]."))

		orient2hud(usr)
		usr.s_active?.show_to(usr)
	holder.update_icon()
	return 1

//Call this proc to handle the removal of an item from the storage item. The item will be moved to the atom sent as new_target
/datum/storage/proc/remove_from_storage(obj/item/W, atom/new_location)
	if(!istype(W))
		return 0

	for(var/mob/M in range(1, holder.loc))
		if(M.s_active == src)
			M.client?.screen.Remove(W)

	if(new_location)
		if(ismob(holder.loc))
			W.dropped(usr)
		if(ismob(new_location))
			W.layer_to_hud()
		else
			W.reset_plane_and_layer()
		W.forceMove(new_location)
	else
		W.forceMove(GET_TURF(holder))

	if(isnotnull(usr))
		orient2hud(usr)
		usr.s_active?.show_to(usr)
	if(isnotnull(W.maptext))
		W.maptext = ""
	W.on_exit_storage(src)
	holder.update_icon()
	return 1

// Drops everything where the holder is.
/datum/storage/proc/quick_empty(mob/user)
	var/turf/T = GET_TURF(holder)
	hide_from(user)
	for(var/obj/item/I in holder.contents)
		remove_from_storage(I, T)

// Returns TRUE if this should stay open after the user has moved.
/datum/storage/proc/stays_open_for(mob/user)
	return get_worn_item() in user.contents

// Returns the item which is actually worn or held, as the holder could be attached to something else.
/datum/storage/proc/get_worn_item()
	RETURN_TYPE(/obj)

	return holder

/*
 * Holder Interactions
 *
 * These are called by the holder, so that anything which has storage can be used in the same way.
 */
// Returns TRUE if the click was handled, or FALSE if the holder should do what it normally would.
/datum/storage/proc/handle_attack_hand(mob/user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.l_pocket == holder && !H.get_active_hand())	//Prevents opening if it's in a pocket.
			H.put_in_hands(holder)
			H.l_pocket = null
			return TRUE
		if(H.r_pocket == holder && !H.get_active_hand())
			H.put_in_hands(holder)
			H.r_pocket = null
			return TRUE

	holder.add_fingerprint(user)
	if(holder.loc == user || !isitem(holder))
		open(user)
		return TRUE

	close_all() // It's about to be picked up.
	return FALSE

//This proc is called when you want to place an item into the storage.
/datum/storage/proc/handle_attackby(obj/item/W, mob/user)
	if(isrobot(user))
		to_chat(user, SPAN_INFO("You're a robot. No."))
		return //Robots can't interact with storage items.

	if(!can_be_inserted(W))
		return

	if(istype(W, /obj/item/tray))
		var/obj/item/tray/T = W
		if(T.calc_carry() > 0)
			if(prob(85))
				to_chat(user, SPAN_WARNING("The tray won't fit in [holder]."))
				return
			else
				W.forceMove(user.loc)
				if(user.s_active != src)
					user.client?.screen.Remove(W)
				W.dropped(user)
				to_chat(user, SPAN_WARNING("God damnit!"))

	W.add_fingerprint(user)
	handle_item_insertion(W)

// Returns TRUE if the holder should do what it normally would when dragged.
/datum/storage/proc/handle_mouse_drop(mob/user, atom/over)
	if(!ishuman(user) && !isprimitive(user)) //so monkeys can take off their backpacks -- Urist
		return FALSE
	if(ismecha(user.loc)) // stops inventory actions in a mech
		return FALSE

	if(over == user && holder.Adjacent(user)) // this must come before the screen objects only block
		open(user)
		return FALSE

	if(!istype(over, /atom/movable/screen))
		return TRUE

	//makes sure that the holder is equipped, so that we can't drag it into our hand from miles away.
	//there's got to be a better way of doing this.
	if(holder.loc != user)
		return FALSE

	if(!user.restrained() && !user.stat)
		switch(over.name)
			if("r_hand")
				user.u_equip(holder)
				user.put_in_r_hand(holder)
			if("l_hand")
				user.u_equip(holder)
				user.put_in_l_hand(holder)
		holder.add_fingerprint(user)
	return FALSE

/datum/storage/proc/handle_emp_act(severity)
	var/obj/worn_item = get_worn_item()
	if(isliving(worn_item.loc)) // Whoever is wearing or holding it handles everything that they have.
		return
	for(var/obj/O in holder.contents)
		O.emp_act(severity)

/datum/storage/proc/handle_hear_talk(mob/M, text)
	for(var/obj/O in holder)
		O.hear_talk(M, text)

/datum/numbered_display
	var/obj/item/sample_object
	var/number

/datum/numbered_display/New(obj/item/sample)
	if(!istype(sample))
		qdel(src)
	sample_object = sample
	number = 1