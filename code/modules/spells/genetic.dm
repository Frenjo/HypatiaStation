/datum/action/spell/targeted/genetic
	name = "Genetic"
	desc = "This spell inflicts a set of mutations and traits upon the target."

	var/list/traits = list() // Typepaths of the traits to give.
	var/list/mutations = list() //mutation strings
	var/duration = 100 //deciseconds

/datum/action/spell/targeted/genetic/cast(list/targets, mob/living/user)
	for(var/mob/living/subject in targets)
		for(var/x in mutations)
			subject.mutations.Add(x)
		for(var/trait_type in traits)
			subject.add_temporary_trait(trait_type, type, duration)
		subject.update_mutations()	//update target's mutation overlays
		spawn(duration)
			for(var/x in mutations)
				subject.mutations.Remove(x)
			subject.update_mutations()