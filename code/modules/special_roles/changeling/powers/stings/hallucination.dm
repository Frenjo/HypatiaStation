/decl/changeling_power/sting/hallucination
	name = "Hallucination Sting"
	desc = "We evolve the ability to sting a target with a powerful hallunicationary chemical."
	helptext = "The target does not notice they have been stung.  The effect occurs after 30 to 60 seconds."

	menu_order = 14
	genome_cost = 3
	verb_path = /mob/proc/changeling_lsdsting

	chemical_cost = 15

	feedback_tag = "HS"

/mob/proc/changeling_lsdsting()
	set category = PANEL_CHANGELING
	set name = "Hallucination Sting (15)"
	set desc = "Causes terror in the target."

	use_changeling_power(/decl/changeling_power/sting/hallucination)

/decl/changeling_power/sting/hallucination/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	spawn(rand(300, 600))
		victim?.adjust_hallucinations(400 SECONDS)
	return TRUE