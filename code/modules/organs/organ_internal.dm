/****************************************************
				INTERNAL ORGANS
****************************************************/

/mob/living/carbon/var/list/internal_organs = list()

// These are kept inside of whoever they belong to, but aren't something that they're carrying.
// See is_own_organ() for telling them apart from anything that is.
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

	germ_level = 0 // The germs inside of the organ, this is bad if it's greater than INFECTION_LEVEL_ONE.

	var/organ_tag = null // Which organ this is, as used by has_organ and internal_organs_by_name.
	var/mob/living/carbon/human/owner = null // Whoever we're inside of, or null if we've been taken out.
	var/cut_away = FALSE // Whether we've been cut away from our owner by surgery, which stops us from working.
	var/damage = 0 // amount of damage to the organ
	var/min_bruised_damage = 10
	var/min_broken_damage = 30
	var/parent_organ = "chest"
	var/robotic = 0 //For being a robot
	var/mechanical_type = null // The typepath of the mechanical organ that this looks like after being mechanised, if there is one.
	var/decays = TRUE // Whether this goes bad outside of a living body. Mechanical organs never do.
	var/decay_ticks = 0 // How many ticks we've been decaying for since it last did any damage.

/obj/item/organ/internal/proc/rejuvenate()
	damage = 0
	decay_ticks = 0

/obj/item/organ/internal/proc/is_bruised()
	return damage >= min_bruised_damage

/obj/item/organ/internal/proc/is_broken()
	return damage >= min_broken_damage

// Making one inside of somebody attaches it to them.
/obj/item/organ/internal/New(atom/new_loc)
	. = ..()
	if(ishuman(new_loc))
		attach(new_loc)
	else if(can_decay())
		START_PROCESSING(PCobj, src)

/obj/item/organ/internal/Destroy()
	remove()
	STOP_PROCESSING(PCobj, src)
	forceMove(null) // Otherwise our old owner would try to drop us.
	return ..()

/obj/item/organ/internal/proc/attach(mob/living/carbon/human/new_owner)
	owner = new_owner
	owner.internal_organs += src
	var/datum/organ/external/parent = owner.organs_by_name[parent_organ]
	LAZYADD(parent.internal_organs, src)
	owner.internal_organs_by_name[organ_tag] = src

// Puts us inside of somebody, in place of any organ of the same kind that they've already got.
/obj/item/organ/internal/proc/insert_into(mob/living/carbon/human/new_owner)
	qdel(new_owner.internal_organs_by_name[organ_tag])
	STOP_PROCESSING(PCobj, src)
	forceMove(new_owner)
	attach(new_owner)

// Returns the area that somebody has to be operated on in to reach us.
/obj/item/organ/internal/proc/get_surgery_zone()
	return parent_organ

// Detaches us from our owner, such as when a brain is removed in surgery.
// This doesn't move us anywhere, so we should be moved or deleted afterwards.
/obj/item/organ/internal/proc/remove()
	if(isnull(owner))
		return
	var/datum/organ/external/E = owner.organs_by_name[parent_organ]
	if(isnotnull(E))
		E.internal_organs -= src
		if(!length(E.internal_organs))
			E.internal_organs = null
	owner.internal_organs -= src
	if(owner.internal_organs_by_name[organ_tag] == src)
		owner.internal_organs_by_name -= organ_tag
	owner = null
	cut_away = FALSE
	if(can_decay())
		START_PROCESSING(PCobj, src)

// This is called by handle_organs() while we're inside of somebody, or by the object process while we're not.
/obj/item/organ/internal/process()
	if(isnull(owner))
		if(is_rotten())
			return PROCESS_KILL
		if(!is_in_cold_storage())
			decay()
		return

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
		var/datum/organ/external/parent = owner.get_organ(parent_organ)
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
	var/datum/organ/external/parent = owner.get_organ(parent_organ)
	if(!silent)
		owner.custom_pain("Something inside your [parent.display_name] hurts a lot.", 1)

/obj/item/organ/internal/emp_act(severity)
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

/obj/item/organ/internal/proc/mechassist() //Used to add things like pacemakers, etc
	robotic = 1
	min_bruised_damage = 15
	min_broken_damage = 35

/****************************************************
				INTERNAL ORGANS DEFINES
****************************************************/

/obj/item/organ/internal/heart
	name = "heart"
	organ_tag = "heart"
	desc = "It's still warm."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "heart-on"
	parent_organ = "chest"
	mechanical_type = /obj/item/organ/internal/heart/mechanical


/obj/item/organ/internal/lungs
	name = "lungs"
	organ_tag = "lungs"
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
	desc = "They usually come in pairs."
	icon_state = "kidneys"
	parent_organ = "chest"
	mechanical_type = /obj/item/organ/internal/kidney/mechanical


/obj/item/organ/internal/eyes
	name = "eyes"
	organ_tag = "eyes"
	desc = "They seem to follow you around the room."
	gender = PLURAL
	icon_state = "eyes"
	parent_organ = "head"
	mechanical_type = /obj/item/organ/internal/eyes/mechanical

/obj/item/organ/internal/eyes/process() //Eye damage replaces the old eye_stat var.
	. = ..()
	if(isnull(owner))
		return
	if(is_bruised())
		owner.eye_blurry = 20
	if(is_broken())
		owner.eye_blind = 20

/obj/item/organ/internal/eyes/get_surgery_zone()
	return "eyes"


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

/****************************************************
				MISSING ORGANS
****************************************************/

// Returns TRUE if our species needs the provided organ and we don't have a working one, as it's been cut away or removed.
/mob/living/carbon/human/proc/lacks_organ(organ_tag)
	if(isnull(species.has_organ[organ_tag]))
		return FALSE
	var/obj/item/organ/internal/organ = internal_organs_by_name[organ_tag]
	return isnull(organ) || organ.cut_away

// Missing hearts are handled by handle_blood(), and missing lungs by breathe().
/mob/living/carbon/human/proc/handle_missing_organs()
	if(lacks_organ("eyes"))
		eye_blind = max(eye_blind, 2)

	// Without anything to filter them, toxins slowly build up in our blood.
	if(life_tick % 10 == 0)
		if(lacks_organ("kidneys"))
			adjustToxLoss(2)
		if(lacks_organ("liver"))
			adjustToxLoss(2)
			suffer_unfiltered_reagents(10)