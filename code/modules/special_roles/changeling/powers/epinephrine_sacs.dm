//Recover from stuns.
/decl/changeling_power/epinephrine_sacs
	name = "Epinephrine sacs"
	desc = "We evolve additional sacs of adrenaline throughout our body."
	helptext = "Gives the ability to instantly recover from stuns.  High chemical cost."

	menu_order = 17
	genome_cost = 4
	verb_path = /mob/proc/changeling_unstun

	chemical_cost = 45
	max_stat = UNCONSCIOUS

	cooldown = 5
	feedback_tag = "UNS"

/mob/proc/changeling_unstun()
	set category = PANEL_CHANGELING
	set name = "Epinephrine Sacs (45)"
	set desc = "Removes all stuns"

	use_changeling_power(/decl/changeling_power/epinephrine_sacs)

/decl/changeling_power/epinephrine_sacs/apply_power(mob/living/carbon/user, datum/changeling/changeling, chosen)
	user.set_stat(CONSCIOUS)
	user.SetParalysis(0)
	user.SetStunned(0)
	user.SetWeakened(0)
	user.lying = FALSE
	user.update_canmove()
	return TRUE