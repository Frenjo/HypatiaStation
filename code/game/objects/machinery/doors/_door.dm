//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/obj/machinery/door
	name = "Door"
	desc = "It opens and closes."
	icon = 'icons/obj/doors/interior.dmi'
	icon_state = "door1"

	anchored = TRUE
	opacity = TRUE
	density = TRUE

	layer = 2.7
	var/open_layer = 2.7
	var/closed_layer = 3.1

	var/secondsElectrified = 0
	var/visible = TRUE
	var/operating = 0
	var/autoclose = FALSE
	var/glass = FALSE
	var/normalspeed = TRUE
	var/heat_proof = FALSE // For glass airlocks/opacity firedoors
	var/can_short_out = TRUE // If TRUE, emags and energy blades can short the door out, which forces it open.
	var/air_properties_vary_with_direction = 0

	var/block_air_zones = TRUE // If TRUE, air zones cannot merge across the door even when it is opened.

	//Multi-tile doors
	dir = EAST
	var/width = 1

/obj/machinery/door/New()
	. = ..()
	if(density)
		layer = closed_layer // Above most items if closed.
		explosion_resistance = initial(explosion_resistance)
		update_heat_protection(GET_TURF(src))
	else
		layer = open_layer // Under all objects if opened.
		explosion_resistance = 0

	if(width > 1)
		if(dir in list(EAST, WEST))
			bound_width = width * world.icon_size
			bound_height = world.icon_size
		else
			bound_width = world.icon_size
			bound_height = width * world.icon_size

	update_nearby_tiles(need_rebuild = 1)

/obj/machinery/door/Destroy()
	density = FALSE
	update_nearby_tiles()
	return ..()

//process()
	//return

/obj/machinery/door/Bumped(atom/AM)
	if(panel_open || operating)
		return
	if(ismob(AM))
		var/mob/M = AM
		if(world.time - M.last_bumped <= 10)
			return	//Can bump-open one airlock per second. This is to prevent shock spam.
		M.last_bumped = world.time
		if(!M.restrained() && !M.has_trait(/decl/trait/small))
			bumpopen(M)
		return

	if(ismecha(AM))
		var/obj/mecha/mecha = AM
		if(density)
			if(mecha.occupant && (allowed(mecha.occupant) || check_access_list(mecha.operation_req_access)))
				open()
			else
				deny()
		return

/obj/machinery/door/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group)
		return !block_air_zones
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GLASS))
		return !opacity
	return !density

/obj/machinery/door/proc/bumpopen(mob/user)
	if(operating)
		return
	if(user.last_airflow > world.time - global.vsc.airflow_delay) //Fakkit
		return
	add_fingerprint(user)
	if(!requiresID())
		user = null

	if(density)
		if(allowed(user))
			open()
		else
			deny()

/obj/machinery/door/meteorhit(obj/M)
	open()

/obj/machinery/door/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/door/attack_hand(mob/user)
	try_toggle(user)

/obj/machinery/door/attack_tk(mob/user)
	if(requiresID() && !allowed(null))
		return
	..()

/obj/machinery/door/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(!can_short_out)
		return FALSE
	if(operating == -1)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE
	if(!density)
		to_chat(user, SPAN_WARNING("The door must be closed for you to do that."))
		return FALSE

	FEEDBACK_EMAG_GENERIC(user)
	spark_open()
	return TRUE

/obj/machinery/door/attack_by(obj/item/I, mob/user)
	// Scans the door in its own afterattack().
	if(istype(I, /obj/item/detective_scanner))
		return FALSE

	if(can_short_out && density && !operating && !isrobot(user) && istype(I, /obj/item/melee/energy/blade))
		add_fingerprint(user)
		slice_open(user)
		return TRUE

	if(..())
		return TRUE

	// Using any other item on a door opens or closes it.
	// This isn't counted as handled so that afterattack() still runs, IE for firing a gun at the door.
	try_toggle(user)
	return FALSE

/*
 * try_toggle()
 *
 * Called when a mob uses the door, either by hand or with an item that has no other use on it.
 * Opens or closes the door if the mob is allowed to, otherwise denies them.
 */
/obj/machinery/door/proc/try_toggle(mob/user)
	// Borgs can't attack doors open because it conflicts with their AI-like interaction with them.
	if(operating || isrobot(user))
		return

	add_fingerprint(user)
	if(can_activate(user))
		toggle()
	else if(density)
		deny()

// Opens the door if it's closed, or closes it if it's open.
/obj/machinery/door/proc/toggle()
	if(density)
		open()
	else
		close()

// Returns TRUE if the mob has access to the door. Mobs which aren't next to it can only use doors that don't need an ID.
/obj/machinery/door/proc/can_activate(mob/user)
	return allowed((requiresID() && Adjacent(user)) ? user : null)

