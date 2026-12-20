/decl/changeling_power/sting/deaf
	name = "Deaf Sting"
	desc = "We silently sting a human, completely deafening them for a short time."

	menu_order = 7
	genome_cost = 1
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_deaf_sting

	chemical_cost = 5

	feedback_tag = "DS"

/mob/proc/changeling_deaf_sting()
	set category = PANEL_CHANGELING
	set name = "Deaf Sting (5)"
	set desc = "Deafens the target."

	use_changeling_power(/decl/changeling_power/sting/deaf)

/decl/changeling_power/sting/deaf/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("Your ears pop and begin ringing loudly!"))
	if(!(victim.sdisabilities & DEAF)) // Don't cure them of it if they already were.
		victim.sdisabilities |= DEAF
		spawn(300)
			victim?.sdisabilities &= ~DEAF
	return TRUE