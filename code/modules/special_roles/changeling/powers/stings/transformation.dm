/decl/changeling_power/sting/transformation
	name = "Transformation Sting"
	desc = "We silently sting a human, injecting a retrovirus that forces them to transform into another."
	helptext = "Does not provide a warning to others. The victim will transform much like a changeling would."

	menu_order = 12
	genome_cost = 3
	button_icon_state = "transformation_sting"

	chemical_cost = 40

	feedback_tag = "TS"

/decl/changeling_power/sting/transformation/choose_before_aiming(mob/living/carbon/user, datum/changeling/changeling)
	changeling.sting_dna = changeling.choose_dna(user)
	return isnotnull(changeling.sting_dna)

/decl/changeling_power/sting/transformation/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	if((MUTATION_HUSK in victim.mutations) || (!ishuman(victim) && !isprimitive(victim)) || !victim.has_usable_dna())
		to_chat(user, SPAN_WARNING("Our sting appears ineffective against its DNA."))
		return FALSE

	victim.visible_message(SPAN_WARNING("[victim] transforms!"))
	victim.copy_dna(changeling.sting_dna)
	return TRUE