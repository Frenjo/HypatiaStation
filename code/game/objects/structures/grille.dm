/obj/structure/grille
	desc = "A flimsy lattice of metal rods, with screws to secure it to the floor."
	name = "grille"
	icon_state = "grille"
	density = TRUE
	anchored = TRUE
	obj_flags = OBJ_FLAG_CONDUCT
	pressure_resistance = 5*ONE_ATMOSPHERE
	layer = 2.9
	explosion_resistance = 5

	var/health = 10
	var/destroyed = 0


/obj/structure/grille/ex_act(severity)
	qdel(src)

/obj/structure/grille/blob_act()
	qdel(src)

/obj/structure/grille/meteorhit(obj/M)
	qdel(src)


/obj/structure/grille/Bumped(atom/user)
	if(ismob(user)) shock(user, 70)


/obj/structure/grille/attack_paw(mob/user)
	attack_hand(user)

/obj/structure/grille/attack_hand(mob/user)
	playsound(loc, 'sound/effects/grillehit.ogg', 80, 1)

	var/damage_dealt
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.species.can_shred(H))
			damage_dealt = 5
			user.visible_message(SPAN_WARNING("[user] mangles [src]."), SPAN_WARNING("You mangle [src]."), "You hear twisting metal.")

	if(!damage_dealt)
		user.visible_message(SPAN_WARNING("[user] kicks [src]."), SPAN_WARNING("You kick [src]."), "You hear twisting metal.")

	if(shock(user, 70))
		return

	if(user.has_mutation(MUTATION_HULK))
		damage_dealt += 5
	else
		damage_dealt += 1

	health -= damage_dealt
	healthcheck()

/obj/structure/grille/attack_slime(mob/user)
	if(!isslimeadult(user))
		return

	playsound(loc, 'sound/effects/grillehit.ogg', 80, 1)
	user.visible_message(SPAN_WARNING("[user] smashes against [src]."), SPAN_WARNING("You smash against [src]."), "You hear twisting metal.")

	health -= rand(2, 3)
	healthcheck()
	return

/obj/structure/grille/attack_animal(mob/living/simple/M)
	if(M.melee_damage_upper == 0)
		return

	playsound(loc, 'sound/effects/grillehit.ogg', 80, 1)
	M.visible_message(SPAN_WARNING("[M] smashes against [src]."), SPAN_WARNING("You smash against [src]."), "You hear twisting metal.")

	health -= M.melee_damage_upper
	healthcheck()
	return


/obj/structure/grille/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE
	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_GRILLE))
		return TRUE
	else
		if(istype(mover, /obj/projectile))
			return prob(30)
		else
			return !density

/obj/structure/grille/bullet_act(obj/projectile/bullet)
	if(isnull(bullet))
		return
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		health -= bullet.damage * 0.2
		healthcheck()

// Drains the cable underneath, if there is one.
/obj/structure/grille/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	var/obj/structure/cable/cable = locate() in loc
	cable?.attack_ninja(gloves, ninja, suit)
	return TRUE

/obj/structure/grille/attack_tool(obj/item/tool, mob/user)
	if(iswirecutter(tool))
		if(shock(user, 100))
			return TRUE
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, volume = 100))
			new /obj/item/stack/rods(loc, 2)
			qdel(src)
		return TRUE

	if(isscrewdriver(tool) && (isopenturf(loc) || anchored))
		if(shock(user, 90))
			return TRUE
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You have [anchored ? "unfastened the grille from" : "fastened the grille to"] the floor."),
			others_message = SPAN_NOTICE("[user] [anchored ? "unfastens" : "fastens"] the grille."),
			volume = 100
		))
			anchored = !anchored
		return TRUE

	return ..()

/obj/structure/grille/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/stack/sheet/glass))
		place_window(I, user)
		return TRUE

	return ..()

/obj/structure/grille/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!.)
		return

	if(!istype(W, /obj/item/shard) && shock(user, 70)) // Shards are safe to use as they don't conduct.
		return
	take_hit(W.force, W.damtype)

// Exosuits are insulated, so they don't get shocked.
/obj/structure/grille/attack_mecha(obj/mecha/mecha, mob/user)
	take_hit(mecha.force, mecha.damtype)

// Takes damage from being hit with something.
/obj/structure/grille/proc/take_hit(damage, damage_type)
	playsound(src, 'sound/effects/grillehit.ogg', 80, 1)
	switch(damage_type)
		if(BURN)
			health -= damage
		if(BRUTE)
			health -= damage * 0.1
	healthcheck()

// Uses a sheet of glass to put a window on the side of this which faces the user.
/obj/structure/grille/proc/place_window(obj/item/stack/sheet/glass/glass, mob/user)
	var/window_dir = loc == user.loc ? user.dir : get_dir(src, user)
	if(!(window_dir in GLOBL.cardinal)) // Diagonals aren't supposed to work like this.
		to_chat(user, SPAN_NOTICE("You can't reach."))
		return
	if(has_window_facing(window_dir, user))
		return

	var/window_path = istype(glass, /obj/item/stack/sheet/glass/reinforced) ? /obj/structure/window/reinforced : /obj/structure/window/basic
	to_chat(user, SPAN_NOTICE("You start placing the window."))
	if(!do_after(user, 2 SECONDS, src, bar_over_user = TRUE) || GC_DESTROYED(src))
		return
	// A window could have been made while we were waiting.
	if(has_window_facing(window_dir, user) || !glass.use(1))
		return

	var/obj/structure/window/window = new window_path(loc)
	window.set_dir(window_dir)
	window.ini_dir = window_dir
	window.anchored = FALSE
	window.state = 0
	to_chat(user, SPAN_NOTICE("You place \the [window] on \the [src]."))
	window.update_icon()

// Returns TRUE and tells the user if there's already a window facing the provided direction.
/obj/structure/grille/proc/has_window_facing(window_dir, mob/user)
	for(var/obj/structure/window/window in loc)
		if(window.dir == window_dir)
			to_chat(user, SPAN_NOTICE("There is already a window facing this way there."))
			return TRUE
	return FALSE

/obj/structure/grille/proc/healthcheck()
	if(health <= 0)
		if(!destroyed)
			icon_state = "brokengrille"
			density = FALSE
			destroyed = 1
			new /obj/item/stack/rods(loc)

		else
			if(health <= -6)
				new /obj/item/stack/rods(loc)
				qdel(src)
				return
	return

// shock user with probability prb (if all connections & power are working)
// returns TRUE if shocked, FALSE otherwise

/obj/structure/grille/proc/shock(mob/user, prb)
	if(!anchored || destroyed)		// anchored/destroyed grilles are never connected
		return FALSE
	if(!prob(prb))
		return FALSE
	if(!in_range(src, user))//To prevent TK and mech users from getting shocked
		return FALSE
	var/turf/T = GET_TURF(src)
	var/obj/structure/cable/C = T.get_cable_node()
	if(C)
		if(electrocute_mob(user, C, src))
			make_sparks(3, TRUE, src)
			return TRUE
		else
			return FALSE
	return FALSE

/obj/structure/grille/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(!destroyed)
		if(exposed_temperature > T0C + 1500)
			health -= 1
			healthcheck()
	..()

/obj/structure/grille/broken
	icon_state = "brokengrille"
	density = FALSE
	destroyed = TRUE