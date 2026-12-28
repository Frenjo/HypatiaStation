/****************************************************
				INTERNAL ORGANS
****************************************************/

/mob/living/carbon/var/list/internal_organs = list()

/obj/item/organ/internal
	name = "organ"
	desc = "It looks like it belongs inside of somebody."
	icon = 'icons/obj/organs.dmi'

	w_class = WEIGHT_CLASS_TINY
	throwforce = 1
	throw_speed = 3
	throw_range = 5
	origin_tech = alist(/decl/tech/biotech = 2)
	attack_verb = list("attacked", "slapped", "whacked")

	parent_organ = "chest"

	var/organ_function = null // The /decl/organ_function typepath of what this does for its owner, if it does anything.
	var/cut_away = FALSE // Whether we've been cut away from our owner by surgery, which stops us from working.
	var/damage = 0 // amount of damage to the organ
	var/min_bruised_damage = 10
	var/min_broken_damage = 30
	var/robotic = 0 //For being a robot
	var/mechanical_type = null // The typepath of the mechanical organ that this looks like after being mechanised, if there is one.
	var/emp_hardened = FALSE // Whether EMPs do less damage to this than to other mechanical organs, for anything that its owner can't do without.
	var/decays = TRUE // Whether this goes bad outside of a living body. Mechanical organs never do.
	var/decay_ticks = 0 // How many ticks we've been decaying for since it last did any damage.

/obj/item/organ/internal/proc/rejuvenate()
	damage = 0
	decay_ticks = 0

/obj/item/organ/internal/proc/is_bruised()
	return damage >= min_bruised_damage

/obj/item/organ/internal/proc/is_broken()
	return damage >= min_broken_damage

// Returns TRUE if we're able to do our job.
/obj/item/organ/internal/proc/is_working()
	return !cut_away && !is_broken()

// Making one inside of somebody attaches it to them.
/obj/item/organ/internal/New(atom/new_loc)
	. = ..()
	if(ishuman(new_loc))
		attach(new_loc)
		match_species()
	else if(can_decay())
		START_PROCESSING(PCobj, src)

/obj/item/organ/internal/attach(mob/living/carbon/human/new_owner)
	. = ..()
	owner.internal_organs += src
	var/obj/item/organ/external/parent = owner.organs_by_name[parent_organ]
	LAZYADD(parent.internal_organs, src)
	owner.internal_organs_by_name[organ_tag] = src
	if(isnotnull(organ_function))
		owner.internal_organs_by_function[organ_function] = src

// Makes us look like our owner's species grew us. Organs which came from somebody else shouldn't use this.
/obj/item/organ/internal/proc/match_species()
	if(robotic < 2)
		icon = owner.species?.organs_icon || initial(icon)

// Puts us inside of somebody, in place of any organ of the same kind that they've already got.
/obj/item/organ/internal/proc/insert_into(mob/living/carbon/human/new_owner)
	qdel(new_owner.internal_organs_by_name[organ_tag])
	STOP_PROCESSING(PCobj, src)
	forceMove(new_owner)
	attach(new_owner)

// Returns the area that somebody has to be operated on in to reach us.
/obj/item/organ/internal/proc/get_surgery_zone()
	return parent_organ

/obj/item/organ/internal/remove()
	if(isnull(owner))
		return
	var/obj/item/organ/external/E = owner.organs_by_name[parent_organ]
	if(isnotnull(E))
		E.internal_organs -= src
		if(!length(E.internal_organs))
			E.internal_organs = null
	owner.internal_organs -= src
	if(owner.internal_organs_by_name[organ_tag] == src)
		owner.internal_organs_by_name -= organ_tag
	if(isnotnull(organ_function) && owner.internal_organs_by_function[organ_function] == src)
		owner.internal_organs_by_function -= organ_function
	. = ..()
	cut_away = FALSE
	if(can_decay())
		START_PROCESSING(PCobj, src)

/obj/item/organ/internal/on_taken_out()
	if(robotic < 2)
		..()

// This is called by handle_organs() while we're inside of somebody, or by the object process while we're not.
/obj/item/organ/internal/process()
	if(isnull(owner))
		return process_loose()

	//Process infections
	if(!germ_level)
		return

	if(robotic >= 2)	//TODO make robotic internal and external organs separate types of organ instead of a flag
		germ_level = 0
		return

	var/antibiotics = owner.reagents.get_reagent_amount(/datum/reagent/spaceacillin)

	if(germ_level > 0 && antibiotics > 5)
		if(prob(4 * antibiotics))
			germ_level--
		if(antibiotics > 30)
			germ_level--

	if(germ_level >= INFECTION_LEVEL_ONE / 2)
		if(prob(round(germ_level / 6)))	//aiming for germ level to go from ambient to INFECTION_LEVEL_TWO in an average of 15 minutes
			germ_level++
		if(prob(1))
			take_damage(1, silent = 0)

	if(germ_level >= INFECTION_LEVEL_TWO)
		var/obj/item/organ/external/parent = owner.get_organ(parent_organ)
		if(parent.germ_level < germ_level && (parent.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30)))
			parent.germ_level++

		if(prob(5))	//about once every 20 seconds
			take_damage(1, silent = prob(30))

