/datum/disease/jungle_fever
	name = "Jungle Fever"
	max_stages = 1
	cure = "None"
	spread = "Bites"
	spread_type = SPECIAL
	affected_species = list(/mob/living/carbon/primitive, /mob/living/carbon/human)
	curable = 0
	desc = "monkeys with this disease will bite humans, causing humans to spontaneously mutate into a monkey."
	severity = "Medium"
	//stage_prob = 100
	agent = "Kongey Vibrion M-909"

// Gives our jungle fever to somebody who we've bitten if we have it, which turns them into their lesser form first.
/mob/living/carbon/proc/spread_jungle_fever(mob/living/carbon/victim)
	if(isnull(locate(/datum/disease/jungle_fever) in viruses))
		return
	if(!victim.is_lesser_form())
		victim = astype(victim, /mob/living/carbon/human)?.monkeyise()
	victim?.contract_disease(new /datum/disease/jungle_fever(), 1, 0)