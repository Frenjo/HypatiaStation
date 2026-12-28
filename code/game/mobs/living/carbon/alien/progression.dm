// Growing into an adult.
/datum/action/ability/innate/evolve
	name = "Evolve"
	button_icon_state = "evolve_larva"

/datum/action/ability/innate/evolve/get_problem()
	. = ..()
	if(isnotnull(.))
		return
	var/mob/living/carbon/alien/larva = owner
	if(isnotnull(larva.handcuffed) || isnotnull(larva.legcuffed))
		return "You cannot evolve when you are cuffed."
	if(larva.amount_grown < larva.max_grown)
		return "You are not fully grown."
	return null

// confirm_evolution() handles choices and other specific requirements.
/datum/action/ability/innate/evolve/choose_target(mob/living/carbon/alien/user, atom/aimed_at)
	return user.confirm_evolution()

/datum/action/ability/innate/evolve/perform(mob/living/carbon/alien/user, chosen)
	user.evolve(chosen)

// Replaces us with an adult of the provided species.
/mob/living/carbon/alien/proc/evolve(new_species)
	var/mob/living/carbon/human/adult = new adult_form(GET_TURF(src), new_species)
	show_evolution_blurb()

	if(mind)
		mind.transfer_to(adult)
	else
		adult.key = src.key

	for (var/obj/item/W in src.contents)
		src.drop_from_inventory(W)

	adult.learn_languages(src, TRUE)
	qdel(src)

/mob/living/carbon/alien/proc/update_progression()
	return

/mob/living/carbon/alien/proc/confirm_evolution()
	return

/mob/living/carbon/alien/proc/show_evolution_blurb()
	return