/obj/item/organ/internal/proc/take_damage(amount, silent = 0)
	if(src.robotic == 2)
		src.damage += (amount * 0.8)
	else
		src.damage += amount

	if(isnull(owner)) // Nobody's there to feel it.
		return
	var/obj/item/organ/external/parent = owner.get_organ(parent_organ)
	if(!silent)
		owner.custom_pain("Something inside your [parent.display_name] hurts a lot.", 1)

// Returns how well we pump blood, from 0 to 1. This only matters if that's our function.
/obj/item/organ/internal/proc/get_blood_flow()
	if(is_broken())
		return 0.3
	if(is_bruised())
		return 0.6
	return damage > 1 ? 0.8 : 1

/obj/item/organ/internal/emp_act(severity)
	if(emp_hardened)
		take_damage(severity == 1 ? rand(5, 15) : rand(2, 6))
		return

	switch(robotic)
		if(0)
			return
		if(1)
			switch(severity)
				if(1.0)
					take_damage(20, 0)
					return
				if(2.0)
					take_damage(7, 0)
					return
				if(3.0)
					take_damage(3, 0)
					return
		if(2)
			switch(severity)
				if(1.0)
					take_damage(40, 0)
					return
				if(2.0)
					take_damage(15, 0)
					return
				if(3.0)
					take_damage(10, 0)
					return

/obj/item/organ/internal/proc/mechanize() //Being used to make robutt hearts, etc
	robotic = 2
	germ_level = 0
	if(isnull(mechanical_type))
		return
	var/obj/item/organ/internal/mechanical_organ = mechanical_type
	name = initial(mechanical_organ.name)
	desc = initial(mechanical_organ.desc)
	icon = initial(mechanical_organ.icon)
	icon_state = initial(mechanical_organ.icon_state)

// Returns TRUE if we're a mechanical organ which works just as well as the provided organ typepath would.
/obj/item/organ/internal/proc/can_stand_in_for(obj/item/organ/internal/organ_type)
	if(robotic < 2 || isnull(organ_type))
		return FALSE
	return istype(src, organ_type) || (isnotnull(mechanical_type) && mechanical_type == initial(organ_type.mechanical_type))

/obj/item/organ/internal/proc/mechassist() //Used to add things like pacemakers, etc
	if(robotic >= 2) // It's already mechanical.
		return
	robotic = 1
	min_bruised_damage = 15
	min_broken_damage = 35

/****************************************************
				INTERNAL ORGANS DEFINES
****************************************************/

/obj/item/organ/internal/heart
	name = "heart"
	organ_tag = "heart"
	organ_function = /decl/organ_function/circulation
	desc = "It's still warm."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "heart-on"
	parent_organ = "chest"
	mechanical_type = /obj/item/organ/internal/heart/mechanical


/obj/item/organ/internal/lungs
	name = "lungs"
	organ_tag = "lungs"
	organ_function = /decl/organ_function/breathing
	desc = "A pair of lungs. They look rather deflated."
	gender = PLURAL
	icon_state = "lungs"
	parent_organ = "chest"
	mechanical_type = /obj/item/organ/internal/lungs/mechanical

/obj/item/organ/internal/lungs/process()
	. = ..()
	if(isnull(owner))
		return
	if(is_bruised())
		if(prob(2))
			spawn owner?.emote("me", 1, "coughs up blood!")
			owner.drip(10)
		if(prob(4))
			spawn owner?.emote("me", 1, "gasps for air!")
			owner.losebreath += 15


/obj/item/organ/internal/liver
	name = "liver"
	organ_tag = "liver"
	organ_function = /decl/organ_function/detoxification
	desc = "It's best kept away from the bar."
	icon_state = "liver"
	parent_organ = "chest"
	mechanical_type = /obj/item/organ/internal/liver/mechanical
	var/process_accuracy = 10

