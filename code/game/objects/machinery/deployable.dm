/*
 * CONTAINS:
 *
 * Deployable items
 * Barricades
 *
 * For access references, see code/game/datums/access/_access.dm.
*/

//Barricades, maybe there will be a metal one later...
/obj/structure/barricade/wooden
	name = "wooden barricade"
	desc = "This space is blocked off by a wooden barricade."
	icon_state = "woodenbarricade"
	anchored = TRUE
	density = TRUE

	var/health = 100.0
	var/maxhealth = 100.0

/obj/structure/barricade/wooden/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/stack/sheet/wood))
		if(health >= maxhealth)
			return TRUE
		var/obj/item/stack/sheet/wood/planks = I
		visible_message("\red [user] begins to repair \the [src]!")
		if(do_after(user, 2 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && health < maxhealth && planks.use(1))
			health = maxhealth
			visible_message("\red [user] repairs \the [src]!")
		return TRUE

	return ..()

/obj/structure/barricade/wooden/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!.)
		return

	switch(W.damtype)
		if(BURN)
			health -= W.force
		if(BRUTE)
			health -= W.force * 0.75
	if(health <= 0)
		smash()

// Breaks this apart into some of the planks that it was made from.
/obj/structure/barricade/wooden/proc/smash()
	visible_message("\red <B>The barricade is smashed apart!</B>")
	var/turf/T = GET_TURF(src)
	new /obj/item/stack/sheet/wood(T)
	new /obj/item/stack/sheet/wood(T)
	new /obj/item/stack/sheet/wood(T)
	qdel(src)

/obj/structure/barricade/wooden/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			visible_message("\red <B>The barricade is blown apart!</B>")
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			src.health -= 25
			if (src.health <= 0)
				visible_message("\red <B>The barricade is blown apart!</B>")
				var/turf/T = GET_TURF(src)
				new /obj/item/stack/sheet/wood(T)
				new /obj/item/stack/sheet/wood(T)
				new /obj/item/stack/sheet/wood(T)
				qdel(src)
			return

/obj/structure/barricade/wooden/meteorhit()
	smash()

/obj/structure/barricade/wooden/blob_act()
	src.health -= 25
	if (src.health <= 0)
		visible_message("\red <B>The blob eats through the barricade!</B>")
		qdel(src)
	return

/obj/structure/barricade/wooden/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0) //So bullets will fly over and stuff.
	if(air_group || height == 0)
		return TRUE
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_TABLE))
		return TRUE
	else
		return FALSE


//Actual Deployable machinery stuff

/obj/machinery/deployable
	name = "deployable"
	desc = "deployable"
	icon = 'icons/obj/objects.dmi'
	req_access = list(ACCESS_SECURITY)//I'm changing this until these are properly tested./N

/obj/machinery/deployable/barrier
	name = "deployable barrier"
	desc = "A deployable barrier. Swipe your ID card to lock/unlock it."
	icon = 'icons/obj/objects.dmi'
	anchored = FALSE
	density = TRUE
	icon_state = "barrier0"
	var/health = 100.0
	var/maxhealth = 100.0
	var/locked = 0.0
//	req_access = list(access_maint_tunnels)

/obj/machinery/deployable/barrier/New()
	..()

	src.icon_state = "barrier[src.locked]"

/obj/machinery/deployable/barrier/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged == 0)
		emagged = 1
		req_access.Cut()
		req_one_access.Cut()
		to_chat(user, SPAN_WARNING("You break the ID authentication lock on \the [src]."))
		make_sparks(2, TRUE, src)
		visible_message(SPAN_WARNING("BZZzZZzZZzZT"))
		return TRUE
	else if(emagged == 1)
		emagged = 2
		to_chat(user, SPAN_WARNING("You short out the anchoring mechanism on \the [src]."))
		make_sparks(2, TRUE, src)
		visible_message(SPAN_WARNING("BZZzZZzZZzZT"))
		return TRUE

	return FALSE

/obj/machinery/deployable/barrier/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		if(health < maxhealth || emagged > 0)
			var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(wrench.do_job(tool, user, src, others_message = SPAN_WARNING("[user] repairs \the [src]!")))
				health = maxhealth
				emagged = 0
				req_access = list(ACCESS_SECURITY)
		return TRUE

	return ..()

/obj/machinery/deployable/barrier/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id))
		if(allowed(user))
			if(emagged < 2)
				locked = !locked
				anchored = !anchored
				icon_state = "barrier[locked]"
				to_chat(user, SPAN_INFO("You [locked ? "lock" : "unlock"] \the [src]."))
			else
				make_sparks(2, TRUE, src)
				visible_message(SPAN_WARNING("BZZzZZzZZzZT"))
		return TRUE

	return ..()

/obj/machinery/deployable/barrier/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!.)
		return

	switch(W.damtype)
		if("fire")
			health -= W.force * 0.75
		if("brute")
			health -= W.force * 0.5
	if(health <= 0)
		explode()

/obj/machinery/deployable/barrier/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			src.explode()
			return
		if(EX_ACT_HEAVY)
			src.health -= 25
			if (src.health <= 0)
				src.explode()
			return

/obj/machinery/deployable/barrier/emp_act(severity)
	if(stat & (BROKEN|NOPOWER))
		return
	if(prob(50/severity))
		locked = !locked
		anchored = !anchored
		icon_state = "barrier[src.locked]"

/obj/machinery/deployable/barrier/meteorhit()
	src.explode()
	return

/obj/machinery/deployable/barrier/blob_act()
	src.health -= 25
	if (src.health <= 0)
		src.explode()
	return

/obj/machinery/deployable/barrier/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0) //So bullets will fly over and stuff.
	if(air_group || height == 0)
		return TRUE
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_TABLE))
		return TRUE
	else
		return FALSE

/obj/machinery/deployable/barrier/proc/explode()
	visible_message("\red <B>[src] blows apart!</B>")

/*	var/obj/item/stack/rods/ =*/
	new /obj/item/stack/rods(GET_TURF(src))

	make_sparks(3, TRUE, src)

	explosion(src.loc,-1,-1,0)
	if(src)
		qdel(src)