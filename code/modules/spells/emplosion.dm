/datum/action/spell/targeted/emplosion
	name = "Emplosion"
	desc = "This spell emplodes an area."

	var/emp_heavy = 2
	var/emp_light = 3

/datum/action/spell/targeted/emplosion/cast(list/targets, mob/living/user)
	for(var/mob/living/subject in targets)
		empulse(subject.loc, emp_heavy, emp_light)