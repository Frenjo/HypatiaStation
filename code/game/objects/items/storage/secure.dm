/*
 *	Absorbs /obj/item/secstorage.
 *	Reimplements it only slightly to use existing storage functionality.
 *
 *	Contains:
 *		Secure Briefcase
 *		Wall Safe
 */

// -----------------------------
//         Generic Item
// -----------------------------
/obj/item/secure_storage
	name = "secstorage"
	icon = 'icons/obj/storage/storage.dmi'

	storage_type = /datum/storage

	var/icon_locking = "secureb"
	var/icon_sparking = "securespark"
	var/icon_opened = "secure0"
	var/locked = 1
	var/code = ""
	var/l_code = null
	var/l_set = 0
	var/l_setshort = 0
	var/l_hacking = 0
	var/emagged = 0
	var/open = 0

/obj/item/secure_storage/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return
	. += SPAN_INFO("The service panel is <em>[open ? "open" : "closed"]</em>.")

/obj/item/secure_storage/attack_paw(mob/user)
	return attack_hand(user)

/obj/item/secure_storage/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(!locked || emagged)
		return FALSE

	break_lock()
	to_chat(user, SPAN_WARNING("You short out the lock on \the [src]."))
	return TRUE

/obj/item/secure_storage/attack_tool(obj/item/tool, mob/user)
	if(!locked)
		return ..()

	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, 2 SECONDS) && locked)
			open = !open
			to_chat(user, SPAN_INFO("You [open ? "open" : "close"] the service panel."))
		return TRUE

	if(ismultitool(tool) && open && !l_hacking)
		l_hacking = 1
		var/decl/tool/multitool/multitool = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(multitool.do_job(tool, user, src, 10 SECONDS, SPAN_WARNING("Now attempting to reset internal memory, please hold.")) && prob(40))
			l_setshort = 1
			l_set = 0
			to_chat(user, SPAN_WARNING("Internal memory reset. Please give it a few seconds to reinitialise."))
			sleep(8 SECONDS)
			l_setshort = 0
		else
			to_chat(user, SPAN_WARNING("Unable to reset internal memory."))
		l_hacking = 0
		return TRUE

	return ..()

/obj/item/secure_storage/attack_by(obj/item/I, mob/user)
	if(!locked) // Lets things be put inside.
		return ..()

	if(istype(I, /obj/item/melee/energy/blade) && !emagged)
		break_lock()
		make_sparks(5, FALSE, loc)
		playsound(src, 'sound/weapons/melee/blade1.ogg', 50, 1)
		playsound(src, "sparks", 50, 1)
		to_chat(user, SPAN_WARNING("You slice through the lock on \the [src]."))
		return TRUE

	//At this point you have exhausted all the special things to do when locked
	// ... but it's still locked.
	pick_up_with(I, user) // Bags can still pick this up, though.
	return TRUE

/obj/item/secure_storage/proc/break_lock()
	emagged = 1
	add_overlay(icon_sparking)
	sleep(6)
	cut_overlays()
	add_overlay(icon_locking)
	locked = 0

/obj/item/secure_storage/MouseDrop(over_object, src_location, over_location)
	if (locked)
		add_fingerprint(usr)
		return
	..()

/obj/item/secure_storage/attack_self(mob/user)
	user.set_machine(src)
	var/dat = "<TT><B>[src]</B><BR>\n\nLock Status: [(locked ? "LOCKED" : "UNLOCKED")]"
	var/message = "Code"
	if ((l_set == 0) && (!emagged) && (!l_setshort))
		dat += "<p>\n<b>5-DIGIT PASSCODE NOT SET.<br>ENTER NEW PASSCODE.</b>"
	if (emagged)
		dat += "<p>\n<font color=red><b>LOCKING SYSTEM ERROR - 1701</b></font>"
	if (l_setshort)
		dat += "<p>\n<font color=red><b>ALERT: MEMORY SYSTEM ERROR - 6040 201</b></font>"
	message = "[code]"
	if (!locked)
		message = "*****"
	dat += "<HR>\n>[message]<BR>\n<A href='byond://?src=\ref[src];type=1'>1</A>-<A href='byond://?src=\ref[src];type=2'>2</A>-<A href='byond://?src=\ref[src];type=3'>3</A><BR>\n<A href='byond://?src=\ref[src];type=4'>4</A>-<A href='byond://?src=\ref[src];type=5'>5</A>-<A href='byond://?src=\ref[src];type=6'>6</A><BR>\n<A href='byond://?src=\ref[src];type=7'>7</A>-<A href='byond://?src=\ref[src];type=8'>8</A>-<A href='byond://?src=\ref[src];type=9'>9</A><BR>\n<A href='byond://?src=\ref[src];type=R'>R</A>-<A href='byond://?src=\ref[src];type=0'>0</A>-<A href='byond://?src=\ref[src];type=E'>E</A><BR>\n</TT>"
	SHOW_BROWSER(user, dat, "window=caselock;size=300x280")

