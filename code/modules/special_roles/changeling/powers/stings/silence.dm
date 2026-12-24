/decl/changeling_power/sting/silence
	name = "Silence Sting"
	desc = "We silently sting a human, completely silencing them for a short time."
	helptext = "Does not provide a warning to a victim that they have been stung, until they try to speak and cannot."

	menu_order = 9
	genome_cost = 2
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_silence_sting

	chemical_cost = 10

	feedback_tag = "SS"

/mob/proc/changeling_silence_sting()
	set category = PANEL_CHANGELING
	set name = "Silence Sting (10)"
	set desc = "Silences the target."

	use_changeling_power(/decl/changeling_power/sting/silence)

/decl/changeling_power/sting/silence/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	victim.adjust_silence(30)
	return TRUE