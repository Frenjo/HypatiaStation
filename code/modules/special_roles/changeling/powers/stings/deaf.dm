/decl/changeling_power/sting/deaf
	name = "Deaf Sting"
	desc = "We silently sting a human, completely deafening them for a short time."

	menu_order = 7
	genome_cost = 1
	allow_during_lesser_form = TRUE
	button_icon_state = "deaf_sting"

	chemical_cost = 5

	feedback_tag = "DS"

/decl/changeling_power/sting/deaf/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("Your ears pop and begin ringing loudly!"))
	victim.add_temporary_trait(/decl/trait/deaf, type, 30 SECONDS)
	return TRUE