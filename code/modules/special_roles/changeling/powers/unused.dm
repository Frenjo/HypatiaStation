/*
 * Unused Powers
 *
 * These don't have a menu_order, so they can't be evolved.
 */
/decl/changeling_power/sting/unfat
	name = "Unfat Sting"
	desc = "We silently sting a human, forcing them to rapidly metabolize their fat."

	genome_cost = 1
	button_icon_state = "sting"

	chemical_cost = 5

	feedback_tag = "US"

/decl/changeling_power/sting/unfat/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("You feel a tiny prick and your stomach churns violently and you begin to feel skinnier."))
	victim.overeatduration = 0
	victim.nutrition -= 100
	return TRUE

/decl/changeling_power/chemical_synthesis/advanced
	name = "Advanced Chemical-Synthesis"

	menu_order = null
	genome_cost = 8