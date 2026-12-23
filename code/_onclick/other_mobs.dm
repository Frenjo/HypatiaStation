/*
	Humans:
	Adds an exception for gloves, to allow special glove types like the ninja ones.

	Otherwise pretty standard.
*/
/mob/living/carbon/human/UnarmedAttack(atom/A, proximity)
	var/obj/item/clothing/gloves/G = gloves // not typecast specifically enough in defines

	// Special glove functions:
	// If the gloves do anything, have them return 1 to stop
	// normal attack_hand() here.
	if(proximity && istype(G) && G.Touch(A, 1))
		return

	if(!ismob(A) && is_lesser_form()) // They use objects the same way that primitives do.
		A.attack_paw(src)
		return

	A.attack_hand(src)

/atom/proc/attack_hand(mob/user)
	return

/mob/living/carbon/human/RestrainedClickOn(atom/A)
	if(is_lesser_form())
		bite_while_restrained(A)

/mob/living/carbon/human/RangedAttack(atom/A)
	if(isnull(gloves) && !length(mutations))
		return

	var/obj/item/clothing/gloves/G = gloves
	if((LASER in mutations) && a_intent == INTENT_HARM)
		LaserEyes(A) // moved into a proc below

	else if(istype(G) && G.Touch(A, 0)) // for magic gloves
		return

	else if(MUTATION_TELEKINESIS in mutations)
		switch(get_dist(src, A))
			if(1 to 5) // not adjacent may mean blocked by window
				next_move += 2
			if(5 to 7)
				next_move += 5
			if(8 to 15)
				next_move += 10
			if(16 to 128)
				return
		A.attack_tk(src)

/*
	Animals & All Unspecified
*/
/mob/living/UnarmedAttack(atom/A)
	A.attack_animal(src)

/atom/proc/attack_animal(mob/user)
	return

/mob/living/RestrainedClickOn(atom/A)
	return

/*
	Primitives
*/
/mob/living/carbon/primitive/UnarmedAttack(atom/A)
	A.attack_paw(src)

/atom/proc/attack_paw(mob/user)
	return

/*
	Monkey RestrainedClickOn() was apparently the
	one and only use of all of the restrained click code
	(except to stop you from doing things while handcuffed);
	moving it here instead of various hand_p's has simplified
	things considerably
*/
/mob/living/carbon/primitive/RestrainedClickOn(atom/A)
	bite_while_restrained(A)

/mob/living/carbon/proc/bite_while_restrained(atom/A)
	if(a_intent != INTENT_HARM || !isliving(A) || !A.Adjacent(src))
		return
	if(istype(wear_mask, /obj/item/clothing/mask/muzzle))
		return
	var/mob/living/carbon/ML = A
	var/dam_zone = ran_zone(pick("chest", "l_hand", "r_hand", "l_leg", "r_leg"))
	var/armor = ML.run_armor_check(dam_zone, "melee")
	if(prob(75))
		ML.apply_damage(rand(1, 3), BRUTE, dam_zone, armor)
		visible_message(SPAN_DANGER("[name] has bit [ML]!"))
		if(armor >= 2)
			return
		if(ML.is_lesser_form())
			spread_jungle_fever(ML)
	else
		visible_message(SPAN_DANGER("[src] has attempted to bite [ML]!"))

/*
	Aliens
	Defaults to same as monkey in most places
*/
// Babby aliens
/mob/living/carbon/alien/RestrainedClickOn(atom/A)
	return

/*
	Slimes
	Nothing happening here
*/
/mob/living/simple/slime/UnarmedAttack(atom/A)
	A.attack_slime(src)

/atom/proc/attack_slime(mob/user)
	return

/mob/living/simple/slime/RestrainedClickOn(atom/A)
	return

/*
	New Players:
	Have no reason to click on anything at all.
*/
/mob/dead/new_player/ClickOn()
	return