/obj/effect/proc_holder/spell/targeted/genetic
	name = "Genetic"
	desc = "This spell inflicts a set of mutations and traits upon the target."

	var/list/traits = list() // Typepaths of the traits to give.
	var/list/mutations = list() //mutation strings
	var/duration = 100 //deciseconds

/obj/effect/proc_holder/spell/targeted/genetic/cast(list/targets)
	for(var/mob/living/target in targets)
		for(var/x in mutations)
			target.mutations.Add(x)
		for(var/trait_type in traits)
			target.add_temporary_trait(trait_type, type, duration)
		target.update_mutations()	//update target's mutation overlays
		spawn(duration)
			for(var/x in mutations)
				target.mutations.Remove(x)
			target.update_mutations()
	return