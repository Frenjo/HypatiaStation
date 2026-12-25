/*
 * Plasmalin Organs
 *
 * Plasmalins don't have any blood, and toxins don't hurt them, so they don't need a heart or kidneys.
 */
/obj/item/organ/internal/lungs/plasmalin
	name = "plasma filter"
	desc = "A spongy pair of sacs that filter plasma out of the air, which is all that a Plasmalin needs to keep going."
	gender = NEUTER
	icon_state = "plasmalin_lungs"

// Returns TRUE if we get everything we need from the plasma that we breathe, so we never get any hungrier.
/mob/living/carbon/human/proc/feeds_on_plasma()
	if(species.breath_type != /decl/xgm_gas/plasma)
		return FALSE
	return istype(get_working_organ(/decl/organ_function/breathing), /obj/item/organ/internal/lungs/plasmalin)

/obj/item/organ/internal/liver/plasmalin
	name = "plasma processor"
	desc = "It turns liquid plasma into new bone. It can make do with milk too."
	icon_state = "plasmalin_liver"

// Returns TRUE if liquid plasma heals us instead of poisoning us.
/mob/living/carbon/proc/can_process_plasma()
	return FALSE

/mob/living/carbon/human/can_process_plasma()
	return istype(get_working_organ(/decl/organ_function/detoxification), /obj/item/organ/internal/liver/plasmalin)