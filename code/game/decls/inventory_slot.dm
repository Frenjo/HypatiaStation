/*
 * Inventory Slots
 *
 * These are the places that something can be worn or held in, and what the SLOT_ID_* defines stand for.
 * Each one says which variable holds the item, what fits there and what gets redrawn when it's filled.
 *
 * Each kind of mob lists the slots that it has in get_inventory_slots().
 */
/decl/inventory_slot
	// An item needs to have this SLOT_* flag in its slot_flags to fit, if it's set.
	var/required_flag = null
	// An item needs to be this type to fit, if it's set.
	var/required_type = null
	// Humans can't use this without all of these limbs.
	var/list/required_limbs = null
	// Whether this needs something to be attached to, see has_uniform_slots().
	var/needs_uniform = FALSE
	// Whether get_equipped_items() includes whatever's here. This is FALSE for places which only carry things.
	var/counts_as_equipped = TRUE
	// What this gets called when somebody else is taking things from it, such as "trying to take off the hat from their head".
	// Other people can't reach it if this isn't set.
	var/strip_place = null
	// Whether other people find whatever's in our pockets when they take things from here.
	var/strip_searches_pockets = FALSE

// Returns whatever's in this slot, or null if it's empty.
/decl/inventory_slot/proc/get_item(mob/wearer)
	RETURN_TYPE(/obj/item)

	return null

// Changes which item is in this slot without doing anything else, use equip_to_slot() instead.
/decl/inventory_slot/proc/set_item(mob/wearer, obj/item/item)
	return

/decl/inventory_slot/proc/redraw(mob/wearer, redraw_mob = TRUE)
	return

// Returns TRUE if the item could go in this slot at the moment.
/decl/inventory_slot/proc/can_equip(obj/item/item, mob/living/carbon/wearer, disable_warning = FALSE)
	if(isnotnull(get_item(wearer)))
		return FALSE
	if(!wearer.has_limbs_for_slot(type))
		return FALSE
	if(needs_uniform)
		var/mob/living/carbon/human/human_wearer = wearer
		if(!human_wearer.has_uniform_slots())
			if(!disable_warning)
				to_chat(wearer, SPAN_WARNING("You need a jumpsuit before you can attach this [item.name]."))
			return FALSE
	return fits(item, wearer, disable_warning)

// Returns TRUE if the item is the right kind of thing to go in this slot.
/decl/inventory_slot/proc/fits(obj/item/item, mob/living/carbon/wearer, disable_warning = FALSE)
	if(isnotnull(required_type) && !istype(item, required_type))
		return FALSE
	return isnull(required_flag) || (item.slot_flags & required_flag)

// Puts the item in this slot. This doesn't check anything, use equip_to_slot() or equip_to_slot_if_possible() instead.
/decl/inventory_slot/proc/equip(obj/item/item, mob/living/carbon/wearer, redraw_mob = TRUE)
	set_item(wearer, item)
	on_filled(item, wearer, redraw_mob)
	item.equipped(wearer, type)
	redraw(wearer, redraw_mob)

// Takes the item out of this slot. This doesn't move it anywhere, use drop_from_inventory() instead.
/decl/inventory_slot/proc/empty(obj/item/item, mob/wearer, redraw_mob = TRUE)
	set_item(wearer, null)
	on_emptied(item, wearer, redraw_mob)
	redraw(wearer, redraw_mob)

// Called when something's just been put here, for anything else that it changes.
/decl/inventory_slot/proc/on_filled(obj/item/item, mob/living/carbon/wearer, redraw_mob = TRUE)
	return

// Called when something's just been taken out of here, for anything else that it changes.
/decl/inventory_slot/proc/on_emptied(obj/item/item, mob/wearer, redraw_mob = TRUE)
	return

// Returns what this gets called when somebody else is taking things from it.
/decl/inventory_slot/proc/get_strip_place(mob/living/carbon/wearer)
	return strip_place

