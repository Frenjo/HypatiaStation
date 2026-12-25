/mob/living/carbon/human/verb/quick_equip()
	set name = "quick-equip"
	set hidden = 1

	var/obj/item/I = get_active_hand()
	if(!I)
		to_chat(src, SPAN_NOTICE("You are not holding anything to equip."))
		return
	if(equip_to_appropriate_slot(I))
		if(hand)
			update_inv_l_hand(0)
		else
			update_inv_r_hand(0)
	else
		to_chat(src, SPAN_WARNING("You are unable to equip that."))

/mob/living/carbon/human/proc/equip_in_one_of_slots(obj/item/W, list/slots, del_on_fail = 1)
	for(var/slot in slots)
		if(equip_to_slot_if_possible(W, slots[slot], del_on_fail = 0))
			return slot
	if(del_on_fail)
		qdel(W)
	return null


/mob/living/carbon/human/proc/has_organ(name)
	var/obj/item/organ/external/O = organs_by_name[name]

	return (O && !(O.status & ORGAN_DESTROYED))

/mob/living/carbon/human/has_limbs_for_slot(slot)
	var/decl/inventory_slot/inventory_slot = GET_DECL_INSTANCE(slot)
	for(var/limb in inventory_slot.required_limbs)
		if(!has_organ(limb))
			return FALSE
	return TRUE

/mob/living/carbon/human/get_inventory_slots()
	var/static/list/slots = list(
		SLOT_ID_BACK,
		SLOT_ID_BELT,
		SLOT_ID_L_EAR,
		SLOT_ID_R_EAR,
		SLOT_ID_GLASSES,
		SLOT_ID_GLOVES,
		SLOT_ID_HEAD,
		SLOT_ID_SHOES,
		SLOT_ID_ID_STORE,
		SLOT_ID_WEAR_MASK,
		SLOT_ID_WEAR_SUIT,
		SLOT_ID_SUIT_STORE,
		SLOT_ID_WEAR_UNIFORM,
		SLOT_ID_L_POCKET,
		SLOT_ID_R_POCKET,
		SLOT_ID_L_HAND,
		SLOT_ID_R_HAND,
		SLOT_ID_IN_BACKPACK,
		SLOT_ID_HANDCUFFED,
		SLOT_ID_LEGCUFFED
	)
	return slots

// Our species decides what we can wear, but our hands can always be used.
/mob/living/carbon/human/can_use_slot(slot)
	if(!..())
		return FALSE
	switch(slot)
		if(SLOT_ID_L_HAND, SLOT_ID_R_HAND, SLOT_ID_HANDCUFFED, SLOT_ID_LEGCUFFED)
			return TRUE
	return isnull(species.wearable_slots) || (slot in species.wearable_slots)

// Drops everything that our species can't wear.
/mob/living/carbon/human/proc/drop_unwearable_items()
	var/has_shrunk = is_lesser_form() // Most clothes are far too big for us now.
	for(var/slot in GLOBL.slot_equipment_priority)
		var/obj/item/worn = get_item_by_slot(slot)
		if(isnotnull(worn) && (!can_use_slot(slot) || has_shrunk && !worn.fits_species(species)))
			drop_from_inventory(worn)

// Returns TRUE if we have something to attach an ID, a belt and the contents of our pockets to.
/mob/living/carbon/human/proc/has_uniform_slots()
	return isnotnull(wear_uniform) || has_trait(/decl/trait/no_uniform_needed)

// Drops everything that needs a uniform to be attached to.
/mob/living/carbon/human/proc/drop_uniform_slots()
	for(var/slot in get_inventory_slots())
		var/decl/inventory_slot/inventory_slot = GET_DECL_INSTANCE(slot)
		if(inventory_slot.needs_uniform)
			drop_from_inventory(inventory_slot.get_item(src))