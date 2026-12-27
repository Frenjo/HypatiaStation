/datum/action/spell/targeted/explosion
	name = "Explosion"
	desc = "This spell explodes an area."

	var/ex_severe = 1
	var/ex_heavy = 2
	var/ex_light = 3
	var/ex_flash = 4

/datum/action/spell/targeted/explosion/cast(list/targets, mob/living/user)
	for(var/mob/living/subject in targets)
		explosion(subject.loc, ex_severe, ex_heavy, ex_light, ex_flash)