// Plays the access denied animation.
/obj/machinery/door/proc/deny()
	flick("door_deny", src)

// Plays the sparking animation.
/obj/machinery/door/proc/spark()
	flick("door_spark", src)

// Shorts the door out, which opens it and leaves it stuck.
/obj/machinery/door/proc/spark_open()
	spark()
	sleep(0.6 SECONDS)
	open()
	operating = -1

// Called when the door is sliced open with an energy blade.
/obj/machinery/door/proc/slice_open(mob/user)
	spark_open()

// Returns TRUE if the tool can force doors, IE a crowbar or a wielded fire axe.
/obj/machinery/door/proc/can_force_with(obj/item/tool)
	if(iscrowbar(tool))
		return TRUE
	return istype(tool, /obj/item/twohanded/fireaxe) && tool.is_wielded()

/obj/machinery/door/blob_act()
	if(prob(40))
		qdel(src)

/obj/machinery/door/emp_act(severity)
	if(prob(20 / severity) && (istype(src, /obj/machinery/door/airlock) || istype(src, /obj/machinery/door/window)))
		open()
	if(prob(40 / severity))
		if(secondsElectrified == 0)
			secondsElectrified = -1
			spawn(300)
				secondsElectrified = 0
	..()

/obj/machinery/door/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
		if(EX_ACT_HEAVY)
			if(prob(25))
				qdel(src)
		if(EX_ACT_LIGHT)
			if(prob(80))
				make_sparks(2, TRUE, src)

/obj/machinery/door/update_icon()
	if(density)
		icon_state = "door1"
	else
		icon_state = "door0"

/obj/machinery/door/proc/do_animate(animation)
	switch(animation)
		if("opening")
			if(panel_open)
				flick("o_doorc0", src)
			else
				flick("doorc0", src)
		if("closing")
			if(panel_open)
				flick("o_doorc1", src)
			else
				flick("doorc1", src)
		if("deny")
			flick("door_deny", src)

/obj/machinery/door/proc/open()
	if(!density)
		return TRUE
	if(operating > 0)
		return
	if(!global.PCticker)
		return FALSE
	if(!operating)
		operating = 1

	// Matches Nebula's timing: see-through at once, passable after half a second and finished after a second.
	do_animate("opening")
	icon_state = "door0"
	set_opacity(0)
	sleep(0.5 SECONDS)
	density = FALSE
	explosion_resistance = 0
	update_nearby_tiles()
	sleep(0.5 SECONDS)
	layer = open_layer
	update_icon()
	set_opacity(0)

	if(operating)
		operating = 0

	if(autoclose  && normalspeed)
		spawn(150)
			autoclose()
	if(autoclose && !normalspeed)
		spawn(5)
			autoclose()

	return TRUE

/obj/machinery/door/proc/close()
	if(density)
		return TRUE
	if(operating > 0)
		return
	operating = 1

	// Matches Nebula's timing: blocks the way after half a second and is finished after a second.
	do_animate("closing")
	sleep(0.5 SECONDS)
	density = TRUE
	explosion_resistance = initial(explosion_resistance)
	layer = closed_layer
	update_nearby_tiles()
	sleep(0.5 SECONDS)
	update_icon()
	if(visible && !glass)
		set_opacity(1)	//caaaaarn!
	operating = 0
	update_nearby_tiles()

	//I shall not add a check every x ticks if a door has closed over some fire.
	var/obj/effect/fire/fire = locate() in loc
	if(isnotnull(fire))
		qdel(fire)

/obj/machinery/door/proc/requiresID()
	return TRUE

/obj/machinery/door/proc/update_nearby_tiles(need_rebuild)
	if(!global.PCair)
		return FALSE

	for_no_type_check(var/turf/open/turf, locs)
		update_heat_protection(turf)
		global.PCair.mark_for_update(turf)

	return TRUE

/obj/machinery/door/proc/update_heat_protection(turf/open/source)
	if(istype(source))
		if(density && (opacity || heat_proof))
			source.thermal_conductivity = DOOR_HEAT_TRANSFER_COEFFICIENT
		else
			source.thermal_conductivity = initial(source.thermal_conductivity)

/obj/machinery/door/proc/autoclose()
	if(GC_DESTROYED(src)) // The door may have been deleted while waiting to close.
		return
	var/obj/machinery/door/airlock/A = src
	if(!A.density && !A.operating && !A.locked && !A.welded && A.autoclose)
		close()

/obj/machinery/door/Move(new_loc, new_dir)
	update_nearby_tiles()
	. = ..()
	if(width > 1)
		if(dir in list(EAST, WEST))
			bound_width = width * world.icon_size
			bound_height = world.icon_size
		else
			bound_width = world.icon_size
			bound_height = width * world.icon_size

	update_nearby_tiles()

/obj/machinery/door/morgue
	icon = 'icons/obj/doors/morgue.dmi'