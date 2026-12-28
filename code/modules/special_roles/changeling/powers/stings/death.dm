/decl/changeling_power/sting/death
	name = "Death Sting"
	desc = "We silently sting a human, filling him with potent chemicals. His rapid death is all but assured."

	menu_order = 15
	genome_cost = 10
	button_icon_state = "death_sting"

	chemical_cost = 40

	feedback_tag = "DTHS"

/decl/changeling_power/sting/death/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("You feel a tiny prick and your chest becomes tight."))
	victim.set_silence(10)
	victim.Paralyse(10)
	victim.adjust_jitteriness(1000)
	victim.reagents?.add_reagent(/datum/reagent/toxin/lexorin, 40)
	return TRUE