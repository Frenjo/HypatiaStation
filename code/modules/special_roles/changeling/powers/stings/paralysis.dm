/decl/changeling_power/sting/paralysis
	name = "Paralysis Sting"
	desc = "We silently sting a human, paralyzing them for a short time."

	menu_order = 13
	genome_cost = 3
	button_icon_state = "paralysis_sting"

	chemical_cost = 30

	feedback_tag = "PS"

/decl/changeling_power/sting/paralysis/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("Your muscles begin to painfully tighten."))
	victim.Weaken(20)
	return TRUE