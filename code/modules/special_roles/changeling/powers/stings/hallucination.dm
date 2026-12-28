/decl/changeling_power/sting/hallucination
	name = "Hallucination Sting"
	desc = "We evolve the ability to sting a target with a powerful hallunicationary chemical."
	helptext = "The target does not notice they have been stung.  The effect occurs after 30 to 60 seconds."

	menu_order = 14
	genome_cost = 3
	button_icon_state = "hallucination_sting"

	chemical_cost = 15

	feedback_tag = "HS"

/decl/changeling_power/sting/hallucination/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	spawn(rand(300, 600))
		victim?.adjust_hallucinations(400 SECONDS)
	return TRUE