// Interactions

// Hulks have a chance to break through, and so do species which smash walls if they mean to. Returns TRUE if the user tried to.
/turf/closed/wall/proc/try_smash(mob/user)
	var/is_hulk = (MUTATION_HULK in user.mutations)
	var/decl/species/user_species = user.get_species_instance()
	if(!is_hulk && !(user_species?.smashes_walls && user.a_intent == INTENT_HARM))
		return FALSE

	if(is_hulk)
		usr.say(pick(";RAAAAAAAARGH!", ";HNNNNNNNNNGGGGGGH!", ";GWAAAAAAAARRRHHH!", "NNNNNNNNGGGGGGGGHH!", ";AAAAAAARRRGH!" ))
	if(prob(40))
		to_chat(user, SPAN_INFO("You smash through the wall."))
		dismantle_wall(1)
	else
		to_chat(user, SPAN_INFO("You punch the wall."))
		take_damage(rand(25, 75))
	return TRUE

/turf/closed/wall/attack_paw(mob/user)
	if(try_smash(user))
		return

	return attack_hand(user)

/turf/closed/wall/attack_animal(mob/living/M)
	if(M.wall_smash)
		if(istype(src, /turf/closed/wall/reinforced) && !rotting)
			to_chat(M, SPAN_INFO("This wall is far too strong for you to destroy."))
			return
		else
			if(prob(40) || rotting)
				to_chat(M, SPAN_INFO("You smash through the wall."))
				dismantle_wall(1)
				return
			else
				to_chat(M, SPAN_INFO("You smash against the wall."))
				take_damage(rand(25, 75))
				return

	to_chat(M, SPAN_INFO("You push the wall but nothing happens!"))

/turf/closed/wall/attack_hand(mob/user)
	if(try_smash(user))
		return

	if(rotting)
		to_chat(user, SPAN_INFO("The wall crumbles under your touch."))
		dismantle_wall()
		return

	to_chat(user, SPAN_INFO("You push the wall but nothing happens!"))
	playsound(src, 'sound/weapons/melee/genhit.ogg', 25, 1)
	add_fingerprint(user)

/turf/closed/wall/attack_tool(obj/item/tool, mob/user)
	if(!can_work_on(user, TRUE) || !iswelder(tool))
		return ..()

	var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(rotting)
		if(welder.do_job(tool, user, src, message = SPAN_NOTICE("You burn away the fungi with \the [tool]."), volume = 10))
			for(var/obj/effect/E in src)
				if(E.name == "Wallrot")
					qdel(E)
			rotting = FALSE
		return TRUE

	//THERMITE related stuff. Calls thermitemelt() which handles melting simulated walls and the relevant effects
	if(thermite)
		if(welder.do_job(tool, user, src))
			thermitemelt(user)
		return TRUE

	if(weld(tool, user))
		return TRUE
	return ..()

/turf/closed/wall/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE
	if(!can_work_on(user))
		return FALSE

	if(rotting && (!is_sharp(I) && I.force >= 10 || I.force >= 20))
		to_chat(user, SPAN_NOTICE("\The [src] crumbles away under the force of your [I.name]."))
		crumble()
		return TRUE

	//THERMITE related stuff. Calls thermitemelt() which handles melting simulated walls and the relevant effects
	if(thermite)
		if(istype(I, /obj/item/pickaxe/plasmacutter))
			thermitemelt(user)
			return TRUE

		if(istype(I, /obj/item/melee/energy/blade))
			var/obj/item/melee/energy/blade/EB = I
			EB.spark_system.start()
			to_chat(user, SPAN_NOTICE("You slash \the [src] with \the [EB]; the thermite ignites!"))
			playsound(src, "sparks", 50, 1)
			playsound(src, 'sound/weapons/melee/blade1.ogg', 50, 1)
			thermitemelt(user)
			return TRUE

	if(cut_through(I, user))
		return TRUE

	if(istype(I, /obj/item/apc_frame))
		var/obj/item/apc_frame/AH = I
		AH.try_build(src)
		return TRUE

	if(istype(I, /obj/item/frame))
		var/obj/item/frame/AH = I
		AH.try_build(src)
		return TRUE

	if(istype(I, /obj/item/rust_fuel_compressor_frame))
		var/obj/item/rust_fuel_compressor_frame/AH = I
		AH.try_build(src)
		return TRUE

	if(istype(I, /obj/item/rust_fuel_assembly_port_frame))
		var/obj/item/rust_fuel_assembly_port_frame/AH = I
		AH.try_build(src)
		return TRUE

	//Poster stuff
	if(istype(I, /obj/item/poster))
		place_poster(I, user)
		return TRUE

	return use_other_item(I, user)

