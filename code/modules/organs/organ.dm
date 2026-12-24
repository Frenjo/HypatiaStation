/*
 * Organs
 *
 * These are kept inside of whoever they belong to, but aren't something that they're carrying.
 * See is_own_organ() for telling them apart from anything that is.
 */
/obj/item/organ
	germ_level = 0 // The germs inside of the organ, this is bad if it's greater than INFECTION_LEVEL_ONE.

	var/organ_tag = null // Which organ this is, as used by organs_by_name, internal_organs_by_name and has_organ.
	var/parent_organ = null // The tag of the limb that this is attached to or inside of, if there is one.
	var/mob/living/carbon/human/owner = null // Whoever we're inside of, or null if we've been taken out.

/obj/item/organ/Destroy()
	remove()
	STOP_PROCESSING(PCobj, src)
	forceMove(null) // Otherwise our old owner would try to drop us.
	return ..()

// Makes us work as a part of somebody who we're already inside of.
/obj/item/organ/proc/attach(mob/living/carbon/human/new_owner)
	owner = new_owner

// Detaches us from our owner, such as when a brain is removed in surgery.
// This doesn't move us anywhere, so we should be moved or deleted afterwards.
/obj/item/organ/proc/remove()
	owner = null

//Handles chem traces
/mob/living/carbon/human/proc/handle_trace_chems()
	//New are added for reagents to random organs.
	for_no_type_check(var/datum/reagent/A, reagents.reagent_list)
		var/obj/item/organ/external/O = pick(organs)
		O.trace_chemicals[A.name] = 100


//Adds autopsy data for used_weapon.
/obj/item/organ/external/proc/add_autopsy_data(used_weapon, damage)
	var/datum/autopsy_data/W = autopsy_data[used_weapon]
	if(!W)
		W = new()
		W.weapon = used_weapon
		autopsy_data[used_weapon] = W

	W.hits += 1
	W.damage += damage
	W.time_inflicted = world.time

/mob/living/carbon/human/var/list/organs = list()
/mob/living/carbon/human/var/list/organs_by_name = list() // map organ names to organs
/mob/living/carbon/human/var/list/internal_organs_by_name = list() // so internal organs have less ickiness too


// Returns the hand that this is using at the moment, or null if it doesn't have any organs.
/mob/proc/get_active_hand_organ()
	RETURN_TYPE(/obj/item/organ/external)
	return null

/mob/living/carbon/human/get_active_hand_organ()
	return organs_by_name[hand ? "l_hand" : "r_hand"]

// Takes care of organ related updates, such as broken and missing limbs
/mob/living/carbon/human/proc/handle_organs()
	number_wounds = 0
	var/leg_tally = 2
	var/force_process = 0
	var/damage_this_tick = getBruteLoss() + getFireLoss() + getToxLoss()
	if(damage_this_tick > last_dam)
		force_process = 1
	last_dam = damage_this_tick
	if(force_process)
		bad_external_organs.Cut()
		for(var/obj/item/organ/external/Ex in organs)
			bad_external_organs += Ex

	//processing internal organs is pretty cheap, do that first.
	for(var/obj/item/organ/internal/I in internal_organs)
		I.process()
	handle_missing_organs()

	if(!force_process && !length(bad_external_organs))
		return

	for(var/obj/item/organ/external/E in bad_external_organs)
		if(!E)
			continue
		if(!E.need_process())
			bad_external_organs -= E
			continue
		else
			E.process()
			number_wounds += E.number_wounds
			if(E.owner != src) // It's just come off.
				continue

			if(!lying && world.time - l_move_time < 15)
			//Moving around with fractured ribs won't do you any good
				if(E.is_broken() && E.internal_organs && prob(15))
					var/obj/item/organ/internal/I = pick(E.internal_organs)
					custom_pain("You feel broken bones moving in your [E.display_name]!", 1)
					I.take_damage(rand(3, 5))

				//Moving makes open wounds get infected much faster
				if(length(E.wounds))
					for(var/datum/wound/W in E.wounds)
						if(W.infection_check())
							W.germ_level += 1

			if((E.organ_tag in list("l_leg", "l_foot", "r_leg", "r_foot")) && !lying)
				if(!E.is_usable() || E.is_malfunctioning() || (E.is_broken() && !(E.status & ORGAN_SPLINTED)))
					leg_tally--			// let it fail even if just foot&leg

	// Standing is poor, unless we're sitting on something.
	if(leg_tally <= 0 && !is_paralysed() && !(lying || resting || buckled) && prob(5))
		if(isnull(species) || !HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_PAIN))
			emote("scream")
		emote("collapse")
		Paralyse(10, TRUE)

	//Check arms and legs for existence
	can_stand = 2 //can stand on both legs
	var/obj/item/organ/external/E = organs_by_name["l_foot"]
	if(E.status & ORGAN_DESTROYED)
		can_stand--

	E = organs_by_name["r_foot"]
	if(E.status & ORGAN_DESTROYED)
		can_stand--
