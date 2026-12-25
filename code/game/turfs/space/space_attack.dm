/turf/space/attack_paw(mob/user)
	return attack_hand(user)

/turf/space/attack_hand(mob/user)
	user.drag_pulled_towards(src, needs_to_move = FALSE)

/turf/space
	var/can_build_on = TRUE // Whether lattices, plating and open space can be built here.

/turf/space/attack_by(obj/item/I, mob/user)
	if(!can_build_on)
		return ..()

	if(istype(I, /obj/item/stack/rods))
		var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
		if(isnotnull(L))
			return TRUE
		var/obj/item/stack/rods/R = I
		to_chat(user, SPAN_INFO("Constructing support lattice ..."))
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