// Returns TRUE if the user is able to work on this wall, otherwise tells them why not unless silent is set.
/turf/closed/wall/proc/can_work_on(mob/user, silent = FALSE)
	if(!user.is_advanced_tool_user())
		if(!silent)
			FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
		return FALSE
	return isturf(user.loc) //can't do this stuff whilst inside objects and such

// Makes a rotting wall fall apart.
/turf/closed/wall/proc/crumble()
	dismantle_wall(1)

// Uses a lit welder on the wall, returning TRUE if that did anything.
/turf/closed/wall/proc/weld(obj/item/tool, mob/user)
	var/response = "Dismantle"
	if(damage)
		response = alert(user, "Would you like to repair or dismantle [src]?", "[src]", "Repair", "Dismantle")
		if(user.get_active_hand() != tool || !Adjacent(user))
			return TRUE

	var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(response == "Repair")
		if(welder.do_job(tool, user, src, max(5, damage / 5), SPAN_NOTICE("You start repairing the damage to [src]."), volume = 100))
			to_chat(user, SPAN_NOTICE("You finish repairing the damage to [src]."))
			take_damage(-damage)
		return TRUE

	if(welder.do_job(tool, user, src, 10 SECONDS, SPAN_NOTICE("You begin slicing through the outer plating."), volume = 100) && istype(src, /turf/closed/wall))
		to_chat(user, SPAN_NOTICE("You remove the outer plating."))
		dismantle_wall()
	return TRUE

// Cuts through the wall with a plasma cutter, diamond drill or energy blade, returning TRUE if the item is one of those.
/turf/closed/wall/proc/cut_through(obj/item/I, mob/user)
	var/delay
	var/start_message
	if(istype(I, /obj/item/pickaxe/plasmacutter))
		delay = 6 SECONDS
		start_message = "You begin slicing through the outer plating."
		playsound(src, 'sound/items/Welder.ogg', 100, 1)
	else if(istype(I, /obj/item/pickaxe/drill/diamond))
		delay = 6 SECONDS
		start_message = "You begin to drill though the wall."
	else if(istype(I, /obj/item/melee/energy/blade))
		var/obj/item/melee/energy/blade/EB = I
		delay = 7 SECONDS
		start_message = "You stab \the [EB] into the wall and begin to slice it apart."
		EB.spark_system.start()
		playsound(src, "sparks", 50, 1)
	else
		return FALSE

	if(material?.type == /decl/material/diamond) // Oh look, it's tougher
		delay *= 2
	to_chat(user, SPAN_NOTICE(start_message))
	if(!do_after(user, delay, src, bar_over_user = TRUE) || !istype(src, /turf/closed/wall))
		return TRUE

	if(istype(I, /obj/item/pickaxe/plasmacutter))
		to_chat(user, SPAN_NOTICE("You remove the outer plating."))
		dismantle_wall()
		for(var/mob/O in viewers(user, 5))
			O.show_message(
				SPAN_WARNING("The wall was sliced apart by [user]!"), 1,
				SPAN_WARNING("You hear metal being sliced apart."), 2
			)
	else if(istype(I, /obj/item/pickaxe/drill/diamond))
		to_chat(user, SPAN_NOTICE("Your drill tears though the last of the reinforced plating."))
		dismantle_wall()
		for(var/mob/O in viewers(user, 5))
			O.show_message(
				SPAN_WARNING("The wall was drilled through by [user]!"), 1,
				SPAN_WARNING("You hear the grinding of metal."), 2
			)
	else
		var/obj/item/melee/energy/blade/EB = I
		EB.spark_system.start()
		playsound(src, "sparks", 50, 1)
		playsound(src, 'sound/weapons/melee/blade1.ogg', 50, 1)
		dismantle_wall(1)
		for(var/mob/O in viewers(user, 5))
			O.show_message(
				SPAN_WARNING("The wall was sliced apart by [user]!"), 1,
				SPAN_WARNING("You hear metal being sliced apart and sparks flying."), 2
			)
	return TRUE

// Called for anything that isn't used for something else, which just pushes the wall.
/turf/closed/wall/proc/use_other_item(obj/item/I, mob/user)
	attack_hand(user)
	return FALSE