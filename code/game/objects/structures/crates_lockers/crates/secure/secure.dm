/obj/structure/closet/crate/secure
	desc = "A secure crate."
	name = "secure crate"
	icon_state = "securecrate"
	icon_opened = "securecrateopen"
	icon_closed = "securecrate"

	var/redlight = "securecrater"
	var/greenlight = "securecrateg"
	var/sparks = "securecratesparks"
	var/emag = "securecrateemag"
	var/broken = 0
	var/locked = 1

/obj/structure/closet/crate/secure/initialise()
	. = ..()
	if(locked)
		cut_overlays()
		add_overlay(redlight)
	else
		cut_overlays()
		add_overlay(greenlight)

/obj/structure/closet/crate/secure/can_open()
	return !locked

/obj/structure/closet/crate/secure/proc/togglelock(mob/user)
	if(src.opened)
		to_chat(user, SPAN_NOTICE("Close the crate first."))
		return
	if(src.broken)
		to_chat(user, SPAN_WARNING("The crate appears to be broken."))
		return
	if(src.allowed(user))
		src.locked = !src.locked
		for(var/mob/O in viewers(user, 3))
			if(O.client && !O.blinded)
				to_chat(O, SPAN_NOTICE("The crate has been [locked ? null : "un"]locked by [user]."))
		cut_overlays()
		add_overlay(locked ? redlight : greenlight)
	else
		FEEDBACK_ACCESS_DENIED(user)

/obj/structure/closet/crate/secure/verb/verb_togglelock()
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

/obj/structure/closet/crate/secure/attack_hand(mob/user)
	src.add_fingerprint(user)
	if(locked)
		src.togglelock(user)
	else
		src.toggle(user)

/obj/structure/closet/crate/secure/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(!locked)
		return FALSE

	break_lock(user)
	return TRUE

/obj/structure/closet/crate/secure/use_on_closed(obj/item/I, mob/user)
	if(istype(I, /obj/item/package_wrap) || istype(I, /obj/item/radio/electropack) || iswirecutter(I))
		return ..()

	if(locked && istype(I, /obj/item/melee/energy/blade))
		break_lock(user)
		return TRUE

	togglelock(user)
	return I.would_hit(user)

/obj/structure/closet/crate/secure/proc/break_lock(mob/user)
	cut_overlays()
	add_overlay(emag)
	add_overlay(sparks)
	spawn(6)
		remove_overlay(sparks) //Tried lots of stuff but nothing works right. so i have to use this *sadface*
	playsound(src, "sparks", 60, 1)
	locked = 0
	broken = 1
	to_chat(user, SPAN_NOTICE("You unlock \the [src]."))

/obj/structure/closet/crate/secure/emp_act(severity)
	for(var/obj/O in src)
		O.emp_act(severity)
	if(!broken && !opened  && prob(50 / severity))
		if(!locked)
			src.locked = 1
			cut_overlays()
			add_overlay(redlight)
		else
			cut_overlays()
			add_overlay(emag)
			add_overlay(sparks)
			spawn(6)
				remove_overlay(sparks) //Tried lots of stuff but nothing works right. so i have to use this *sadface*
			playsound(src, 'sound/effects/sparks/sparks4.ogg', 75, 1)
			src.locked = 0
	if(!opened && prob(20 / severity))
		if(!locked)
			open()
		else
			src.req_access = list()
			src.req_access.Add(pick(get_all_station_access()))
	..()