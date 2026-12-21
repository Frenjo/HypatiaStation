/obj/structure/lattice
	desc = "A lightweight support lattice."
	name = "lattice"
	icon_state = "latticefull"
	density = FALSE
	anchored = TRUE
	layer = 2.3 //under pipes
	//	flags = CONDUCT

/obj/structure/lattice/initialise()
	. = ..()
///// Z-Level Stuff
	if(!isspace(loc) && !isopenspace(loc))
		return INITIALISE_QDEL
///// Z-Level Stuff

	for(var/obj/structure/lattice/other in loc)
		if(other != src)
			qdel(other)

	icon = 'icons/obj/structures/smoothlattice.dmi'
	icon_state = "latticeblank"
	updateOverlays()

	for(var/dir in GLOBL.cardinal)
		var/obj/structure/lattice/L
		if(locate(/obj/structure/lattice, get_step(src, dir)))
			L = locate(/obj/structure/lattice, get_step(src, dir))
			L.updateOverlays()

/obj/structure/lattice/Destroy()
	for(var/dir in GLOBL.cardinal)
		var/obj/structure/lattice/L
		if(locate(/obj/structure/lattice, get_step(src, dir)))
			L = locate(/obj/structure/lattice, get_step(src, dir))
			L.updateOverlays(loc)
	return ..()

/obj/structure/lattice/blob_act()
	qdel(src)
	return

/obj/structure/lattice/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			qdel(src)
			return
		if(EX_ACT_LIGHT)
			return
		else
	return

/obj/structure/lattice/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(tool, user, src, message = SPAN_INFO("Slicing lattice joints...")))
			new /obj/item/stack/rods(loc)
			qdel(src)
		return TRUE

	return ..()

/obj/structure/lattice/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/stack/tile/metal/grey))
		var/turf/T = GET_TURF(src)
		I.handle_attack(T, user) //BubbleWrap - hand this off to the underlying turf instead
		return TRUE

	return ..()

/obj/structure/lattice/proc/updateOverlays()
	//if(!(isspace(src.loc)))
	//	del(src)
	spawn(1)
		overlays = list()

		var/dir_sum = 0

		for(var/direction in GLOBL.cardinal)
			if(locate(/obj/structure/lattice, get_step(src, direction)))
				dir_sum += direction
			else
				if(!isspace(get_step(src, direction)))
					dir_sum += direction

		icon_state = "lattice[dir_sum]"