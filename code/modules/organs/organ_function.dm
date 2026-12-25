/*
 * Organ Functions
 *
 * These are the things that an internal organ can do to keep somebody alive, such as breathing.
 * Each organ says which one it does in its organ_function variable, so a species can use any organ it likes for any of them.
 *
 * Anything that depends on what an organ does should look for it with get_organ_by_function().
 * Anything about a particular body part, such as eye surgery or taking out an appendix, should use internal_organs_by_name instead.
 */
/decl/organ_function

// This is called every tick for anybody whose species needs an organ that does this, but who doesn't have a working one.
/decl/organ_function/proc/handle_missing(mob/living/carbon/human/owner)
	return

// Pumps blood, see handle_blood() for what happens without it.
/decl/organ_function/circulation

// Takes in air, see breathe() for what happens without it.
/decl/organ_function/breathing

// Thinks, see handle_regular_status_updates() for what happens without it.
/decl/organ_function/thought

/decl/organ_function/sight/handle_missing(mob/living/carbon/human/owner)
	owner.blind_eyes(2)

// Without anything to filter them, toxins slowly build up in our blood.
/decl/organ_function/filtration/handle_missing(mob/living/carbon/human/owner)
	if(owner.life_tick % 10 == 0)
		owner.adjustToxLoss(2)

// The same goes for anything that we've had to drink.
/decl/organ_function/detoxification/handle_missing(mob/living/carbon/human/owner)
	if(owner.life_tick % 10 == 0)
		owner.adjustToxLoss(2)
		owner.suffer_unfiltered_reagents(10)

// Powers a Machine, which can't do anything at all without it. See organ_machine.dm for how this works.
/decl/organ_function/power/handle_missing(mob/living/carbon/human/owner)
	owner.shut_down()

// Stops a Machine from overheating, see get_heat_gain() for what happens without it.
/decl/organ_function/cooling/handle_missing(mob/living/carbon/human/owner)
	owner.warn_overheating()

// Feeds on radiation instead of being hurt by it, see handle_mutations_and_radiation() for what happens without it.
/decl/organ_function/radiation_absorption

// This is called every tick that somebody with a working one is irradiated.
/decl/organ_function/radiation_absorption/proc/absorb_radiation(mob/living/carbon/human/owner)
	owner.radiation = clamp(owner.radiation, 0, 500)
	var/rads = owner.radiation / 25
	owner.radiation -= rads
	owner.nutrition = clamp(owner.nutrition + rads, 0, MAX_ABSORBED_NUTRITION)
	if(owner.radiation < 2)
		owner.radiation = 0

/*
 * Finding Organs
 */
// Returns whichever of our internal organs does the provided /decl/organ_function typepath, or null if we don't have one.
// It could still be damaged or cut away.
/mob/living/carbon/human/proc/get_organ_by_function(function_type)
	RETURN_TYPE(/obj/item/organ/internal)

	return internal_organs_by_function[function_type]

// The same as above, but returns null if it's too damaged to work or has been cut away.
/mob/living/carbon/human/proc/get_working_organ(function_type)
	RETURN_TYPE(/obj/item/organ/internal)

	var/obj/item/organ/internal/organ = get_organ_by_function(function_type)
	return organ?.is_working() ? organ : null

// Returns TRUE if radiation doesn't hurt us.
/mob/living/carbon/human/proc/absorbs_radiation()
	return HAS_SPECIES_FLAGS(species, SPECIES_FLAG_RAD_ABSORB) || isnotnull(get_working_organ(/decl/organ_function/radiation_absorption))

// Returns TRUE if our species needs an organ that does this and we don't have a working one, as it's been cut away or removed.
/mob/living/carbon/human/proc/lacks_organ_function(function_type)
	if(!species.needs_organ_function(function_type))
		return FALSE
	var/obj/item/organ/internal/organ = get_organ_by_function(function_type)
	return isnull(organ) || organ.cut_away

/mob/living/carbon/human/proc/handle_missing_organs()
	// This is the same as lacks_organ_function(), but we already know that our species needs all of these.
	for(var/function_type in species.organ_functions)
		var/obj/item/organ/internal/organ = internal_organs_by_function[function_type]
		if(isnotnull(organ) && !organ.cut_away)
			continue
		var/decl/organ_function/missing = GET_DECL_INSTANCE(function_type)
		missing.handle_missing(src)