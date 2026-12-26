/* Morgue stuff
 * Contains:
 *		Body Containers
 *		Morgue
 *		Crematorium
 *		Trays
 *		Crematorium Switches
 */

/*
 * Body Containers
 *
 * Things which keep bodies on a tray that slides in and out.
 */
/obj/structure/body_container
	icon = 'icons/obj/stationobjs.dmi'
	density = TRUE
	anchored = TRUE

	var/icon_prefix = null
	var/tray_type = null
	var/obj/structure/body_tray/tray = null // This only exists while we're open.

/obj/structure/body_container/Destroy()
	for_no_type_check(var/atom/movable/mover, src)
		mover.forceMove(loc)
	QDEL_NULL(tray)
	return ..()

/obj/structure/body_container/update_icon()
	if(isnotnull(tray))
		icon_state = "[icon_prefix]0"
	else
		icon_state = length(contents) ? "[icon_prefix]2" : "[icon_prefix]1"

/obj/structure/body_container/ex_act(severity)
	destroy_by_explosion(severity, 5)

/obj/structure/body_container/alter_health()
	return loc

/obj/structure/body_container/attack_paw(mob/user)
	return attack_hand(user)

/obj/structure/body_container/attack_hand(mob/user)
	playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
	if(isnotnull(tray))
		close()
	else
		open()
	add_fingerprint(user)

/obj/structure/body_container/attack_by(obj/item/I, mob/user)
	add_fingerprint(user)
	return ..()

/obj/structure/body_container/relaymove(mob/user)
	if(user.stat || isnotnull(tray))
		return
	open()

// Slides the tray out along with everything inside, as long as there's nothing in the way.
/obj/structure/body_container/proc/open()
	tray = new tray_type(loc)
	step(tray, dir)
	if(tray.loc != get_step(src, dir))
		QDEL_NULL(tray)
		return

	tray.layer = OBJ_LAYER
	tray.set_dir(dir)
	tray.container = src
	for_no_type_check(var/atom/movable/mover, src)
		mover.forceMove(tray.loc)
	update_icon()

// Slides the tray back in along with everything that's on top of it.
/obj/structure/body_container/proc/close()
	for(var/atom/movable/mover as mob|obj in tray.loc)
		if(!mover.anchored)
			mover.forceMove(src)
	QDEL_NULL(tray)
	update_icon()

/*
 * Morgue
 */
/obj/structure/body_container/morgue
	name = "morgue"
	desc = "Used to keep bodies in untill someone fetches them."
	icon_state = "morgue1"
	dir = EAST

	icon_prefix = "morgue"
	tray_type = /obj/structure/body_tray/morgue

/obj/structure/body_container/morgue/initialise()
	. = ..()
	add_component(/datum/component/renameable, "Morgue - '%LABEL%'", MAX_MESSAGE_LEN)

/*
 * Crematorium
 */
/obj/structure/body_container/crematorium
	name = "crematorium"
	desc = "A human incinerator. Works well on barbeque nights."
	icon_state = "crema1"

	icon_prefix = "crema"
	tray_type = /obj/structure/body_tray/crematorium

	var/cremating = FALSE
	var/id = 1

/obj/structure/body_container/crematorium/initialise()
	. = ..()
	add_component(/datum/component/renameable, "Crematorium - '%LABEL%'", MAX_MESSAGE_LEN)

/obj/structure/body_container/crematorium/attack_hand(mob/user)
//	if (cremating) AWW MAN! THIS WOULD BE SO MUCH MORE FUN ... TO WATCH
//		user.show_message("\red Uh-oh, that was a bad idea.", 1)
//		//usr << "Uh-oh, that was a bad idea."
//		src:loc:poison += 20000000
//		src:loc:firelevel = src:loc:poison
//		return
	if(cremating)
		to_chat(user, SPAN_WARNING("It's locked."))
		return
	return ..()

/obj/structure/body_container/crematorium/relaymove(mob/user)
	if(cremating)
		return
	return ..()

