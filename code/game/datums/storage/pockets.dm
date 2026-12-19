/*
 * Pockets
 */
/datum/storage/pockets
	storage_slots = 2	//two slots
	max_w_class = WEIGHT_CLASS_SMALL	//fit only pocket sized items
	max_combined_w_class = 4

/datum/storage/pockets/can_hold_storage_item(obj/item/W)
	return TRUE

/*
 * Webbing
 */
/datum/storage/pockets/webbing
	storage_slots = 3
	max_combined_w_class = 14

/datum/storage/pockets/webbing/get_worn_item()
	var/obj/item/clothing/tie/webbing = holder
	return isnotnull(webbing.has_suit) ? webbing.has_suit : holder

/datum/storage/pockets/webbing/vest
	storage_slots = 5

/datum/storage/pockets/webbing/knife_harness
	storage_slots = 2
	max_combined_w_class = 4
	can_hold = list(
		/obj/item/hatchet/soghunknife,
		/obj/item/kitchen/utensil/knife,
		/obj/item/kitchen/utensil/pknife,
		/obj/item/kitchenknife,
		/obj/item/kitchenknife/ritual
	)