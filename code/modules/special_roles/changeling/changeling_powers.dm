//Restores our verbs. It will only restore verbs allowed during lesser (monkey) form if we are not human
/mob/proc/make_changeling()
	if(isnull(mind))
		return
	if(isnull(mind.changeling))
		mind.changeling = new /datum/changeling(gender)
	verbs.Add(/datum/changeling/proc/EvolutionMenu)

	// Code to auto-purchase free powers.
	for_no_type_check(var/decl/changeling_power/power, get_changeling_powers())
		if(!power.genome_cost && !(power in mind.changeling.purchasedpowers)) // Is it free, and do we not have it already?
			mind.changeling.purchasePower(mind, power.name, FALSE) // Purchase it. Don't remake our verbs, we're doing it after this.

	var/lesser_form = !ishuman(src)
	for_no_type_check(var/decl/changeling_power/power, mind.changeling.purchasedpowers)
		if(isnull(power.verb_path) || (lesser_form && !power.allow_during_lesser_form))
			continue
		verbs.Add(power.verb_path)

	mind.changeling.absorbed_dna |= dna
	return TRUE

//removes our changeling verbs
/mob/proc/remove_changeling_powers(datum/changeling/changeling = mind?.changeling)
	if(isnull(changeling))
		return
	for_no_type_check(var/decl/changeling_power/power, changeling.purchasedpowers)
		if(isnotnull(power.verb_path))
			verbs.Remove(power.verb_path)