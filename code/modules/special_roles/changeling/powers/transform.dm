//Change our DNA to that of somebody we've absorbed.
/decl/changeling_power/transform
	name = "Transform"
	desc = "We take on the apperance and voice of one we have absorbed."

	menu_order = 2
	verb_path = /mob/proc/changeling_transform

	chemical_cost = 5
	required_dna = 1
	max_genetic_damage = 0

	cooldown = 10
	feedback_tag = "TR"

/mob/proc/changeling_transform()
	set category = PANEL_CHANGELING
	set name = "Transform (5)"

	use_changeling_power(/decl/changeling_power/transform)

/decl/changeling_power/transform/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	return changeling.choose_dna(user)

/decl/changeling_power/transform/apply_power(mob/living/carbon/user, datum/changeling/changeling, datum/dna/chosen_dna)
	user.visible_message(SPAN_WARNING("[user] transforms!"))
	changeling.geneticdamage = 30
	user.dna = chosen_dna.Clone()
	user.real_name = chosen_dna.real_name
	user.flavor_text = ""
	user.UpdateAppearance()
	domutcheck(user, null)
	return TRUE