/obj/structure/body_container/crematorium/proc/cremate(mob/user)
//	for(var/obj/machinery/crema_switch/O in src) //trying to figure a way to call the switch, too drunk to sort it out atm
//		if(var/on == 1)
//		return
	if(cremating)
		return //don't let you cremate something twice or w/e

	if(!length(contents))
		visible_message(SPAN_WARNING("You hear a hollow crackle."), SPAN_INFO("You hear a hollow crackle."))

	else
		if(!isemptylist(search_contents_for(/obj/item/disk/nuclear)))
			to_chat(user, "You get the feeling that you shouldn't cremate one of the items in \the [src].")
			return

		visible_message(
			SPAN_WARNING("You hear a roar as \the [src] activates."),
			SPAN_INFO("You hear a roar.")
		)

		cremating = TRUE

		for(var/mob/living/M in contents)
			if(M.stat != DEAD)
				M.emote("scream")
			//Logging for this causes runtimes resulting in the cremator locking up. Commenting it out until that's figured out.
			//M.attack_log += "\[[time_stamp()]\] Has been cremated by <b>[user]/[user.ckey]</b>" //No point in this when the mob's about to be deleted
			//user.attack_log +="\[[time_stamp()]\] Cremated <b>[M]/[M.ckey]</b>"
			//log_attack("\[[time_stamp()]\] <b>[user]/[user.ckey]</b> cremated <b>[M]/[M.ckey]</b>")
			M.death(1)
			M.ghostize()
			qdel(M)

		for(var/obj/O in contents) //obj instead of obj/item so that bodybags and ashes get destroyed. We dont want tons and tons of ash piling up
			qdel(O)

		new /obj/effect/decal/cleanable/ash(src)
		sleep(30)
		cremating = FALSE
		playsound(src, 'sound/machines/ding.ogg', 50, 1)

/*
 * Trays
 */
/obj/structure/body_tray
	icon = 'icons/obj/stationobjs.dmi'
	density = TRUE
	layer = 2.0
	anchored = TRUE
	throwpass = TRUE

	var/obj/structure/body_container/container = null

/obj/structure/body_tray/Destroy()
	if(container?.tray == src)
		container.tray = null
		container.update_icon()
	container = null
	return ..()

/obj/structure/body_tray/attack_paw(mob/user)
	return attack_hand(user)

/obj/structure/body_tray/attack_hand(mob/user)
	container?.close()

/obj/structure/body_tray/MouseDrop_T(atom/movable/O, mob/user)
	if(!ismovable(O) || O.anchored || get_dist(user, src) > 1 || get_dist(user, O) > 1 || user.contents.Find(src) || user.contents.Find(O))
		return
	if(!ismob(O) && !istype(O, /obj/structure/closet/body_bag))
		return
	if(!ismob(user) || user.stat || user.is_lying_down() || user.is_stunned())
		return
	O.forceMove(loc)
	if(user != O)
		for(var/mob/B in viewers(user, 3))
			if(B.client && !B.is_sightless())
				to_chat(B, SPAN_WARNING("[user] stuffs [O] into [src]!"))

/obj/structure/body_tray/morgue
	name = "morgue tray"
	desc = "Apply corpse before closing."
	icon_state = "morguet"

/obj/structure/body_tray/crematorium
	name = "crematorium tray"
	desc = "Apply body before burning."
	icon_state = "cremat"

/*
 * Crematorium Switch
 */
/obj/machinery/crema_switch
	desc = "Burn baby burn!"
	name = "crematorium igniter"
	icon = 'icons/obj/power.dmi'
	icon_state = "crema_switch"
	anchored = TRUE
	req_access = list(ACCESS_CREMATORIUM)

	var/on = FALSE
	var/area/area = null
	var/otherarea = null
	var/id = 1

/obj/machinery/crema_switch/attack_hand(mob/user)
	if(src.allowed(user))
		for(var/obj/structure/body_container/crematorium/C in GLOBL.movable_atom_list)
			if(C.id == id)
				if(!C.cremating)
					C.cremate(user)
	else
		FEEDBACK_ACCESS_DENIED(user)
	return