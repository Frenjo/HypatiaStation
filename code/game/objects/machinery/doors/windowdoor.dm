/obj/machinery/door/window
	name = "interior door"
	desc = "A strong door."
	icon = 'icons/obj/doors/windoor.dmi'
	icon_state = "left"

	opacity = FALSE
	visible = FALSE
	atom_flags = ATOM_FLAG_ON_BORDER

	power_state = USE_POWER_OFF

	explosion_resistance = 5
	air_properties_vary_with_direction = 1

	var/obj/item/airlock_electronics/electronics = null

	var/base_state = "left"
	var/health = 150.0 //If you change this, consiter changing ../door/window/brigdoor/ health at the bottom of this .dm file

/obj/machinery/door/window/update_nearby_tiles(need_rebuild)
	global.PCair?.mark_for_update(GET_TURF(src))

/obj/machinery/door/window/initialise()
	. = ..()
	if(length(req_access))
		icon_state = "[icon_state]"
		base_state = icon_state

/obj/machinery/door/window/Destroy()
	QDEL_NULL(electronics)
	return ..()

/obj/machinery/door/window/Bumped(atom/movable/AM)
	if(!ismob(AM))
		var/mob/living/bot/bot = AM
		if(istype(bot))
			if(density && check_access(bot.botcard))
				open()
				sleep(50)
				close()
		else if(ismecha(AM))
			var/obj/mecha/mecha = AM
			if(density)
				if(mecha.occupant && allowed(mecha.occupant))
					open()
					sleep(50)
					close()
		return
	if(!global.PCticker)
		return
	if(operating)
		return
	if(density && allowed(AM))
		open()
		if(check_access(null))
			sleep(50)
		else //secure doors close faster
			sleep(20)
		close()
	return

/obj/machinery/door/window/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GLASS))
		return TRUE
	if(get_dir(loc, target) == dir) //Make sure looking at appropriate border
		if(air_group)
			return FALSE
		return !density
	else
		return TRUE

/obj/machinery/door/window/CheckExit(atom/movable/mover, turf/target)
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GLASS))
		return TRUE
	if(get_dir(loc, target) == dir)
		return !density
	else
		return TRUE

/obj/machinery/door/window/open()
	if(operating == 1) //doors can still open when emag-disabled
		return FALSE
	if(!global.PCticker)
		return FALSE
	if(!operating) //in case of emag
		operating = 1
	flick("[base_state]opening", src)
	playsound(src, 'sound/machines/windowdoor.ogg', 100, 1)
	icon_state = "[base_state]open"
	sleep(10)

	explosion_resistance = 0
	density = FALSE
//	sd_SetOpacity(0)	//TODO: why is this here? Opaque windoors? ~Carn
	update_nearby_tiles()

	if(operating == 1) //emag again
		operating = 0
	return TRUE

/obj/machinery/door/window/close()
	if(operating)
		return FALSE
	operating = 1
	flick("[base_state]closing", src)
	playsound(src, 'sound/machines/windowdoor.ogg', 100, 1)
	icon_state = base_state

	density = TRUE
	explosion_resistance = initial(explosion_resistance)
//	if(visible)
//		SetOpacity(1)	//TODO: why is this here? Opaque windoors? ~Carn
	update_nearby_tiles()

	sleep(10)

	operating = 0
	return TRUE

/obj/machinery/door/window/proc/take_damage(damage)
	health = max(0, health - damage)
	if(health <= 0)
		new /obj/item/shard(loc)
		var/obj/item/stack/cable_coil/CC = new /obj/item/stack/cable_coil(loc)
		CC.amount = 2
		var/obj/item/airlock_electronics/ae
		if(!electronics)
			ae = new/obj/item/airlock_electronics(loc)
			if(!req_access)
				check_access()
			if(length(req_access))
				ae.conf_access = req_access
			else if(length(req_one_access))
				ae.conf_access = req_one_access
				ae.one_access = 1
		else
			ae = electronics
			electronics = null
			ae.forceMove(loc)
		if(operating == -1)
			ae.icon_state = "door_electronics_smoked"
			operating = 0
		density = FALSE
		playsound(src, "shatter", 70, 1)
		qdel(src)
		return

/obj/machinery/door/window/bullet_act(obj/projectile/bullet)
	if(bullet.damage)
		if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
			take_damage(round(bullet.damage / 2))
	return ..()

//When an object is thrown at the window
/obj/machinery/door/window/hitby(atom/movable/AM)
	..()
	visible_message(SPAN_DANGER("The glass door was hit by [AM]."), 1)
	var/tforce = 0
	if(ismob(AM))
		tforce = 40
	else
		var/obj/thrown_object = AM
		tforce = thrown_object.throwforce
	playsound(src, 'sound/effects/glass/glass_hit.ogg', 100, 1)
	take_damage(tforce)
	//..() //Does this really need to be here twice? The parent proc doesn't even do anything yet. - Nodrak
	return

/obj/machinery/door/window/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/door/window/attack_hand(mob/user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.species.can_shred(H))
			playsound(src, 'sound/effects/glass/glass_hit.ogg', 75, 1)
			visible_message(SPAN_DANGER("[user] smashes against the [name]."), 1)
			take_damage(25)
			return

	try_toggle(user)

