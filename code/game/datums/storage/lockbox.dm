/*
 * Lockbox
 */
/datum/storage/lockbox
	max_w_class = WEIGHT_CLASS_NORMAL
	storage_slots = 4

/datum/storage/lockbox/show_to(mob/user)
	var/obj/item/storage/lockbox/lockbox = holder
	if(lockbox.locked)
		to_chat(user, SPAN_WARNING("It's locked!"))
	else
		..()

/datum/storage/lockbox/vials
	can_hold = list(/obj/item/reagent_holder/glass/beaker/vial)
	storage_slots = 6