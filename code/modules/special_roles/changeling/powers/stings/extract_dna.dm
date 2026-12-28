/decl/changeling_power/sting/extract_dna
	name = "Extract DNA"
	desc = "We stealthily sting a target and extract the DNA from them."
	helptext = "Will give you the DNA of your target, allowing you to transform into them. Does not count towards absorb objectives."

	menu_order = 11
	genome_cost = 4
	allow_during_lesser_form = TRUE
	button_icon_state = "extract_dna_sting"
	button_name = "Extract DNA Sting"

	chemical_cost = 40

	feedback_tag = "ED"

/decl/changeling_power/sting/extract_dna/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	if(!victim.has_usable_dna())
		to_chat(user, SPAN_WARNING("Our sting appears ineffective against its DNA."))
		return FALSE

	victim.dna.real_name = victim.real_name
	changeling.add_dna(victim.dna)
	return TRUE