/decl/changeling_power/sting/blind
	name = "Blind Sting"
	desc = "We silently sting a human, completely blinding them for a short time."

	menu_order = 8
	genome_cost = 2
	allow_during_lesser_form = TRUE
	button_icon_state = "blind_sting"

	chemical_cost = 20

	feedback_tag = "BS"

/decl/changeling_power/sting/blind/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("Your eyes burn horrifically!"))
	victim.add_temporary_trait(/decl/trait/nearsighted, type, 30 SECONDS)
	victim.set_blindness(10)
	victim.set_blurriness(20)
	return TRUE