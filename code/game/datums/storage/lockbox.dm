/*
 * Lockbox
 */
/datum/storage/lockbox/show_to(mob/user)
	var/obj/item/storage/lockbox/lockbox = holder
	if(lockbox.locked)
		to_chat(user, SPAN_WARNING("It's locked!"))
	else
		..()