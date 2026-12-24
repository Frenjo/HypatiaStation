//These procs handle putting s tuff in your hand. It's probably best to use these rather than setting l_hand = ...etc
//as they handle all relevant stuff like adding it to the player's screen and updating their overlays.

// Returns the thing in our active hand.
/mob/proc/get_active_hand()
	return hand ? l_hand : r_hand

/mob/living/silicon/get_active_hand()
	return null

/mob/living/silicon/robot/get_active_hand()
	return module_active

// Returns the thing in our inactive hand.
/mob/proc/get_inactive_hand()
	return hand ? r_hand : l_hand

// Returns a list of the SLOT_ID_* slots that this kind of mob has.
// The same list is shared by all of them, so it shouldn't be changed.
/mob/proc/get_inventory_slots()
	var/static/list/slots = list()
	return slots

// Returns the item in an inventory slot, which is one of the SLOT_ID_* defines.
/mob/proc/get_item_by_slot(slot)
	RETURN_TYPE(/obj/item)

	if(!(slot in get_inventory_slots()))
		return null
	var/decl/inventory_slot/inventory_slot = GET_DECL_INSTANCE(slot)
	return inventory_slot.get_item(src)

// Returns TRUE if we're the right shape to use an inventory slot, whether or not there's already something in it.
/mob/proc/can_use_slot(slot)
	return (slot in get_inventory_slots())

// Returns TRUE if we aren't missing any of the limbs that an inventory slot needs.
/mob/proc/has_limbs_for_slot(slot)
	return TRUE

// Puts the item into your l_hand if possible and calls all necessary triggers/updates.
// Returns TRUE on success.
/mob/proc/put_in_l_hand(obj/item/W)
	if(lying)
		return FALSE
	if(!istype(W))
		return FALSE
	if(isnotnull(l_hand))
		return FALSE

	l_hand = W
//	l_hand.screen_loc = ui_lhand
	W.equipped(src, SLOT_ID_L_HAND)
	client?.screen |= W
	if(pulling == W)
		stop_pulling()
	update_inv_l_hand()
	return TRUE

// Puts the item into your r_hand if possible and calls all necessary triggers/updates.
// Returns TRUE on success.
/mob/proc/put_in_r_hand(obj/item/W)
	if(lying)
		return FALSE
	if(!istype(W))
		return FALSE
	if(isnotnull(r_hand))
		return FALSE

	r_hand = W
//	r_hand.screen_loc = ui_rhand
	W.equipped(src, SLOT_ID_R_HAND)
	client?.screen |= W
	if(pulling == W)
		stop_pulling()
	update_inv_r_hand()
	return TRUE

// Puts the item into our active hand if possible.
// Returns TRUE on success.
/mob/proc/put_in_active_hand(obj/item/W)
	return hand ? put_in_l_hand(W) : put_in_r_hand(W)

// Puts the item into our inactive hand if possible.
// Returns TRUE on success.
/mob/proc/put_in_inactive_hand(obj/item/W)
	return hand ? put_in_r_hand(W) : put_in_l_hand(W)

// Puts the item our active hand if possible. Failing that it tries our inactive hand. Returns TRUE on success.
// If both fail it drops it on the floor and returns FALSE.
// This is probably the main one you need to know :)
/mob/proc/put_in_hands(obj/item/W)
	if(isnull(W))
		return FALSE

	if(put_in_active_hand(W))
		update_inv_l_hand()
		update_inv_r_hand()
		return TRUE
	else if(put_in_inactive_hand(W))
		update_inv_l_hand()
		update_inv_r_hand()
		return TRUE
	else
		W.forceMove(GET_TURF(src))
		W.reset_plane_and_layer()
		W.dropped()
		return FALSE

/mob/proc/drop_item_v()		//this is dumb.
	if(stat == CONSCIOUS && isturf(loc))
		return drop_item()
	return FALSE

/mob/proc/drop_from_inventory(obj/item/W)
	if(isnotnull(W))
		client?.screen -= W
		var/already_dropped = u_equip(W) // Humans drop the item as a part of this.
		if(!(W && W.loc))
			return TRUE // self destroying objects (tk, grabs)
		W.reset_plane_and_layer()
		W.forceMove(loc)

		var/turf/T = GET_TURF(src)
		if(isturf(T))
			T.Entered(W)

		if(!already_dropped)
			W.dropped(src)
		update_icons()
		return TRUE
	return FALSE

// Drops the item in our left hand.
/mob/proc/drop_l_hand(atom/target)
	if(isnull(l_hand))
		return FALSE

	client?.screen.Remove(l_hand)
	l_hand.reset_plane_and_layer()

	l_hand.forceMove(isnotnull(target) ? target.loc : loc)

	var/turf/T = GET_TURF(target)
	T?.Entered(l_hand)

	l_hand.dropped(src)
	l_hand = null
	update_inv_l_hand()
	return TRUE

// Drops the item in our right hand.
/mob/proc/drop_r_hand(atom/target)
	if(isnull(r_hand))
		return FALSE

	client?.screen.Remove(r_hand)
	r_hand.reset_plane_and_layer()

	r_hand.forceMove(isnotnull(target) ? target.loc : loc)

	var/turf/T = GET_TURF(target)
	T?.Entered(r_hand)

	r_hand.dropped(src)
	r_hand = null
	update_inv_r_hand()
	return TRUE

// Drops the item in our active hand.
/mob/proc/drop_item(atom/target)
	return hand ? drop_l_hand(target) : drop_r_hand(target)

//TODO: phase out this proc
/mob/proc/before_take_item(obj/item/W)	//TODO: what is this?
	W.forceMove(null)
	W.reset_plane_and_layer()
	u_equip(W)
	update_icons()

/mob/proc/u_equip(obj/W)
	if(W == r_hand)
		r_hand = null
		update_inv_r_hand(0)
	else if(W == l_hand)
		l_hand = null
		update_inv_l_hand(0)
	else if(W == back)
		back = null
		update_inv_back(0)
	else if(W == wear_mask)
		wear_mask = null
		update_inv_wear_mask(0)

// Attempts to remove an object on a mob.
// Will not move it to another area or such, just removes from the mob.
/mob/proc/remove_from_mob(obj/O)
	u_equip(O)
	client?.screen -= O
	O.reset_plane_and_layer()
	O.screen_loc = null
	return TRUE

// Returns a list of everything that we're wearing or holding.
// This leaves out anything that's only being carried, such as in our pockets, unless include_carried is TRUE.
/mob/proc/get_equipped_items(include_carried = FALSE)
	. = list()
	for(var/slot in get_inventory_slots())
		var/decl/inventory_slot/inventory_slot = GET_DECL_INSTANCE(slot)
		if(!include_carried && !inventory_slot.counts_as_equipped)
			continue
		var/obj/item/worn = inventory_slot.get_item(src)
		if(isnotnull(worn))
			. += worn

/mob/living/carbon/human/proc/equip_outfit(decl/outfit_path)
	var/decl/hierarchy/outfit/outfit = GET_DECL_INSTANCE(outfit_path)
	if(isnull(outfit))
		return FALSE

	return outfit.equip(src)

/mob/proc/delete_inventory()
	for(var/entry in get_equipped_items(include_carried = TRUE))
		drop_from_inventory(entry)
		qdel(entry)