/obj/machinery/door/window/attack_tool(obj/item/tool, mob/user)
	// If it's emagged, crowbar can pry electronics out.
	if(operating == -1 && iscrowbar(tool))
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(crowbar.do_job(
			tool, user, src, 4 SECONDS,
			message = "You start to remove electronics from the windoor.",
			others_message = "[user] removes the electronics from the windoor.",
			volume = 100
		) && operating == -1)
			to_chat(user, SPAN_INFO("You removed the windoor electronics!"))

			var/obj/structure/windoor_assembly/wa = new/obj/structure/windoor_assembly(loc)
			if(istype(src, /obj/machinery/door/window/brigdoor))
				wa.secure = "secure_"
				wa.name = "Secure Wired Windoor Assembly"
			else
				wa.name = "Wired Windoor Assembly"
			if(base_state == "right" || base_state == "rightsecure")
				wa.facing = "r"
			wa.set_dir(dir)
			wa.state = "02"
			wa.update_icon()

			var/obj/item/airlock_electronics/ae
			if(!electronics)
				ae = new/obj/item/airlock_electronics(loc)
				if(!req_access)
					check_access()
				if(length(req_access))
					ae.conf_access = req_access
				else if(length(req_one_access))
					ae.conf_access = req_one_access
					ae.one_access = 1
			else
				ae = electronics
				electronics = null
				ae.forceMove(loc)
			ae.icon_state = "door_electronics_smoked"

			operating = 0
			qdel(src)
		return TRUE

	return ..()

/obj/machinery/door/window/attack_by(obj/item/I, mob/user)
	// Weapons smash closed windoors in attack_weapon() instead of trying to open them.
	if((user.a_intent == INTENT_DISARM || user.a_intent == INTENT_HARM) \
	&& !istype(I, /obj/item/card) && !(density && istype(I, /obj/item/melee/energy/blade)))
		if(density)
			return FALSE
		try_toggle(user)
		return TRUE

	return ..()

/obj/machinery/door/window/attack_weapon(obj/item/W, mob/user)
	. = ..()
	// Cards really shouldn't damage a door.
	if(!. || !density || istype(W, /obj/item/card))
		return

	playsound(src, 'sound/effects/glass/glass_hit.ogg', 75, 1)
	if(W.damtype == BRUTE || W.damtype == BURN)
		take_damage(W.force)

// Unlike other doors, windoors can be used by borgs and from a distance by the AI.
/obj/machinery/door/window/try_toggle(mob/user)
	if(operating)
		return

	add_fingerprint(user)
	if(can_activate(user))
		if(density)
			open()
		else
			close()
	else if(density)
		deny()

/obj/machinery/door/window/can_activate(mob/user)
	return allowed(requiresID() ? user : null)

/obj/machinery/door/window/deny()
	flick("[base_state]deny", src)

/obj/machinery/door/window/spark()
	flick("[base_state]spark", src)

/obj/machinery/door/window/slice_open(mob/user)
	make_sparks(5, FALSE, loc)
	playsound(src, "sparks", 50, 1)
	playsound(src, 'sound/weapons/melee/blade1.ogg', 50, 1)
	visible_message(SPAN_INFO("The glass door was sliced open by [user]!"))
	return ..()

/obj/machinery/door/window/brigdoor
	name = "Secure Door"
	icon = 'icons/obj/doors/windoor.dmi'
	icon_state = "leftsecure"
	base_state = "leftsecure"
	req_access = list(ACCESS_SECURITY)
	var/id = null
	health = 300.0 //Stronger doors for prison (regular window door health is 150)

/obj/machinery/door/window/brigdoor/Destroy()
	if(isnotnull(id))
		FOR_MACHINES_SUBTYPED(timer, /obj/machinery/door_timer)
			timer.targets.Remove(src)
	return ..()


/obj/machinery/door/window/northleft
	dir = NORTH

/obj/machinery/door/window/eastleft
	dir = EAST

/obj/machinery/door/window/westleft
	dir = WEST

/obj/machinery/door/window/southleft
	dir = SOUTH

/obj/machinery/door/window/northright
	dir = NORTH
	icon_state = "right"
	base_state = "right"

/obj/machinery/door/window/eastright
	dir = EAST
	icon_state = "right"
	base_state = "right"

/obj/machinery/door/window/westright
	dir = WEST
	icon_state = "right"
	base_state = "right"

/obj/machinery/door/window/southright
	dir = SOUTH
	icon_state = "right"
	base_state = "right"

/obj/machinery/door/window/brigdoor/northleft
	dir = NORTH

/obj/machinery/door/window/brigdoor/eastleft
	dir = EAST

/obj/machinery/door/window/brigdoor/westleft
	dir = WEST

/obj/machinery/door/window/brigdoor/southleft
	dir = SOUTH

/obj/machinery/door/window/brigdoor/northright
	dir = NORTH
	icon_state = "rightsecure"
	base_state = "rightsecure"

/obj/machinery/door/window/brigdoor/eastright
	dir = EAST
	icon_state = "rightsecure"
	base_state = "rightsecure"

/obj/machinery/door/window/brigdoor/westright
	dir = WEST
	icon_state = "rightsecure"
	base_state = "rightsecure"

/obj/machinery/door/window/brigdoor/southright
	dir = SOUTH
	icon_state = "rightsecure"
	base_state = "rightsecure"