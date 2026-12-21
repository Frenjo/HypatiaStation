//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32
/obj/item/lockbox
	name = "lockbox"
	desc = "A locked box."
	icon = 'icons/obj/storage/lockbox.dmi'
	icon_state = "lockbox+l"
	item_state = "syringe_kit"
	w_class = WEIGHT_CLASS_BULKY
	storage_type = /datum/storage/lockbox
	req_access = list(ACCESS_ARMOURY)

	var/locked = 1
	var/broken = 0
	var/icon_locked = "lockbox+l"
	var/icon_closed = "lockbox"
	var/icon_broken = "lockbox+b"

/obj/item/lockbox/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(broken)
		return FALSE

	break_open()
	for(var/mob/O in viewers(user, 3))
		O.show_message("\blue The locker has been broken by [user] with an electromagnetic card!", 1, "You hear a faint electrical spark.", 2)
	return TRUE

/obj/item/lockbox/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id))
		if(broken)
			to_chat(user, SPAN_WARNING("It appears to be broken."))
		else if(allowed(user))
			locked = !locked
			icon_state = locked ? icon_locked : icon_closed
			update_icon()
			to_chat(user, SPAN_WARNING("You [locked ? "lock" : "unlock"] \the [src]!"))
		else
			FEEDBACK_ACCESS_DENIED(user)
			if(!locked) // It can still be put inside.
				return ..()
		return TRUE

	if(istype(I, /obj/item/melee/energy/blade) && !broken)
		break_open()
		make_sparks(5, FALSE, loc)
		playsound(src, 'sound/weapons/melee/blade1.ogg', 50, 1)
		playsound(src, "sparks", 50, 1)
		for(var/mob/O in viewers(user, 3))
			O.show_message("\blue The locker has been sliced open by [user] with an energy blade!", 1, "\red You hear metal being sliced and sparks flying.", 2)
		return TRUE

	if(locked)
		if(!pick_up_with(I, user)) // Bags can still pick this up while it's locked.
			to_chat(user, SPAN_WARNING("It's locked!"))
		return TRUE

	return ..()

/obj/item/lockbox/proc/break_open()
	broken = 1
	locked = 0
	desc = "It appears to be broken."
	icon_state = icon_broken
	update_icon()

// Mindshield implants
/obj/item/lockbox/mindshield
	name = "lockbox of mindshield implants"
	req_access = list(ACCESS_SECURITY)

/obj/item/lockbox/mindshield/New()
	. = ..()
	new /obj/item/implantcase/mindshield(src)
	new /obj/item/implantcase/mindshield(src)
	new /obj/item/implantcase/mindshield(src)
	new /obj/item/implanter/mindshield(src)

// Loyalty implants
/obj/item/lockbox/loyalty
	name = "lockbox of loyalty implants"
	req_access = list(ACCESS_SECURITY)

/obj/item/lockbox/loyalty/New()
	. = ..()
	new /obj/item/implantcase/loyalty(src)
	new /obj/item/implantcase/loyalty(src)
	new /obj/item/implantcase/loyalty(src)
	new /obj/item/implanter/loyalty(src)

// Clusterbangs
/obj/item/lockbox/clusterbang
	name = "lockbox of clusterbangs"
	desc = "You have a bad feeling about opening this."
	req_access = list(ACCESS_SECURITY)

/obj/item/lockbox/clusterbang/New()
	. = ..()
	new /obj/item/grenade/flashbang/clusterbang(src)