//I still dont think this should be a closet but whatever
/obj/structure/closet/fireaxecabinet
	name = "fire axe cabinet"
	desc = "There is small label that reads \"For Emergency use only\" along with details for safe use of the axe. As if."
	var/obj/item/twohanded/fireaxe/fireaxe
	icon_state = "fireaxe1000"
	icon_closed = "fireaxe1000"
	icon_opened = "fireaxe1100"
	anchored = TRUE
	density = FALSE
	var/localopened = 0 //Setting this to keep it from behaviouring like a normal closet and obstructing movement in the map. -Agouri
	opened = 1
	var/hitstaken = 0
	var/locked = 1
	var/smashed = 0

/obj/structure/closet/fireaxecabinet/New()
	..()
	fireaxe = new /obj/item/twohanded/fireaxe(src)

/obj/structure/closet/fireaxecabinet/can_weld()
	return FALSE

/obj/structure/closet/fireaxecabinet/attack_tool(obj/item/tool, mob/user)
	if(ismultitool(tool))
		if(smashed)
			return TRUE
		if(localopened && !locked)
			set_open(FALSE)
			return TRUE

		var/was_locked = locked
		if(was_locked)
			playsound(user, 'sound/machines/lockreset.ogg', 50, 1)
		var/decl/tool/multitool/multitool = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(multitool.do_job(tool, user, src, 5 SECONDS, SPAN_WARNING("Resetting circuitry...")) && locked == was_locked && !smashed)
			locked = !locked
			to_chat(user, SPAN_INFO("You [locked ? "re-enable" : "disable"] the locking modules."))
			if(locked)
				playsound(user, 'sound/machines/lockenable.ogg', 50, 1)
			update_icon()
		return TRUE

	return ..()

/obj/structure/closet/fireaxecabinet/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	return FALSE

// The opened var is always set for these, so this is always used instead of use_on_closed().
/obj/structure/closet/fireaxecabinet/put_in(obj/item/I, mob/user)
	if(smashed && !istype(I, /obj/item/twohanded/fireaxe))
		return FALSE
	if(locked || isrobot(user))
		if(localopened && !smashed)
			set_open(FALSE)
			return TRUE
		if(!I.would_hit(user)) // The glass has to be broken with attack_weapon().
			to_chat(user, SPAN_WARNING("The cabinet won't budge!"))
		return FALSE

	if(istype(I, /obj/item/twohanded/fireaxe) && localopened && isnull(fireaxe))
		var/obj/item/twohanded/fireaxe/axe = I
		if(axe.is_wielded())
			to_chat(user, SPAN_WARNING("Unwield the axe first."))
			return TRUE
		user.drop_item()
		axe.forceMove(src)
		fireaxe = axe
		to_chat(user, SPAN_INFO("You place the fire axe back in the [name]."))
		update_icon()
		return TRUE

	if(smashed)
		return FALSE
	set_open(!localopened)
	return I.would_hit(user)

/obj/structure/closet/fireaxecabinet/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!. || smashed || localopened)
		return

	playsound(user, 'sound/effects/glass/glass_hit.ogg', 100, 1) //We don't want this playing every time
	if(W.force < 15)
		to_chat(user, SPAN_INFO("The cabinet's protective glass glances off the hit."))
		return

	hitstaken++
	if(hitstaken == 4)
		playsound(user, 'sound/effects/glass/glass_break3.ogg', 100, 1) //Break cabinet, receive goodies. Cabinet's fucked for life after that.
		smashed = 1
		locked = 0
		localopened = 1
	update_icon()

// Opens or closes the glass, and plays the animation for it.
/obj/structure/closet/fireaxecabinet/proc/set_open(new_state)
	localopened = new_state
	icon_state = "fireaxe[isnull(fireaxe) ? 0 : 1][localopened][hitstaken][smashed][localopened ? "opening" : "closing"]"
	spawn(10)
		update_icon()

/obj/structure/closet/fireaxecabinet/attack_hand(mob/user)
	if(src.locked)
		to_chat(user, SPAN_WARNING("The cabinet won't budge!"))
		return
	if(localopened && fireaxe)
		user.put_in_hands(fireaxe)
		fireaxe = null
		to_chat(user, SPAN_INFO("You take the fire axe from the [name]."))
		src.add_fingerprint(user)
		update_icon()
		return
	if(!smashed)
		set_open(!localopened)

/obj/structure/closet/fireaxecabinet/attack_tk(mob/user)
	if(localopened && fireaxe)
		fireaxe.forceMove(loc)
		to_chat(user, SPAN_INFO("You telekinetically remove the fire axe."))
		fireaxe = null
		update_icon()
		return
	attack_hand(user)

/obj/structure/closet/fireaxecabinet/verb/toggle_openness() //nice name, huh? HUH?! -Erro //YEAH -Agouri
	set category = null
	set name = "Open/Close"
	set src in oview(1)

	if(isrobot(usr) || src.locked || src.smashed)
		if(src.locked)
			to_chat(usr, SPAN_WARNING("The cabinet won't budge!"))
		else if(src.smashed)
			to_chat(usr, SPAN_INFO("The protective glass is broken!"))
		return

	localopened = !localopened
	update_icon()

/obj/structure/closet/fireaxecabinet/verb/remove_fire_axe()
	set category = null
	set name = "Remove Fire Axe"
	set src in oview(1)

	if(isrobot(usr))
		return

	if(localopened)
		if(fireaxe)
			usr.put_in_hands(fireaxe)
			fireaxe = null
			to_chat(usr, SPAN_INFO("You take the fire axe from the [name]."))
		else
			to_chat(usr, SPAN_INFO("The [src.name] is empty."))
	else
		to_chat(usr, SPAN_INFO("The [src.name] is closed."))
	update_icon()

/obj/structure/closet/fireaxecabinet/attack_ai(mob/user)
	if(src.smashed)
		to_chat(user, SPAN_WARNING("The security of the cabinet is compromised."))
		return
	else
		locked = !locked
		if(locked)
			to_chat(user, SPAN_WARNING("Cabinet locked."))
		else
			to_chat(user, SPAN_INFO("Cabinet unlocked."))
		return

/obj/structure/closet/fireaxecabinet/update_icon() //Template: fireaxe[has fireaxe][is opened][hits taken][is smashed]. If you want the opening or closing animations, add "opening" or "closing" right after the numbers
	var/hasaxe = 0
	if(fireaxe)
		hasaxe = 1
	icon_state = "fireaxe[hasaxe][localopened][hitstaken][smashed]"

/obj/structure/closet/fireaxecabinet/open()
	return

/obj/structure/closet/fireaxecabinet/close()
	return