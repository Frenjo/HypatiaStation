/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<EM BURST>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Disables nearby technology. Slightly weaker than a wizard's disable technology spell.
/datum/action/ninja/ability/em_burst
	name = "EM Burst"
	button_icon_state = "em_burst"
	energy_cost = 2000
	cooldown = 2 SECONDS

/datum/action/ninja/ability/em_burst/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	playsound(ninja.loc, 'sound/effects/EMPulse.ogg', 60, 2)
	empulse(ninja, 2, 3)
	return TRUE