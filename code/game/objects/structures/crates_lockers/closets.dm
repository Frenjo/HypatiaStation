/obj/structure/closet
	name = "closet"
	desc = "It's a basic storage unit."
	icon = 'icons/obj/closets/closet.dmi'
	icon_state = "closed"
	density = TRUE

	var/icon_closed = "closed"
	var/icon_opened = "open"
	var/simple_icon = FALSE // Set on anything which doesn't look like a normal closet, these have no welded overlay.
	var/opened = 0
	var/welded = 0
	var/wall_mounted = FALSE //never solid (You can always pass over it)
	var/health = 100
	var/lastbang
	var/storage_capacity = 30 //This is so that someone can't pack hundreds of items in a locker/crate
							  //then open it in a populated area to crash clients.

	var/list/starts_with = null // A list of typepaths for things this closet will spawn with.
	var/list/bag_types = null // A list of typepaths, this will also spawn with one of them at random.

/obj/structure/closet/New()
	SHOULD_CALL_PARENT(TRUE)

	. = ..()
	// Spawns the items in the starts_with list.
	if(isnotnull(starts_with))
		for(var/type in starts_with)
			new type(src)
	if(isnotnull(bag_types))
		var/bag_type = pick(bag_types)
		new bag_type(src)

/obj/structure/closet/initialise()
	. = ..()
	// If closed, any item at the crate's loc is put in the contents.
	if(!opened)
		for(var/obj/item/I in src.loc)
			if(I.density || I.anchored || I == src)
				continue
			I.forceMove(src)

/obj/structure/closet/alter_health()
	return GET_TURF(src)

/obj/structure/closet/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || (height == 0 || wall_mounted))
		return TRUE
	return (!density)

/obj/structure/closet/proc/can_open()
	if(src.welded)
		return FALSE
	return TRUE

/obj/structure/closet/proc/can_close()
	for(var/obj/structure/closet/closet in GET_TURF(src))
		if(closet != src)
			return FALSE
	return TRUE

/obj/structure/closet/proc/dump_contents()
	//Cham Projector Exception
	for(var/obj/effect/dummy/chameleon/AD in src)
		AD.forceMove(loc)

	for(var/obj/I in src)
		I.forceMove(loc)

	for(var/mob/M in src)
		M.forceMove(loc)
		M.client?.set_eye(M, MOB_PERSPECTIVE)

/obj/structure/closet/proc/open()
	if(src.opened)
		return FALSE

	if(!src.can_open())
		return FALSE

	src.dump_contents()

	src.icon_state = src.icon_opened
	src.opened = 1
	if(istype(src, /obj/structure/closet/body_bag))
		playsound(src, 'sound/items/zip.ogg', 15, 1, -3)
	else
		playsound(src, 'sound/machines/click.ogg', 15, 1, -3)
	density = FALSE
	return TRUE

/obj/structure/closet/proc/close()
	if(!src.opened)
		return FALSE
	if(!src.can_close())
		return FALSE

	var/itemcount = 0

	//Cham Projector Exception
	for(var/obj/effect/dummy/chameleon/AD in src.loc)
		if(itemcount >= storage_capacity)
			break
		AD.forceMove(src)
		itemcount++

	for(var/obj/item/I in src.loc)
		if(itemcount >= storage_capacity)
			break
		if(!I.anchored)
			I.forceMove(src)
			itemcount++

	for(var/mob/M in src.loc)
		if(itemcount >= storage_capacity)
			break
		if(isghost(M))
			continue
		if(M.buckled())
			continue

		M.client?.set_eye(src, EYE_PERSPECTIVE)

		M.forceMove(src)
		itemcount++

	src.icon_state = src.icon_closed
	src.opened = 0
	if(istype(src, /obj/structure/closet/body_bag))
		playsound(src, 'sound/items/zip.ogg', 15, 1, -3)
	else
		playsound(src, 'sound/machines/click.ogg', 15, 1, -3)
	density = TRUE
	return TRUE

/obj/structure/closet/proc/toggle(mob/user)
	. = src.opened ? src.close() : src.open()
	if(!.)
		to_chat(user, SPAN_NOTICE("It won't budge!"))
	return

// this should probably use dump_contents()
/obj/structure/closet/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			for_no_type_check(var/atom/movable/mover, src) // pulls everything out of the locker and hits it with an explosion
				mover.forceMove(loc)
				mover.ex_act(severity++)
			qdel(src)
		if(EX_ACT_HEAVY)
			if(prob(50))
				for_no_type_check(var/atom/movable/mover, src)
					mover.forceMove(loc)
					mover.ex_act(severity++)
				qdel(src)
		if(EX_ACT_LIGHT)
			if(prob(5))
				for_no_type_check(var/atom/movable/mover, src)
					mover.forceMove(loc)
					mover.ex_act(severity++)
				qdel(src)

/obj/structure/closet/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		health -= bullet.damage
		..()
		if(health <= 0)
			for_no_type_check(var/atom/movable/mover, src)
				mover.forceMove(loc)
			qdel(src)

/obj/structure/closet/attack_animal(mob/living/user)
	if(user.wall_smash)
		visible_message(SPAN_WARNING("[user] destroys the [src]."))
		for_no_type_check(var/atom/movable/mover, src)
			mover.forceMove(loc)
		qdel(src)

