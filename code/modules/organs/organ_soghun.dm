/*
 * Soghun Organs
 *
 * A Soghun has one organ which does the job of both the liver and the kidneys.
 */
/obj/item/organ/internal/liver/soghun
	name = "filtration organ"
	desc = "It filters everything that a Soghun eats and drinks. It isn't fond of coffee or sugar."
	icon = 'icons/mob/human_races/organs/soghun.dmi'

// Coffee and sugar are poisonous to its owner while it's damaged, unless it's been swapped for machinery.
/obj/item/organ/internal/liver/soghun/process()
	. = ..()
	if(isnull(owner) || robotic >= 2 || !is_bruised())
		return
	if(owner.life_tick % process_accuracy != 0)
		return

	var/toxin_damage = (is_broken() ? 0.3 : 0.1) * process_accuracy
	if(isnotnull(locate(/datum/reagent/drink/coffee) in owner.reagents.reagent_list))
		owner.adjustToxLoss(toxin_damage)
	if(isnotnull(locate(/datum/reagent/sugar) in owner.reagents.reagent_list))
		owner.adjustToxLoss(toxin_damage)