// Returns what everybody sees when somebody else starts to take the item off.
/decl/inventory_slot/proc/get_strip_message(obj/item/item, mob/living/carbon/wearer, mob/living/user)
	return "[user] is trying to take off \the [item] from [wearer]'s [get_strip_place(wearer)]!"

// Sets the type of mob that has a slot (without a / at the start), which of its variables holds the item and which of its procs redraws it.
#define INVENTORY_SLOT(SLOT, MOB_TYPE, VARIABLE, REDRAW_PROC) \
/decl/inventory_slot/SLOT/get_item(MOB_TYPE/wearer) { \
	return wearer.VARIABLE; \
} \
/decl/inventory_slot/SLOT/set_item(MOB_TYPE/wearer, obj/item/item) { \
	wearer.VARIABLE = item; \
} \
/decl/inventory_slot/SLOT/redraw(MOB_TYPE/wearer, redraw_mob = TRUE) { \
	wearer.REDRAW_PROC(redraw_mob); \
}

/*
 * Hands
 */
/decl/inventory_slot/hand/get_strip_message(obj/item/item, mob/living/carbon/wearer, mob/living/user)
	return "[user] is trying to take \the [item] out of [wearer]'s [get_strip_place(wearer)]!"

INVENTORY_SLOT(hand/left, mob, l_hand, update_inv_l_hand)
/decl/inventory_slot/hand/left
	required_limbs = list("l_hand")
	strip_place = "left hand"

INVENTORY_SLOT(hand/right, mob, r_hand, update_inv_r_hand)
/decl/inventory_slot/hand/right
	required_limbs = list("r_hand")
	strip_place = "right hand"

/decl/inventory_slot/hand/right/get_strip_place(mob/living/carbon/wearer)
	return isprimitive(wearer) ? "mouth" : ..()

INVENTORY_SLOT(gloves, mob/living/carbon/human, gloves, update_inv_gloves)
/decl/inventory_slot/gloves
	required_flag = SLOT_GLOVES
	required_limbs = list("l_hand", "r_hand")
	strip_place = "hands"

/*
 * Head
 */
INVENTORY_SLOT(mask, mob/living, wear_mask, update_inv_wear_mask)
/decl/inventory_slot/mask
	required_flag = SLOT_MASK
	required_limbs = list("head")
	strip_place = "head"

