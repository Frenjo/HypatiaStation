/obj/structure
	icon = 'icons/obj/structures/structures.dmi'
	var/climbable
	var/breakable
	var/parts

/obj/structure/New()
	. = ..()
	if(climbable)
		verbs += /obj/structure/proc/do_climb

/obj/structure/Destroy()
	if(parts)
		new parts(loc)
	return ..()

/obj/structure/attack_hand(mob/user)
	if(breakable)
		if(user.has_mutation(MUTATION_HULK))
			user.say(pick(";RAAAAAAAARGH!", ";HNNNNNNNNNGGGGGGH!", ";GWAAAAAAAARRRHHH!", "NNNNNNNNGGGGGGGGHH!", ";AAAAAAARRRGH!"))
			visible_message(SPAN_DANGER("[user] smashes the [src] apart!"))
			qdel(src)
		else if(ishuman(user))
			var/mob/living/carbon/human/H = user
			if(H.species.can_shred(user))
				visible_message(SPAN_DANGER("[H] slices [src] apart!"))
				qdel(src)
	return ..()

/obj/structure/attack_animal(mob/living/user)
	if(breakable)
		if(user.wall_smash)
			visible_message(SPAN_DANGER("[user] smashes [src] apart!"))
			qdel(src)

/obj/structure/attack_paw(mob/user)
	if(breakable)
		attack_hand(user)

/obj/structure/blob_act()
	if(prob(50))
		qdel(src)

/obj/structure/ex_act(severity)
	destroy_by_explosion(severity)

/obj/structure/meteorhit(obj/O)
	qdel(src)

// Returns TRUE if someone can open or close us, for doors which aren't machines.
/obj/structure/proc/can_push_open(atom/user)
	if(ismecha(user))
		return TRUE
	if(!ismob(user) || world.time - user.last_bumped <= 60) //NOTE do we really need that?
		return FALSE

	var/mob/M = user
	if(isnull(M.client))
		return FALSE
	var/mob/living/carbon/C = M
	return !istype(C) || !C.handcuffed

/obj/structure/proc/do_climb()
	set category = null
	set name = "Climb Structure"
	set desc = "Climbs onto a structure."
	set src in oview(1)

	if(!can_touch(usr) || !climbable)
		return

	usr.visible_message(SPAN_WARNING("[usr] starts climbing onto \the [src]!"))

	if(!do_after(usr, 50))
		return

	usr.forceMove(GET_TURF(src))
	if(GET_TURF(usr) == GET_TURF(src))
		usr.visible_message(SPAN_WARNING("[usr] climbs onto \the [src]!"))

/obj/structure/proc/structure_shaken()
	for(var/mob/living/M in GET_TURF(src))
		if(M.lying)
			return //No spamming this on people.

		M.Weaken(5)
		to_chat(M, SPAN_WARNING("You topple as \the [src] moves under you!"))

		if(prob(25))
			var/damage = rand(15, 30)
			var/mob/living/carbon/human/H = M
			if(!istype(M))
				to_chat(H, SPAN_WARNING("You land heavily!"))
				M.adjustBruteLoss(damage)
				return

			var/obj/item/organ/external/affecting

			switch(pick(list("ankle", "wrist", "head", "knee", "elbow")))
				if("ankle")
					affecting = H.get_organ(pick("l_foot", "r_foot"))
				if("knee")
					affecting = H.get_organ(pick("l_leg", "r_leg"))
				if("wrist")
					affecting = H.get_organ(pick("l_hand", "r_hand"))
				if("elbow")
					affecting = H.get_organ(pick("l_arm", "r_arm"))
				if("head")
					affecting = H.get_organ("head")

			if(affecting)
				to_chat(M, SPAN_WARNING("You land heavily on your [affecting.display_name]!"))
				affecting.take_damage(damage, 0)
				if(affecting.parent)
					affecting.parent.add_autopsy_data("Misadventure", damage)
			else
				to_chat(H, SPAN_WARNING("You land heavily!"))
				H.adjustBruteLoss(damage)

			H.UpdateDamageIcon()
			H.updatehealth()
	return

/obj/structure/proc/can_touch(mob/user)
	if(!user)
		return FALSE
	if(user.is_helpless() || user.is_paralysed() || user.is_sleeping() || user.is_weakened())
		return FALSE
	if(issilicon(user))
		to_chat(user, SPAN_NOTICE("You need hands for this."))
		return FALSE
	return TRUE