/decl/changeling_power/sting/extract_dna
	name = "Extract DNA"
	desc = "We stealthily sting a target and extract the DNA from them."
	helptext = "Will give you the DNA of your target, allowing you to transform into them. Does not count towards absorb objectives."

	menu_order = 11
	genome_cost = 4
	allow_during_lesser_form = TRUE
	verb_path = /mob/proc/changeling_extract_dna_sting

	chemical_cost = 40

	feedback_tag = "ED"

/mob/proc/changeling_extract_dna_sting()
	set category = PANEL_CHANGELING
	set name = "Extract DNA Sting (40)"
	set desc = "Stealthily sting a target to extract their DNA."

	use_changeling_power(/decl/changeling_power/sting/extract_dna)

/decl/changeling_power/sting/extract_dna/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	if(!victim.has_usable_dna())
		to_chat(user, SPAN_WARNING("Our sting appears ineffective against its DNA."))
		return FALSE

	victim.dna.real_name = victim.real_name
	changeling.add_dna(victim.dna)
	return TRUE