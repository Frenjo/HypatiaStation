/decl/changeling_power/sting/blind
	name = "Blind Sting"
	desc = "We silently sting a human, completely blinding them for a short time."

	menu_order = 8
	genome_cost = 2
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_blind_sting

	chemical_cost = 20

	feedback_tag = "BS"

/mob/proc/changeling_blind_sting()
	set category = PANEL_CHANGELING
	set name = "Blind Sting (20)"
	set desc = "Blinds the target."

	use_changeling_power(/decl/changeling_power/sting/blind)

/decl/changeling_power/sting/blind/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("Your eyes burn horrifically!"))
	if(!(victim.disabilities & NEARSIGHTED)) // Don't cure them of it if they already were.
		victim.disabilities |= NEARSIGHTED
		spawn(300)
			victim?.disabilities &= ~NEARSIGHTED
	victim.eye_blind = 10
	victim.eye_blurry = 20
	return TRUE