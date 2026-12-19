/*
 * Backpacks
 *
 * Also used by satchels.
 */
/datum/storage/backpack
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 21

/datum/storage/backpack/santa_bag
	storage_slots = 20
	max_combined_w_class = 400 // can store a ton of shit!

/datum/storage/backpack/holding
	max_w_class = WEIGHT_CLASS_BULKY
	max_combined_w_class = 28

// Can hold backpacks. Putting one inside of another is handled by the bag itself.
/datum/storage/backpack/holding/can_hold_storage_item(obj/item/W)
	return TRUE