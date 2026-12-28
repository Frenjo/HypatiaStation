/*
 * Organs
 *
 * These are kept inside of whoever they belong to, but aren't something that they're carrying.
 * See is_own_organ() for telling them apart from anything that is.
 */
/obj/item/organ
	germ_level = 0 // The germs inside of the organ, this is bad if it's greater than INFECTION_LEVEL_ONE.

	var/organ_tag = null // Which organ this is, as used by organs_by_name, internal_organs_by_name and organ_types_by_tag.
	var/parent_organ = null // The tag of the limb that this is attached to or inside of, if there is one.
	var/mob/living/carbon/human/owner = null // Whoever we're inside of, or null if we've been taken out.
	var/nymph_chance = 0 // The percentage chance of us turning into a diona nymph when we're taken out of somebody.

/obj/item/organ/Destroy()
	var/was_inside = isnotnull(owner)
	remove()
	STOP_PROCESSING(PCobj, src)
	if(was_inside)
		forceMove(null) // Otherwise our old owner would try to drop us.
	return ..()

// Makes us work as a part of somebody who we're already inside of.
/obj/item/organ/proc/attach(mob/living/carbon/human/new_owner)
	owner = new_owner

// Detaches us from our owner, such as when a brain is removed in surgery.
// This doesn't move us anywhere, so we should be moved or deleted afterwards.
/obj/item/organ/proc/remove()
	owner = null

// This is called after we've been taken out of somebody or have come off of them, once we've landed somewhere.
/obj/item/organ/proc/on_taken_out()
	if(prob(nymph_chance))
		turn_into_nymph()

/obj/item/organ/proc/turn_into_nymph()
	var/mob/living/carbon/primitive/nymph/new_nymph = new /mob/living/carbon/primitive/nymph(GET_TURF(src))
	new_nymph.request_player()
	qdel(src)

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
/mob/living/carbon/human/var/list/internal_organs_by_function = list() // The organ that does each /decl/organ_function typepath.


// Returns the hand that this is using at the moment, or null if it doesn't have any organs.
/mob/proc/get_active_hand_organ()
	RETURN_TYPE(/obj/item/organ/external)
	return null

/mob/living/carbon/human/get_active_hand_organ()
	return organs_by_name[hand ? "l_hand" : "r_hand"]

// Takes care of organ related updates, such as broken and missing limbs
/mob/living/carbon/human/proc/handle_organs()
	number_wounds = 0
	find_bad_limbs()
	handle_internal_organs()
	if(!length(bad_external_organs))
		return
	handle_limbs()
	update_can_stand()

// If we've been hurt since the last time, then all of our limbs need looking at until they turn out to be fine.
/mob/living/carbon/human/proc/find_bad_limbs()
	var/damage_this_tick = getBruteLoss() + getFireLoss() + getToxLoss()
	if(damage_this_tick > last_dam)
		bad_external_organs.Cut()
		for(var/obj/item/organ/external/limb in organs)
			bad_external_organs += limb
	last_dam = damage_this_tick

/mob/living/carbon/human/proc/handle_internal_organs()
	for(var/obj/item/organ/internal/organ in internal_organs)
		organ.process()
	handle_missing_organs()

/mob/living/carbon/human/proc/handle_limbs()
	var/leg_tally = 2
	for(var/obj/item/organ/external/limb in bad_external_organs)
		if(!limb.need_process())
			bad_external_organs -= limb
			continue

		limb.process()
		number_wounds += limb.number_wounds
		if(limb.owner != src) // It's just come off.
			continue

		if(!lying && world.time - l_move_time < 15)
			handle_broken_bones(limb)
			handle_moving_wounds(limb)
		if(!lying && limb.is_failing_leg())
			leg_tally-- // let it fail even if just foot&leg

	if(leg_tally <= 0)
		handle_failing_legs()

// Moving around with fractured ribs won't do you any good
/mob/living/carbon/human/proc/handle_broken_bones(obj/item/organ/external/limb)
	if(limb.is_broken() && limb.internal_organs && prob(15))
		var/obj/item/organ/internal/organ = pick(limb.internal_organs)
		custom_pain("You feel broken bones moving in your [limb.display_name]!", 1)
		organ.take_damage(rand(3, 5))

// Moving makes open wounds get infected much faster
/mob/living/carbon/human/proc/handle_moving_wounds(obj/item/organ/external/limb)
	for(var/datum/wound/wound in limb.wounds)
		if(wound.infection_check())
			wound.germ_level += 1

// Returns TRUE if we're a part of somebody's leg which can't hold them up.
/obj/item/organ/external/proc/is_failing_leg()
	if(!(body_part & (LEGS | FEET)))
		return FALSE
	return !is_usable() || is_malfunctioning() || (is_broken() && !(status & ORGAN_SPLINTED))

// Standing is poor, unless we're sitting on something.
/mob/living/carbon/human/proc/handle_failing_legs()
	if(is_paralysed() || lying || resting || buckled || !prob(5))
		return
	if(isnull(species) || !HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_PAIN))
		emote("scream")
	emote("collapse")
	Paralyse(10, TRUE)

// Works out how many of our legs we've got left to stand on.
/mob/living/carbon/human/proc/update_can_stand()
	can_stand = 2 //can stand on both legs
	for(var/foot_tag in list("l_foot", "r_foot"))
		var/obj/item/organ/external/foot = organs_by_name[foot_tag]
		if(foot.status & ORGAN_DESTROYED)
			can_stand--