/obj/item/secure_storage/Topic(href, href_list)
	..()
	if((usr.stat || usr.restrained()) || !in_range(src, usr))
		return
	if (href_list["type"])
		if (href_list["type"] == "E")
			if ((l_set == 0) && (length(code) == 5) && (!l_setshort) && (code != "ERROR"))
				l_code = code
				l_set = 1
			else if ((code == l_code) && (emagged == 0) && (l_set == 1))
				locked = 0
				cut_overlays()
				add_overlay(icon_opened)
				code = null
			else
				code = "ERROR"
		else
			if ((href_list["type"] == "R") && (emagged == 0) && (!l_setshort))
				locked = 1
				cut_overlays()
				code = null
				storage.close(usr)
			else
				code += "[href_list["type"]]"
				if (length(code) > 5)
					code = "ERROR"
		add_fingerprint(usr)
		for(var/mob/M in viewers(1, loc))
			if ((M.client && M.machine == src))
				attack_self(M)
			return
	return

// -----------------------------
//        Secure Briefcase
// -----------------------------
/obj/item/secure_storage/briefcase
	name = "secure briefcase"
	icon = 'icons/obj/storage/briefcase.dmi'
	icon_state = "secure"
	item_state = "sec-case"
	desc = "A large briefcase with a digital locking system."
	force = 8.0
	throw_speed = 1
	throw_range = 4
	w_class = WEIGHT_CLASS_BULKY

/obj/item/secure_storage/briefcase/New()
	..()
	new /obj/item/paper(src)
	new /obj/item/pen(src)

/obj/item/secure_storage/briefcase/attack_hand(mob/user)
	if((loc == user) && (locked == 1))
		to_chat(user, SPAN_WARNING("\The [src] is locked and cannot be opened!"))
	else if((loc == user) && (!locked))
		storage.open(usr)
	else
		..()
		for(var/mob/M in range(1))
			if(M.s_active == storage)
				storage.close(M)
	add_fingerprint(user)
	return

	//I consider this worthless but it isn't my code so whatever.  Remove or uncomment.
	/*attack(mob/M, mob/living/user)
		if ((MUTATION_CLUMSY in user.mutations) && prob(50))
			to_chat(user, "\red The [src] slips out of your hand and hits your head.")
			user.take_organ_damage(10)
			user.Paralyse(2)
			return

		M.attack_log += "\[[time_stamp()]\] <font color='orange'>Has been attacked with [name] by [user.name] ([user.ckey])</font>"
		user.attack_log += "\[[time_stamp()]\] <font color='red'>Used the [name] to attack [M.name] ([M.ckey])</font>"

		log_attack("<font color='red'>[user.name] ([user.ckey]) attacked [M.name] ([M.ckey]) with [name] (INTENT: [uppertext(user.a_intent)])</font>")

		var/t = user.get_target_zone()
		if (t == "head")
			if(ishuman(M))
				var/mob/living/carbon/human/H = M
				if (H.stat < 2 && H.health < 50 && prob(90))
				// ******* Check
					if (istype(H, /obj/item/clothing/head) && H.flags & 8 && prob(80))
						to_chat(H, "\red The helmet protects you from being hit hard in the head!")
						return
					var/time = rand(2, 6)
					if (prob(75))
						H.Paralyse(time)
					else
						H.Stun(time)
					if(H.stat != 2)	H.stat = 1
					for(var/mob/O in viewers(H, null))
						O.show_message(text("\red <B>[] has been knocked unconscious!</B>", H), 1, "\red You hear someone fall.", 2)
				else
					to_chat(H, text("\red [] tried to knock you unconcious!",user))
					H.eye_blurry += 3

		return*/

// -----------------------------
//        Secure Safe
// -----------------------------
/obj/item/secure_storage/safe
	name = "secure safe"
	icon = 'icons/obj/storage/safe.dmi'
	icon_state = "safe"
	icon_opened = "safe0"
	icon_locking = "safeb"
	icon_sparking = "safespark"
	force = 8.0
	w_class = 8.0
	storage_type = /datum/storage/safe
	anchored = TRUE
	density = FALSE

/obj/item/secure_storage/safe/New()
	..()
	new /obj/item/paper(src)
	new /obj/item/pen(src)

/obj/item/secure_storage/safe/attack_hand(mob/user)
	return attack_self(user)

/obj/item/secure_storage/safe/HoS/New()
	..()
	//new /obj/item/lockbox/clusterbang(src) This item is currently broken... and probably shouldnt exist to begin with (even though it's cool)