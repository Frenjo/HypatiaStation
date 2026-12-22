//NOT using the existing /obj/machinery/door type, since that has some complications on its own, mainly based on its
//machineryness
/obj/structure/mineral_door
	name = "mineral door"
	icon = 'icons/obj/doors/mineral/mineral_doors.dmi'
	density = TRUE
	anchored = TRUE
	opacity = TRUE

	var/decl/material/material
	var/sound_path = 'sound/effects/stonedoor_openclose.ogg'
	var/state = 0 //closed, 1 == open
	var/isSwitchingStates = 0
	var/hardness = 1
	var/oreAmount = 7

/obj/structure/mineral_door/New(location)
	if(isnotnull(material))
		material = GET_DECL_INSTANCE(material)
	. = ..()
	update_nearby_tiles(need_rebuild = 1)

/obj/structure/mineral_door/Destroy()
	update_nearby_tiles()
	material = null
	return ..()

/obj/structure/mineral_door/Bumped(atom/user)
	..()
	if(!state)
		return TryToSwitchState(user)
	return

/obj/structure/mineral_door/attack_ai(mob/user) //those aren't machinery, they're just big fucking slabs of a mineral
	if(isAI(user)) //so the AI can't open it
		return
	else if(isrobot(user)) //but cyborgs can
		if(get_dist(user, src) <= 1) //not remotely though
			return TryToSwitchState(user)

/obj/structure/mineral_door/attack_paw(mob/user)
	return TryToSwitchState(user)

/obj/structure/mineral_door/attack_hand(mob/user)
	return TryToSwitchState(user)

/obj/structure/mineral_door/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group)
		return FALSE
	if(istype(mover, /obj/effect/beam))
		return !opacity
	return !density

/obj/structure/mineral_door/proc/TryToSwitchState(atom/user)
	if(isSwitchingStates)
		return
	if(ismob(user))
		var/mob/M = user
		if(world.time - user.last_bumped <= 60)
			return //NOTE do we really need that?
		if(M.client)
			if(iscarbon(M))
				var/mob/living/carbon/C = M
				if(!C.handcuffed)
					SwitchState()
			else
				SwitchState()
	else if(ismecha(user))
		SwitchState()

/obj/structure/mineral_door/proc/SwitchState()
	if(state)
		Close()
	else
		Open()

/obj/structure/mineral_door/proc/Open()
	isSwitchingStates = 1
	playsound(loc, sound_path, 100, 1)
	flick("[material.icon_prefix]opening", src)
	sleep(10)
	density = FALSE
	opacity = FALSE
	state = 1
	update_icon()
	isSwitchingStates = 0
	update_nearby_tiles()

/obj/structure/mineral_door/proc/Close()
	isSwitchingStates = 1
	playsound(loc, sound_path, 100, 1)
	flick("[material.icon_prefix]closing", src)
	sleep(10)
	density = TRUE
	opacity = TRUE
	state = 0
	update_icon()
	isSwitchingStates = 0
	update_nearby_tiles()

/obj/structure/mineral_door/update_icon()
	if(state)
		icon_state = "[material.icon_prefix]open"
	else
		icon_state = material.icon_prefix

/obj/structure/mineral_door/attack_tool(obj/item/tool, mob/user)
	if(istype(tool, /obj/item/pickaxe))
		var/obj/item/pickaxe/P = tool
		to_chat(user, SPAN_INFO("You start [P.drill_verb] \the [src]."))
		if(do_after(user, user.start_work(P.dig_time * hardness)))
			to_chat(user, SPAN_INFO("You finish [P.drill_verb] \the [src]."))
			Dismantle()
		return TRUE
	return ..()

/obj/structure/mineral_door/attack_by(obj/item/I, mob/user)
	if(HAS_ITEM_FLAGS(I, ITEM_FLAG_NO_BLUDGEON))
		attack_hand(user)
		return TRUE

	return ..()

/obj/structure/mineral_door/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!.)
		return

	hardness -= W.force / 100
	CheckHardness()

/obj/structure/mineral_door/proc/CheckHardness()
	if(hardness <= 0)
		Dismantle(1)

/obj/structure/mineral_door/proc/Dismantle(devastated = 0)
	if(isnotnull(material.sheet_path))
		var/turf/T = GET_TURF(src)
		if(!devastated)
			for(var/i in 1 to oreAmount)
				new material.sheet_path(T)
		else
			for(var/i in 3 to oreAmount)
				new material.sheet_path(T)
	qdel(src)

/obj/structure/mineral_door/ex_act(severity = EX_ACT_DEVASTATING)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			Dismantle(1)
		if(EX_ACT_HEAVY)
			if(prob(20))
				Dismantle(1)
			else
				hardness--
				CheckHardness()
		if(EX_ACT_LIGHT)
			hardness -= 0.1
			CheckHardness()
	return

/obj/structure/mineral_door/proc/update_nearby_tiles(need_rebuild) //Copypasta from airlock code
	global.PCair?.mark_for_update(GET_TURF(src))