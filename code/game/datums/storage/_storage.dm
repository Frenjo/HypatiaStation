/*
 * Storage
 *
 * Lets an object hold items and show them to people. The items are still physically inside of the holder.
 * Storage items create this from their storage_type.
 */
/datum/storage
	var/obj/holder // The object which the items are stored inside of.

	var/list/can_hold = null //List of objects which this can store (if set, it can't store anything else)
	var/list/cant_hold = null //List of objects which this can't store (in effect only if can_hold isn't set)
	var/max_w_class = WEIGHT_CLASS_SMALL //Max size of objects that this can store (in effect only if can_hold isn't set)
	var/max_combined_w_class = 14 //The sum of the w_classes of all the items in this.
	var/storage_slots = 7 //The number of storage slots in this.
	var/ui_type = /datum/storage_ui //The type of window to show the contents in.
	var/datum/storage_ui/ui = null //The window itself. This is only created when it's first shown to someone.
	var/use_to_pickup	//Set this to make it possible to use the holder in an inverse way, so you can have it in your hand and click items on the floor to pick them up.
	var/display_contents_with_number	//Set this to group contents of the same type and display them as a number.
	var/collection_mode = 1;  //0 = pick one at a time, 1 = pick all on tile
	var/allow_quick_empty	//Set this to give the holder the 'empty' verb, which dumps all the contents on the floor.
	var/allow_quick_gather	//Set this to give the holder the 'toggle mode' verb, which quickly collects all items from a tile.
	var/foldable = null	// BubbleWrap - if set, the holder can be folded (when empty) into a sheet of cardboard
	var/use_sound = "rustle"	//sound played when used. null for no sound.

/datum/storage/New(obj/new_holder)
	. = ..()
	holder = new_holder
	if(allow_quick_empty)
		holder.verbs.Add(/obj/item/proc/empty_storage)
	if(allow_quick_gather)
		holder.verbs.Add(/obj/item/proc/toggle_gathering_mode)

/datum/storage/Destroy()
	close_all()
	QDEL_NULL(ui)
	holder = null
	return ..()

// Returns everything inside of this, including anything that's inside of those things.
/datum/storage/proc/return_inv()
	var/list/L = list()
	L.Add(holder.contents)

	for(var/obj/O in holder)
		L.Add(O.return_inv())
	return L

// Returns everything that should be shown in the window, in order.
/datum/storage/proc/get_displayed_contents()
	RETURN_TYPE(/list)

	return holder.contents

/datum/storage/proc/show_to(mob/user)
	if(user.s_active != src)
		for(var/obj/item/I in holder)
			if(I.on_found(user))
				return
	user.s_active?.hide_from(user)

	if(isnull(ui))
		ui = new ui_type(src)
	ui.show_to(user)

/datum/storage/proc/hide_from(mob/user)
	ui?.hide_from(user)

/datum/storage/proc/open(mob/user)
	if(isnotnull(use_sound))
		playsound(holder.loc, use_sound, 50, 1, -5)

	ui?.update_layout()
	user.s_active?.close(user)
	show_to(user)

/datum/storage/proc/close(mob/user)
	hide_from(user)
	user.s_active = null

/datum/storage/proc/close_all()
	for(var/mob/M in ui?.get_viewers())
		close(M)
		. = TRUE

// Updates the window after something has been moved in or out, then refreshes whatever the user has open.
/datum/storage/proc/refresh_ui(mob/user)
	ui?.update_layout()
	user.s_active?.show_to(user)

//This proc return TRUE if the item can be picked up and FALSE if it can't.
//Set the stop_messages to stop it from printing messages
/datum/storage/proc/can_be_inserted(obj/item/W, stop_messages = FALSE)
	if(!istype(W))
		return //Not an item

	if(holder.loc == W)
		return FALSE //Means the item is already in the storage item
	if(length(holder.contents) >= storage_slots)
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[holder] is full, make some space."))
		return FALSE //Storage item is full

	if(length(can_hold))
		var/ok = FALSE
		for(var/A in can_hold)
			if(istype(W, A))
				ok = TRUE
				break
		if(!ok)
			if(!stop_messages)
				if(istype(W, /obj/item/hand_labeler))
					return FALSE
				to_chat(usr, SPAN_NOTICE("[holder] cannot hold [W]."))
			return FALSE

	for(var/A in cant_hold) //Check for specific items which this container can't hold.
		if(istype(W, A))
			if(!stop_messages)
				to_chat(usr, SPAN_NOTICE("[holder] cannot hold [W]."))
			return FALSE

	if(W.w_class > max_w_class)
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[W] is too big for this [holder]."))
		return FALSE

	var/sum_w_class = W.w_class
	for(var/obj/item/I in holder.contents)
		sum_w_class += I.w_class //Adds up the combined w_classes which will be in the storage item if the item is added to it.

	if(sum_w_class > max_combined_w_class)
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[holder] is full, make some space."))
		return FALSE

	if(isnotnull(W.storage) && !can_hold_storage_item(W))
		if(!stop_messages)
			to_chat(usr, SPAN_NOTICE("[holder] cannot hold [W] as it's a storage item of the same size."))
		return FALSE //To prevent the stacking of same sized storage items.

	return TRUE

