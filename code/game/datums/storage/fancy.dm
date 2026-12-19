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

// Cigarettes soak up their share of any chemicals injected into the packet.
/datum/storage/fancy/cigarettes/remove_from_storage(obj/item/W, atom/new_location)
	var/obj/item/clothing/mask/cigarette/C = W
	if(!istype(C))
		return // what
	holder.reagents.trans_to(C, (holder.reagents.total_volume / length(holder.contents)))
	..()