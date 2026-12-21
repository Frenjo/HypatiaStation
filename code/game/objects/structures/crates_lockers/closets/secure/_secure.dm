/obj/structure/closet/secure
	name = "secure locker"
	desc = "It's an immobile card-locked storage unit."
	icon = 'icons/obj/closets/closet.dmi'
	icon_state = "secure1"
	density = TRUE
	opened = 0

	icon_closed = "secure"
	icon_opened = "secureopen"

	wall_mounted = FALSE //never solid (You can always pass over it)
	health = 200

	var/locked = 1
	var/broken = 0
	var/large = 1

	var/icon_locked = "secure1"
	var/icon_broken = "securebroken"
	var/icon_off = "secureoff"

/obj/structure/closet/secure/can_open()
	if(src.locked)
		return FALSE
	return ..()

/obj/structure/closet/secure/close()
	if(..())
		if(broken)
			icon_state = src.icon_off
		return TRUE
	else
		return FALSE

/obj/structure/closet/secure/emp_act(severity)
	for(var/obj/O in src)
		O.emp_act(severity)
	if(!broken)
		if(prob(50 / severity))
			src.locked = !src.locked
			src.update_icon()
		if(prob(20 / severity) && !opened)
			if(!locked)
				open()
			else
				src.req_access = list()
				src.req_access.Add(pick(get_all_station_access()))
	..()

/obj/structure/closet/secure/can_weld()
	return !opened // These can't be cut apart.

/obj/structure/closet/secure/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(opened || broken)
		return FALSE

	break_lock()
	for(var/mob/O in viewers(user, 3))
		O.show_message(SPAN_WARNING("The locker has been broken by [user] with an electromagnetic card!"), 1, "You hear a faint electrical spark.", 2)
	return TRUE

/obj/structure/closet/secure/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(opened && !large)
		to_chat(user, SPAN_NOTICE("The locker is too small to stuff [grabbed] into!"))
		return TRUE
	return ..()

/obj/structure/closet/secure/use_on_closed(obj/item/I, mob/user)
	if(istype(I, /obj/item/package_wrap))
		return ..()

	if(istype(I, /obj/item/melee/energy/blade) && !broken)
		break_lock()
		make_sparks(5, FALSE, loc)
		playsound(src, 'sound/weapons/melee/blade1.ogg', 50, 1)
		playsound(src, "sparks", 50, 1)
		for(var/mob/O in viewers(user, 3))
			O.show_message(SPAN_WARNING("The locker has been sliced open by [user] with an energy blade!"), 1, "You hear metal being sliced and sparks flying.", 2)
		return TRUE

	togglelock(user)
	return I.would_hit(user)

/obj/structure/closet/secure/proc/break_lock()
	broken = 1
	locked = 0
	desc = "It appears to be broken."
	icon_state = icon_off
	flick(icon_broken, src)

/obj/structure/closet/secure/attack_hand(mob/user)
	src.add_fingerprint(user)
	if(src.locked)
		src.togglelock(user)
	else
		src.toggle(user)

/obj/structure/closet/secure/update_icon()//Putting the welded stuff in updateicon() so it's easy to overwrite for special cases (Fridges, cabinets, and whatnot)
	cut_overlays()
	if(!opened)
		if(locked)
			icon_state = icon_locked
		else
			icon_state = icon_closed
		if(welded)
			add_overlay("welded")
	else
		icon_state = icon_opened

/obj/structure/closet/secure/proc/togglelock(mob/user)
	if(src.opened)
		to_chat(user, SPAN_NOTICE("Close the locker first."))
		return
	if(src.broken)
		to_chat(user, SPAN_WARNING("The locker appears to be broken."))
		return
	if(user.loc == src)
		to_chat(user, SPAN_NOTICE("You can't reach the lock from inside."))
		return
	if(src.allowed(user))
		src.locked = !src.locked
		for(var/mob/O in viewers(user, 3))
			if((O.client && !(O.blinded)))
				to_chat(O, SPAN_NOTICE("The locker has been [locked ? null : "un"]locked by [user]."))
		update_icon()
	else
		FEEDBACK_ACCESS_DENIED(user)

/obj/structure/closet/secure/verb/verb_togglelock()
	set category = null
	set name = "Toggle Lock"
	set src in oview(1) // One square distance

	if(!usr.canmove || usr.stat || usr.restrained()) // Don't use it if you're not able to! Checks for stuns, ghost and restrain
		return

	if(ishuman(usr))
		src.add_fingerprint(usr)
		src.togglelock(usr)
	else
		to_chat(usr, SPAN_WARNING("This mob type can't use this verb."))