/*
 * Fancy
 *
 * For boxes which show how many items are left inside.
 */
/datum/storage/fancy/remove_from_storage(obj/item/W, atom/new_location)
	if(!istype(W))
		return 0

	var/obj/item/storage/fancy/box = holder
	box.update_icon(1)
	return ..()

/datum/storage/fancy/donut_box
	storage_slots = 6
	can_hold = list(/obj/item/reagent_holder/food/snacks/donut)

/datum/storage/fancy/egg_box
	storage_slots = 12
	can_hold = list(/obj/item/reagent_holder/food/snacks/egg)

/datum/storage/fancy/candle_box
	storage_slots = 5

/datum/storage/fancy/crayons
	storage_slots = 6
	can_hold = list(/obj/item/toy/crayon)

/datum/storage/fancy/vials
	storage_slots = 6
	can_hold = list(/obj/item/reagent_holder/glass/beaker/vial)

/datum/storage/fancy/cigarettes
	storage_slots = 6
	can_hold = list(/obj/item/clothing/mask/cigarette)

// Cigarettes soak up their share of any chemicals injected into the packet.
/datum/storage/fancy/cigarettes/remove_from_storage(obj/item/W, atom/new_location)
	var/obj/item/clothing/mask/cigarette/C = W
	if(!istype(C))
		return // what
	holder.reagents.trans_to(C, (holder.reagents.total_volume / length(holder.contents)))
	..()