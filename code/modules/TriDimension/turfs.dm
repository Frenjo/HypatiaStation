/turf/open/floor/open
	name = "open space"
	icon_state = "black"

	density = FALSE

	intact = 0
	pathweight = 100000 //Seriously, don't try and path over this one numbnuts

	var/icon/darkoverlays = null
	var/turf/floorbelow
	var/list/overlay_references

/turf/open/floor/open/initialise()
	. = ..()
	getbelow()

/turf/open/floor/open/Enter(atom/movable/enterer)
	if(..()) //TODO make this check if gravity is active (future use) - Sukasa
		spawn(1)
			// only fall down in defined areas (read: areas with artificial gravitiy)
			if(isnull(floorbelow)) //make sure that there is actually something below
				if(!getbelow())
					return
			if(enterer)
				var/area/areacheck = GET_AREA(src)
				var/blocked = FALSE
				var/soft = FALSE
				for_no_type_check(var/atom/movable/mover, floorbelow.contents)
					if(mover.density)
						blocked = TRUE
						break
					if(istype(mover, /obj/machinery/atmospherics/pipe/zpipe/up) && istype(enterer, /obj/item/pipe))
						blocked = TRUE
						break
					if(istype(mover, /obj/structure/disposalpipe/up) && istype(enterer, /obj/item/pipe))
						blocked = TRUE
						break
					if(istype(mover, /obj/structure/multiz/stairs))
						soft = TRUE
						//dont break here, since we still need to be sure that it isnt blocked

				if(soft || (!blocked && !(istype(areacheck, world.area))))
					enterer.Move(floorbelow)
					if(!soft && ishuman(enterer))
						var/mob/living/carbon/human/H = enterer
						var/damage = 5
						H.apply_damage(min(rand(-damage, damage), 0), BRUTE, "head")
						H.apply_damage(min(rand(-damage, damage), 0), BRUTE, "chest")
						H.apply_damage(min(rand(-damage, damage), 0), BRUTE, "l_leg")
						H.apply_damage(min(rand(-damage, damage), 0), BRUTE, "r_leg")
						H.apply_damage(min(rand(-damage, damage), 0), BRUTE, "l_arm")
						H.apply_damage(min(rand(-damage, damage), 0), BRUTE, "r_arm")
						H.apply_effect(2, WEAKEN)
						H.updatehealth()
	return ..()

// override to make sure nothing is hidden
/turf/open/floor/open/levelupdate()
	for(var/obj/O in src)
		if(O.level == 1)
			O.hide(0)

//overwrite the attack_tool of space to transform it to openspace if necessary
/turf/space/attack_tool(obj/item/tool, mob/user)
	if(iscable(tool) && can_build_on && hasbelow())
		var/turf/open/floor/open/W = change_turf(/turf/open/floor/open)
		tool.handle_attack(W, user)
		return TRUE
	return ..()

/turf/open/floor/open/ex_act(severity)
	// cant destroy empty space with an ordinary bomb
	return

/turf/open/floor/open/attack_tool(obj/item/tool, mob/user)
	if(iscable(tool))
		var/obj/item/stack/cable_coil/cable = tool
		cable.turf_place(src, user)
		return TRUE
	return ..()

/turf/open/floor/open/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/stack/rods))
		var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
		if(isnotnull(L))
			return TRUE
		var/obj/item/stack/rods/R = I
		to_chat(user, SPAN_INFO("Constructing support lattice..."))
		playsound(src, 'sound/weapons/melee/genhit.ogg', 50, 1)
		ReplaceWithLattice()
		R.use(1)
		return TRUE

	if(istype(I, /obj/item/stack/tile/metal/grey))
		var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
		if(isnotnull(L))
			var/obj/item/stack/tile/metal/grey/S = I
			qdel(L)
			playsound(src, 'sound/weapons/melee/genhit.ogg', 50, 1)
			S.build(src)
			S.use(1)
		else
			to_chat(user, SPAN_WARNING("The plating is going to need some support."))
		return TRUE

	return ..()

/turf/open/floor/open/proc/getbelow()
	var/turf/controllerlocation = locate(1, 1, z)
	for(var/obj/effect/landmark/zcontroller/controller in controllerlocation)
		// check if there is something to draw below
		if(!controller.down)
			change_turf(get_base_turf_by_area(src))
			return FALSE
		else
			floorbelow = locate(x, y, controller.down_target)
			return TRUE
	return TRUE

/turf/proc/hasbelow()
	var/turf/controllerlocation = locate(1, 1, z)
	for(var/obj/effect/landmark/zcontroller/controller in controllerlocation)
		if(controller.down)
			return TRUE
	return FALSE