/decl/inventory_slot/mask/on_filled(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(ishuman(wearer) && HAS_INV_FLAGS(item, (INV_FLAG_BLOCK_HAIR | INV_FLAG_BLOCK_HEAD_HAIR)))
		wearer.update_hair(redraw_mob)
		wearer.update_inv_ears(0)

/decl/inventory_slot/mask/on_emptied(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(!ishuman(wearer))
		return
	if(HAS_INV_FLAGS(item, (INV_FLAG_BLOCK_HAIR | INV_FLAG_BLOCK_HEAD_HAIR)))
		wearer.update_hair(redraw_mob)
		wearer.update_inv_ears(0)
	if(isnotnull(wearer.internal))
		wearer.internal = null
		wearer.update_internals_icon()

INVENTORY_SLOT(head, mob/living/carbon, head, update_inv_head)
/decl/inventory_slot/head
	required_flag = SLOT_HEAD
	required_limbs = list("head")
	strip_place = "head"

/decl/inventory_slot/head/on_filled(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(!ishuman(wearer))
		return
	if(HAS_INV_FLAGS(item, (INV_FLAG_BLOCK_HAIR | INV_FLAG_BLOCK_HEAD_HAIR | INV_FLAG_HIDE_MASK)))
		wearer.update_hair(redraw_mob)
		wearer.update_inv_ears(0)
		wearer.update_inv_wear_mask(0)
	if(istype(item, /obj/item/clothing/head/kitty))
		item.update_icon(wearer)

/decl/inventory_slot/head/on_emptied(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(ishuman(wearer) && HAS_INV_FLAGS(item, (INV_FLAG_BLOCK_HAIR | INV_FLAG_BLOCK_HEAD_HAIR | INV_FLAG_HIDE_MASK)))
		wearer.update_hair(redraw_mob)
		wearer.update_inv_ears(0)
		wearer.update_inv_wear_mask(0)

INVENTORY_SLOT(glasses, mob/living/carbon/human, glasses, update_inv_glasses)
/decl/inventory_slot/glasses
	required_flag = SLOT_EYES
	required_limbs = list("head")
	strip_place = "eyes"

/decl/inventory_slot/ear
	required_flag = SLOT_EARS
	required_limbs = list("head")

/decl/inventory_slot/ear/fits(obj/item/item, mob/living/carbon/human/wearer, disable_warning = FALSE)
	if((item.slot_flags & SLOT_TWOEARS) && (isnotnull(wearer.l_ear) || isnotnull(wearer.r_ear)))
		return FALSE
	return item.w_class < WEIGHT_CLASS_SMALL || ..()

// Anything that covers both ears gets a stand-in to fill up the other one.
/decl/inventory_slot/ear/on_filled(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(!(item.slot_flags & SLOT_TWOEARS))
		return
	var/obj/item/clothing/ears/offear/other_ear = new(item)
	other_ear.forceMove(wearer)
	if(wearer.l_ear == item)
		wearer.r_ear = other_ear
	else
		wearer.l_ear = other_ear
	other_ear.layer_to_hud()

// Taking off either half of something that covers both ears takes off the whole thing.
/decl/inventory_slot/ear/on_emptied(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(!(item.slot_flags & SLOT_TWOEARS))
		return
	var/obj/item/other_ear = wearer.l_ear || wearer.r_ear
	if(istype(other_ear, /obj/item/clothing/ears/offear))
		qdel(other_ear)
	else
		wearer.drop_from_inventory(other_ear)

INVENTORY_SLOT(ear/left, mob/living/carbon/human, l_ear, update_inv_ears)
/decl/inventory_slot/ear/left
	strip_place = "left ear"

INVENTORY_SLOT(ear/right, mob/living/carbon/human, r_ear, update_inv_ears)
/decl/inventory_slot/ear/right
	strip_place = "right ear"

/*
 * Uniform
 */
INVENTORY_SLOT(uniform, mob/living/carbon/human, wear_uniform, update_inv_wear_uniform)
/decl/inventory_slot/uniform
	required_flag = SLOT_ICLOTHING
	required_limbs = list("chest")
	strip_place = "body"
	strip_searches_pockets = TRUE

/decl/inventory_slot/uniform/on_emptied(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	if(!wearer.has_uniform_slots())
		wearer.drop_uniform_slots()

INVENTORY_SLOT(id, mob/living/carbon/human, id_store, update_inv_id_store)
/decl/inventory_slot/id
	required_flag = SLOT_ID
	needs_uniform = TRUE
	strip_place = "uniform"

INVENTORY_SLOT(belt, mob/living/carbon/human, belt, update_inv_belt)
/decl/inventory_slot/belt
	required_flag = SLOT_BELT
	required_limbs = list("chest")
	needs_uniform = TRUE
	strip_place = "belt"

/decl/inventory_slot/pocket
	required_limbs = list("chest")
	needs_uniform = TRUE
	counts_as_equipped = FALSE

/decl/inventory_slot/pocket/fits(obj/item/item, mob/living/carbon/wearer, disable_warning = FALSE)
	if(item.slot_flags & SLOT_DENYPOCKET)
		return FALSE
	return item.w_class <= WEIGHT_CLASS_SMALL || (item.slot_flags & SLOT_POCKET)

INVENTORY_SLOT(pocket/left, mob/living/carbon/human, l_pocket, update_inv_pockets)
INVENTORY_SLOT(pocket/right, mob/living/carbon/human, r_pocket, update_inv_pockets)

/*
 * Suit
 */
INVENTORY_SLOT(suit, mob/living/carbon/human, wear_suit, update_inv_wear_suit)
/decl/inventory_slot/suit
	required_flag = SLOT_OCLOTHING
	required_limbs = list("chest")
	strip_place = "body"

/decl/inventory_slot/suit/on_filled(obj/item/item, mob/living/carbon/wearer, redraw_mob = TRUE)
	if(HAS_INV_FLAGS(item, INV_FLAG_HIDE_SHOES))
		wearer.update_inv_shoes(0)

/decl/inventory_slot/suit/on_emptied(obj/item/item, mob/living/carbon/human/wearer, redraw_mob = TRUE)
	wearer.drop_from_inventory(wearer.suit_store)
	if(HAS_INV_FLAGS(item, INV_FLAG_HIDE_SHOES))
		wearer.update_inv_shoes(0)

INVENTORY_SLOT(suit_storage, mob/living/carbon/human, suit_store, update_inv_suit_store)
/decl/inventory_slot/suit_storage
	required_limbs = list("chest")
	counts_as_equipped = FALSE
	strip_place = "suit"

/decl/inventory_slot/suit_storage/fits(obj/item/item, mob/living/carbon/human/wearer, disable_warning = FALSE)
	if(isnull(wearer.wear_suit))
		if(!disable_warning)
			to_chat(wearer, SPAN_WARNING("You need a suit before you can attach this [item.name]."))
		return FALSE
	if(!wearer.wear_suit.can_store)
		if(!disable_warning)
			to_chat(usr, "You somehow have a suit with no defined allowed items for suit storage, stop that.")
		return FALSE
	return istype(item, /obj/item/pda) || istype(item, /obj/item/pen) || is_type_in_list(item, wearer.wear_suit.can_store)

/*
 * Other
 */
INVENTORY_SLOT(shoes, mob/living/carbon/human, shoes, update_inv_shoes)
/decl/inventory_slot/shoes
	required_flag = SLOT_FEET
	required_limbs = list("l_foot", "r_foot")
	strip_place = "feet"

INVENTORY_SLOT(back, mob/living, back, update_inv_back)
/decl/inventory_slot/back
	required_flag = SLOT_BACK
	required_limbs = list("chest")
	strip_place = "back"

// This isn't really a slot, it puts things straight into whatever bag is on our back.
/decl/inventory_slot/in_backpack
	counts_as_equipped = FALSE

/decl/inventory_slot/in_backpack/fits(obj/item/item, mob/living/carbon/wearer, disable_warning = FALSE)
	var/obj/item/bag = wearer.back
	if(!istype(bag, /obj/item/backpack) && !istype(bag, /obj/item/satchel))
		return FALSE
	return length(bag.contents) < bag.storage.storage_slots && item.w_class <= bag.storage.max_w_class

/decl/inventory_slot/in_backpack/equip(obj/item/item, mob/living/carbon/wearer, redraw_mob = TRUE)
	item.forceMove(wearer.back)
	item.layer_to_hud()

/*
 * Restraints
 */
INVENTORY_SLOT(handcuffs, mob/living/carbon, handcuffed, update_inv_handcuffed)
/decl/inventory_slot/handcuffs
	required_type = /obj/item/handcuffs
	required_limbs = list("l_hand", "r_hand")
	counts_as_equipped = FALSE
	strip_place = "wrists"

/decl/inventory_slot/handcuffs/get_strip_message(obj/item/item, mob/living/carbon/wearer, mob/living/user)
	return "[user] is trying to unhandcuff [wearer]!"

INVENTORY_SLOT(legcuffs, mob/living/carbon, legcuffed, update_inv_legcuffed)
/decl/inventory_slot/legcuffs
	required_type = /obj/item/legcuffs
	required_limbs = list("l_leg", "r_leg")
	counts_as_equipped = FALSE
	strip_place = "ankles"

/decl/inventory_slot/legcuffs/get_strip_message(obj/item/item, mob/living/carbon/wearer, mob/living/user)
	return "[user] is trying to unlegcuff [wearer]!"

#undef INVENTORY_SLOT