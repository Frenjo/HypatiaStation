// Base type for reagents which infect a mob with a given disease.
/datum/reagent/disease
	var/disease_path = null

/datum/reagent/disease/reaction_mob(mob/living/M, method = TOUCH, volume)
	if(!isliving(M))
		return
	if((prob(10) && method == TOUCH) || method == INGEST)
		M.contract_disease(new disease_path(FALSE), 1)

/datum/reagent/disease/nanites
	name = "Nanomachines"
	description = "Microscopic construction robots."

	reagent_state = REAGENT_LIQUID
	color = "#535E66" // rgb: 83, 94, 102

	disease_path = /datum/disease/robotic_transformation

/datum/reagent/disease/xenomicrobes
	name = "Xenomicrobes"
	description = "Microbes with an entirely alien cellular structure."

	reagent_state = REAGENT_LIQUID
	color = "#535E66" // rgb: 83, 94, 102

	disease_path = /datum/disease/xeno_transformation