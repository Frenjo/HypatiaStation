/*
 * Effect Holder
 *
 * One of the symptoms of a virus, along with how strong and how likely it is.
 */
/datum/disease2/effectholder
	var/name = "Holder"
	var/decl/virus_symptom/effect
	var/chance = 0 //Chance in percentage each tick
	var/cure = "" //Type of cure it requires
	var/happensonce = 0
	var/multiplier = 1 //The chance the effects are WORSE
	var/stage = 0

/datum/disease2/effectholder/proc/runeffect(mob/living/carbon/human/mob, stage)
	if(happensonce > -1 && effect.stage <= stage && prob(chance))
		effect.activate(mob, multiplier)
		if(happensonce == 1)
			happensonce = -1

/datum/disease2/effectholder/proc/getrandomeffect(badness = 1)
	var/list/decl/virus_symptom/possible_symptoms = list()
	for_no_type_check(var/decl/virus_symptom/symptom, GET_DECL_SUBTYPE_INSTANCES(/decl/virus_symptom))
		if(symptom.badness > badness)	//we don't want such strong effects
			continue
		if(symptom.stage == stage)
			possible_symptoms.Add(symptom)
	effect = pick(possible_symptoms)
	chance = rand(0, effect.max_chance)
	multiplier = rand(1, effect.max_multiplier)

/datum/disease2/effectholder/proc/minormutate()
	switch(pick(1, 2, 3, 4, 5))
		if(1)
			chance = rand(0, effect.max_chance)
		if(2)
			multiplier = rand(1, effect.max_multiplier)

/datum/disease2/effectholder/proc/majormutate()
	getrandomeffect(2)