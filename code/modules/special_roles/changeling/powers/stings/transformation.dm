/decl/changeling_power/sting/transformation
	name = "Transformation Sting"
	desc = "We silently sting a human, injecting a retrovirus that forces them to transform into another."
	helptext = "Does not provide a warning to others. The victim will transform much like a changeling would."

	menu_order = 12
	genome_cost = 3
	verb_path = /mob/proc/changeling_transformation_sting

	chemical_cost = 40

	feedback_tag = "TS"

/mob/proc/changeling_transformation_sting()
	set category = PANEL_CHANGELING
	set name = "Transformation Sting (40)"
	set desc = "Causes the target to transform into the chosen form."

	use_changeling_power(/decl/changeling_power/sting/transformation)

// This needs to know what the victim will turn into as well as who they are.
/decl/changeling_power/sting/transformation/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	var/datum/dna/chosen_dna = changeling.choose_dna(user)
	if(isnull(chosen_dna) || isnull(get_usable_changeling(user)))
		return null

	var/mob/living/carbon/victim = choose_victim(user, changeling)
	if(isnull(victim))
		return null
	return list("victim" = victim, "dna" = chosen_dna)

/decl/changeling_power/sting/transformation/apply_power(mob/living/carbon/user, datum/changeling/changeling, list/chosen)
	var/mob/living/carbon/victim = chosen["victim"]
	var/datum/dna/chosen_dna = chosen["dna"]
	if(!deliver_sting(user, victim))
		return FALSE
	if((MUTATION_HUSK in victim.mutations) || (!ishuman(victim) && !isprimitive(victim)))
		to_chat(user, SPAN_WARNING("Our sting appears ineffective against its DNA."))
		return FALSE

	victim.visible_message(SPAN_WARNING("[victim] transforms!"))
	victim.dna = chosen_dna.Clone()
	victim.real_name = chosen_dna.real_name
	victim.UpdateAppearance()
	domutcheck(victim, null)
	return TRUE