// Returns TRUE if another storage item is small enough to fit in this, separately from the usual size limits.
/datum/storage/proc/can_hold_storage_item(obj/item/W)
	var/obj/item/holder_item = holder
	return !istype(holder_item) || W.w_class < holder_item.w_class

//This proc handles items being inserted. It does not perform any checks of whether an item can or can't be inserted. That's done by can_be_inserted()
//The stop_warning parameter will stop the insertion message from being displayed. It is intended for cases where you are inserting multiple items at once,
//such as when picking up all the items on a tile with one click.
/datum/storage/proc/handle_item_insertion(obj/item/W, prevent_warning = 0)
	if(!istype(W))
		return FALSE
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

		refresh_ui(usr)
	holder.update_icon()
	return TRUE

//Call this proc to handle the removal of an item from the storage item. The item will be moved to the atom sent as new_target
/datum/storage/proc/remove_from_storage(obj/item/W, atom/new_location)
	if(!istype(W))
		return FALSE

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
		refresh_ui(usr)
	if(isnotnull(W.maptext))
		W.maptext = ""
	W.on_exit_storage(src)
	holder.update_icon()
	return TRUE

// Returns TRUE if the user is able to empty this with the "Empty Contents" verb.
/datum/storage/proc/can_quick_empty(mob/user)
	return (ishuman(user) || holder.loc == user) && !user.stat && !user.restrained()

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

// BubbleWrap - A box can be folded up to make card
/datum/storage/proc/handle_attack_self(mob/user)
	//Clicking on itself will empty it, if it has the verb to do that.
	if(allow_quick_empty && user.get_active_hand() == holder)
		if(can_quick_empty(user))
			quick_empty(user)
		return

	// Otherwise we'll try to fold it.
	if(!ispath(foldable))
		return
	if(length(holder.contents))
		to_chat(user, SPAN_WARNING("You can't fold \the [holder] with items still inside!"))
		return

	var/found = FALSE
	// Close any open UI windows first
	for(var/mob/M in range(1, user))
		if(M.s_active == src)
			close(M)
		if(M == user)
			found = TRUE
	if(!found)	// User is too far away
		return
	// Now make the cardboard
	to_chat(user, SPAN_NOTICE("You fold \the [holder] flat."))
	new foldable(GET_TURF(holder))
	qdel(holder)
//BubbleWrap END

// This proc is called when you want to place an item into the storage.
// Returns TRUE if the interaction was handled, FALSE if not.
/datum/storage/proc/handle_attack_by(obj/item/I, mob/user)
	if(isrobot(user))
		to_chat(user, SPAN_INFO("You're a robot. No."))
		return I.would_hit(user) // Robots can't interact with storage items.

	if(!can_be_inserted(I))
		return I.would_hit(user)

	if(istype(I, /obj/item/tray))
		var/obj/item/tray/T = I
		if(T.calc_carry() > 0)
			if(prob(85))
				to_chat(user, SPAN_WARNING("The tray won't fit in [holder]."))
				return TRUE
			else
				I.forceMove(user.loc)
				if(user.s_active != src)
					user.client?.screen.Remove(I)
				I.dropped(user)
				to_chat(user, SPAN_WARNING("God damnit!"))

	I.add_fingerprint(user)
	handle_item_insertion(I)
	return TRUE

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
			if("r_hand", "mouth")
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

/datum/storage/proc/handle_hear_talk(mob/speaker, message, verbage, decl/language/speaking, alt_name, italics)
	for(var/obj/O in holder)
		O.hear_talk(speaker, message, verbage, speaking, alt_name, italics)

/*
 * Holder Verbs
 *
 * These are only given to items whose storage allows them.
 */
/obj/item/proc/toggle_gathering_mode()
	set category = null
	set name = "Switch Gathering Method"
	set src in usr

	if(loc != usr)
		return

	storage.collection_mode = !storage.collection_mode
	if(storage.collection_mode)
		to_chat(usr, SPAN_INFO("[src] now picks up all items in a tile at once."))
	else
		to_chat(usr, SPAN_INFO("[src] now picks up one item at a time."))

/obj/item/proc/empty_storage()
	set category = null
	set name = "Empty Contents"
	set src in usr

	if(storage.can_quick_empty(usr))
		storage.quick_empty(usr)