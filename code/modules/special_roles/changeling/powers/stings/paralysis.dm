/decl/changeling_power/sting/paralysis
	name = "Paralysis Sting"
	desc = "We silently sting a human, paralyzing them for a short time."

	menu_order = 13
	genome_cost = 3
	verb_path = /mob/proc/changeling_paralysis_sting

	chemical_cost = 30

	feedback_tag = "PS"

/mob/proc/changeling_paralysis_sting()
	set category = PANEL_CHANGELING
	set name = "Paralysis Sting (30)"
	set desc = "Paralyses the target."

	use_changeling_power(/decl/changeling_power/sting/paralysis)

/decl/changeling_power/sting/paralysis/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(victim, SPAN_DANGER("Your muscles begin to painfully tighten."))
	victim.Weaken(20)
	return TRUE