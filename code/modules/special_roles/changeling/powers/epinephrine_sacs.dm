//Recover from stuns.
/decl/changeling_power/epinephrine_sacs
	name = "Epinephrine Sacs"
	desc = "We evolve additional sacs of adrenaline throughout our body."
	helptext = "Gives the ability to instantly recover from stuns.  High chemical cost."

	menu_order = 17
	genome_cost = 4
	button_icon_state = "epinephrine"

	chemical_cost = 45
	max_stat = UNCONSCIOUS

	cooldown = 5
	feedback_tag = "UNS"

/decl/changeling_power/epinephrine_sacs/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	user.set_stat(CONSCIOUS)
	user.SetParalysis(0)
	user.SetStunned(0)
	user.SetWeakened(0)
	user.lying = FALSE
	user.update_canmove()
	return TRUE