// this should probably use dump_contents()
/obj/structure/closet/blob_act()
	if(prob(75))
		for_no_type_check(var/atom/movable/mover, src)
			mover.forceMove(loc)
		qdel(src)

/obj/structure/closet/meteorhit(obj/O)
	if(O.icon_state == "flaming")
		for(var/mob/M in src)
			M.meteorhit(O)
		src.dump_contents()
		qdel(src)

// Returns TRUE if this can be welded shut, or cut apart if it's open.
/obj/structure/closet/proc/can_weld()
	return TRUE

/obj/structure/closet/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool) && can_weld())
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(opened)
			if(welder.do_job(
				tool, user, src,
				message = SPAN_NOTICE("You cut \the [src] apart with \the [tool]."),
				others_message = SPAN_NOTICE("\The [src] has been cut apart by [user] with \the [tool]."),
				heard_message = SPAN_WARNING("You hear welding.")
			))
				new /obj/item/stack/sheet/steel(loc)
				qdel(src)
		else if(welder.do_job(
			tool, user, src,
			message = SPAN_WARNING("You [welded ? "unweld \the [src]" : "weld \the [src] shut"]."),
			others_message = SPAN_WARNING("\The [src] has been [welded ? "unwelded" : "welded shut"] by [user]."),
			heard_message = SPAN_WARNING("You hear welding.")
		))
			welded = !welded
			update_icon()
		return TRUE

	return ..()

/obj/structure/closet/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(!opened)
		return FALSE

	MouseDrop_T(grabbed, user) // Acts like they were dragged onto the closet.
	qdel(grab)
	return TRUE

/obj/structure/closet/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE
	return opened ? put_in(I, user) : use_on_closed(I, user)

// Called when an item is used on this while it's open. Returns TRUE if that was handled.
/obj/structure/closet/proc/put_in(obj/item/I, mob/user)
	if(istype(I, /obj/item/tk_grab) || isrobot(user))
		return FALSE

	user.drop_item()
	if(!GC_DESTROYED(I))
		I.forceMove(loc)
	return TRUE

// Called when an item is used on this while it's closed. Returns TRUE if that was handled.
/obj/structure/closet/proc/use_on_closed(obj/item/I, mob/user)
	if(istype(I, /obj/item/package_wrap)) // This wraps it up in afterattack().
		return FALSE

	attack_hand(user)
	return I.would_hit(user)

/obj/structure/closet/MouseDrop_T(atom/movable/O, mob/user)
	if(istype(O, /atom/movable/screen))	//fix for HUD elements making their way into the world	-Pete
		return
	if(O.loc == user)
		return
	if(user.restrained() || user.stat || user.is_stopped())
		return
	if(!ismovable(O) || O.anchored || get_dist(user, src) > 1 || get_dist(user, O) > 1 || user.contents.Find(src))
		return
	if(user.loc == null) // just in case someone manages to get a closet into the blue light dimension, as unlikely as that seems
		return
	if(!isturf(user.loc)) // are you in a container/closet/pod/etc?
		return
	if(!src.opened)
		return
	if(istype(O, /obj/structure/closet))
		return
	step_towards(O, src.loc)
	if(user != O)
		user.show_viewers(SPAN_DANGER("[user] stuffs [O] into [src]!"))
	src.add_fingerprint(user)
	return

/obj/structure/closet/relaymove(mob/user)
	if(user.stat || !isturf(src.loc))
		return

	if(!src.open())
		to_chat(user, SPAN_NOTICE("It won't budge!"))
		if(!lastbang)
			lastbang = 1
			for(var/mob/M in hearers(src, null))
				to_chat(M, "<FONT size=[max(0, 5 - get_dist(src, M))]>BANG, bang!</FONT>")
			spawn(30)
				lastbang = 0

/obj/structure/closet/attack_paw(mob/user)
	return src.attack_hand(user)

/obj/structure/closet/attack_hand(mob/user)
	src.add_fingerprint(user)
	src.toggle(user)

// tk grab then use on self
/obj/structure/closet/attack_self_tk(mob/user)
	src.add_fingerprint(user)
	if(!src.toggle())
		to_chat(usr, SPAN_NOTICE("It won't budge!"))

/obj/structure/closet/verb/verb_toggleopen()
	set category = null
	set src in oview(1)
	set name = "Toggle Open"

	if(!usr.is_free_to_act())
		return

	if(ishuman(usr))
		src.add_fingerprint(usr)
		src.toggle(usr)
	else
		to_chat(usr, SPAN_WARNING("This mob type can't use this verb."))

/obj/structure/closet/update_icon()
	icon_state = opened ? icon_opened : icon_closed
	if(simple_icon)
		return
	cut_overlays()
	if(welded && !opened)
		add_overlay("welded")

/obj/structure/closet/hear_talk(mob/speaker, message, verbage, decl/language/speaking, alt_name, italics)
	for_no_type_check(var/atom/movable/mover, src)
		if(isobj(mover))
			var/obj/O = mover
			O.hear_talk(speaker, message, verbage, speaking, alt_name, italics)