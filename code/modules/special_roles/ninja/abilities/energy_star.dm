/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<ENERGY STAR>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

// Shoots a ninja star at somebody random who's in view.
/datum/action/ninja/ability/energy_star
	name = "Energy Star"
	button_icon_state = "energy_star"
	energy_cost = 800
	cancels_stealth = TRUE

/datum/action/ninja/ability/energy_star/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	var/list/mob/living/targets = list() // So yo can shoot while yo throw dawg.
	for(var/mob/living/nearby in oview(ninja))
		if(nearby.stat == CONSCIOUS)
			targets.Add(nearby)
	if(!length(targets))
		to_chat(ninja, SPAN_WARNING("There are no targets in view."))
		return FALSE

	var/mob/living/victim = pick(targets)
	if(!isturf(ninja.loc) || GET_TURF(victim) == ninja.loc)
		return FALSE
	var/obj/projectile/energy/dart/star = new /obj/projectile/energy/dart(ninja.loc)
	star.launch(victim, ninja)
	return TRUE