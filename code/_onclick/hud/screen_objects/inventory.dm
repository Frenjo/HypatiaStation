/atom/movable/screen/inventory
	var/slot_id	//The indentifier for the slot. It has nothing to do with ID cards.

/atom/movable/screen/inventory/Click()
	// At this point in client Click() code we have passed the 1/10 sec check and little else
	// We don't even know if it's a middle click
	if(world.time <= usr.next_move)
		return TRUE
	if(usr.stat || usr.is_paralysed() || usr.is_stunned() || usr.is_weakened())
		return TRUE
	if(ismecha(usr.loc)) // stops inventory actions in a mech
		return TRUE
	switch(name)
		if("r_hand")
			if(iscarbon(usr))
				var/mob/living/carbon/C = usr
				C.activate_hand("r")
				usr.next_move = world.time + 2
		if("l_hand")
			if(iscarbon(usr))
				var/mob/living/carbon/C = usr
				C.activate_hand("l")
				usr.next_move = world.time + 2
		else
			if(usr.attack_ui(slot_id))
				usr.update_inv_l_hand(0)
				usr.update_inv_r_hand(0)
				usr.next_move = world.time + 6
	return TRUE

/atom/movable/screen/inventory/right_hand
	name = "r_hand"
	icon_state = "hand_inactive"
	dir = WEST
	screen_loc = UI_RHAND
	slot_id = SLOT_ID_R_HAND

/atom/movable/screen/inventory/left_hand
	name = "l_hand"
	icon_state = "hand_inactive"
	dir = EAST
	screen_loc = UI_LHAND
	slot_id = SLOT_ID_L_HAND

/atom/movable/screen/inventory/mouth
	name = "mouth"
	icon_state = "mouth"
	screen_loc = UI_NYMPH_MOUTH
	slot_id = SLOT_ID_R_HAND

/atom/movable/screen/inventory/mouth/Click()
	return TRUE // There's nothing to swap to.

// The little button in the bottom left corner which hides the pop-up inventory slots.
/atom/movable/screen/inventory_toggle
	name = "inventory toggle"
	icon_state = "other"
	screen_loc = UI_INVENTORY_TOGGLE

/atom/movable/screen/inventory_toggle/Click(location, control, params)
	if(isnull(usr))
		return FALSE
	if(!ishuman(usr))
		return FALSE
	var/mob/living/carbon/human/user = usr
	var/datum/hud/human/hud_used = user.hud_used

	hud_used.inventory_shown = !hud_used.inventory_shown
	if(hud_used.inventory_shown)
		user.client.screen.Add(hud_used.other)
	else
		user.client.screen.Remove(hud_used.other)

	hud_used.update_inventory()
	return TRUE

/*
 * Grabs
 */
/atom/movable/screen/grab
	name = "grab"

/atom/movable/screen/grab/Click()
	var/obj/item/grab/G = master
	G.s_click(src)
	return TRUE

/atom/movable/screen/grab/attack_hand()
	return

/*
 * Storage
 */
/atom/movable/screen/storage
	name = "storage"

/atom/movable/screen/storage/Click()
	if(world.time <= usr.next_move)
		return TRUE
	if(usr.stat || usr.is_paralysed() || usr.is_stunned() || usr.is_weakened())
		return TRUE
	if(ismecha(usr.loc)) // stops inventory actions in a mech
		return TRUE
	if(isnotnull(master))
		var/obj/item/I = usr.get_active_hand()
		if(isnotnull(I))
			I.handle_attack(master, usr)
			usr.next_move = world.time + 2
	return TRUE

/atom/movable/screen/close
	name = "close"

/atom/movable/screen/close/Click()
	var/obj/O = master
	if(istype(O))
		O.storage?.close(usr)
	return TRUE