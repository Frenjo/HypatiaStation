/mob/living/var/traumatic_shock = 0
/mob/living/carbon/var/shock_stage = 0

// proc to find out in how much pain the mob is at the moment
/mob/living/carbon/proc/updateshock()
	src.traumatic_shock = 			\
	1	* src.getOxyLoss() + 		\
	0.7	* src.getToxLoss() + 		\
	1.5	* src.getFireLoss() + 		\
	1.2	* src.getBruteLoss() + 		\
	1.7	* src.getCloneLoss() + 		\
	2	* src.halloss

	if(reagents.has_reagent(/datum/reagent/alkysine))
		src.traumatic_shock -= 10
	if(reagents.has_reagent(/datum/reagent/inaprovaline))
		src.traumatic_shock -= 25
	if(reagents.has_reagent(/datum/reagent/synaptizine))
		src.traumatic_shock -= 40
	if(reagents.has_reagent(/datum/reagent/paracetamol))
		src.traumatic_shock -= 50
	if(reagents.has_reagent(/datum/reagent/tramadol))
		src.traumatic_shock -= 80
	if(reagents.has_reagent(/datum/reagent/oxycodone))
		src.traumatic_shock -= 200
	if(is_slurring())
		src.traumatic_shock -= 20
	if(src.analgesic)
		src.traumatic_shock = 0

	src.traumatic_shock += get_limb_pain()

	if(src.traumatic_shock < 0)
		src.traumatic_shock = 0

	return src.traumatic_shock

// Returns how much shock we get from the state of our limbs.
/mob/living/carbon/proc/get_limb_pain()
	return 0

// Broken or ripped off limbs add quite a bit of pain.
/mob/living/carbon/human/get_limb_pain()
	. = 0
	for(var/obj/item/organ/external/limb in organs)
		if((limb.status & ORGAN_DESTROYED) && !limb.amputated)
			. += 60
		else if((limb.status & ORGAN_BROKEN) || limb.open)
			. += 30
			if(limb.status & ORGAN_SPLINTED)
				. -= 25


/mob/living/carbon/proc/handle_shock()
	updateshock()