/obj/item/organ/internal/liver/process()
	. = ..()
	if(isnull(owner))
		return
	if(owner.life_tick % process_accuracy == 0)
		if(src.damage < 0)
			src.damage = 0

		//High toxins levels are dangerous
		if(owner.getToxLoss() >= 60 && !owner.reagents.has_reagent(/datum/reagent/dylovene))
			//Healthy liver suffers on its own
			if(src.damage < min_broken_damage)
				src.damage += 0.2 * process_accuracy
			//Damaged one shares the fun
			else
				var/obj/item/organ/internal/O = pick(owner.internal_organs)
				O.damage += 0.2  * process_accuracy

		//Detox can heal small amounts of damage
		if(src.damage && src.damage < src.min_bruised_damage && owner.reagents.has_reagent(/datum/reagent/dylovene))
			src.damage -= 0.2 * process_accuracy

		// Damaged liver means some chemicals are very dangerous
		if(src.damage >= src.min_bruised_damage)
			owner.suffer_unfiltered_reagents(process_accuracy)

// Hurts us for having any reagents that our liver would normally deal with.
/mob/living/carbon/human/proc/suffer_unfiltered_reagents(accuracy)
	for_no_type_check(var/datum/reagent/R, reagents.reagent_list)
		// Ethanol and all drinks are bad
		if(istype(R, /datum/reagent/ethanol))
			adjustToxLoss(0.1 * accuracy)

		// Can't cope with toxins at all
		if(istype(R, /datum/reagent/toxin))
			adjustToxLoss(0.3 * accuracy)


/obj/item/organ/internal/kidney
	name = "kidney"
	organ_tag = "kidneys"
	organ_function = /decl/organ_function/filtration
	desc = "They usually come in pairs."
	icon_state = "kidneys"
	parent_organ = "chest"
	mechanical_type = /obj/item/organ/internal/kidney/mechanical


/obj/item/organ/internal/eyes
	name = "eyes"
	organ_tag = "eyes"
	organ_function = /decl/organ_function/sight
	desc = "They seem to follow you around the room."
	gender = PLURAL
	icon_state = "eyes"
	parent_organ = "head"
	mechanical_type = /obj/item/organ/internal/eyes/mechanical

	var/darksight = 2 // How many tiles away these can see in the dark.
	var/flash_protection = 0 // How well these cope with bright lights by themselves, see eyecheck().

/obj/item/organ/internal/eyes/process() //Eye damage replaces the old eye_stat var.
	. = ..()
	if(isnull(owner))
		return
	if(is_bruised())
		owner.set_blurriness(20)
	if(is_broken())
		owner.set_blindness(20)

/obj/item/organ/internal/eyes/get_surgery_zone()
	return "eyes"

// Mechanical eyes all see the same, no matter who had them fitted.
/obj/item/organ/internal/eyes/mechanize()
	. = ..()
	darksight = /obj/item/organ/internal/eyes/mechanical::darksight
	flash_protection = /obj/item/organ/internal/eyes/mechanical::flash_protection

/obj/item/organ/internal/eyes/soghun
	desc = "They have narrow pupils, which open up a little in the dark."
	icon = 'icons/mob/human_races/organs/soghun.dmi'
	darksight = 3

/obj/item/organ/internal/eyes/tajaran
	desc = "They shine when they catch the light, and are made for seeing in the dark."
	icon = 'icons/mob/human_races/organs/tajaran.dmi'
	darksight = 8

/obj/item/organ/internal/eyes/shadow
	name = "burning red eyes"
	desc = "Even without their shadowy owner, looking at these eyes gives you a sense of dread."
	icon_state = "burning_eyes"
	darksight = 8
	flash_protection = -1


/obj/item/organ/internal/appendix
	name = "appendix"
	organ_tag = "appendix"
	desc = "An appendix which looks perfectly healthy."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "appendix"
	parent_organ = "groin"

	var/food_type = /obj/item/reagent_holder/food/snacks/appendix // The typepath of the food that this becomes when somebody eats it.

// Taking this out cures any appendicitis.
/obj/item/organ/internal/appendix/remove()
	for(var/datum/disease/appendicitis/appendicitis in owner?.viruses)
		appendicitis.cure()
		name = "inflamed appendix"
		desc = "An appendix which appears to be inflamed."
		icon_state = "appendixinflamed"
		food_type = /obj/item/reagent_holder/food/snacks/appendix/inflamed
	. = ..()

// These have always been edible, somehow.
/obj/item/organ/internal/appendix/attack(mob/M, mob/user, def_zone)
	var/obj/item/reagent_holder/food/snacks/appendix/food = new food_type(GET_TURF(user))
	user.drop_from_inventory(src)
	user.put_in_hands(food)
	food.attack(M, user, def_zone)
	qdel(src)
