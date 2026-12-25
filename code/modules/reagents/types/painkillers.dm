/datum/reagent/paracetamol
	name = "Paracetamol"
	description = "Most probably know this as Tylenol, but this chemical is a mild, simple painkiller."

	reagent_state = REAGENT_LIQUID
	overdose = 60
	color = "#C855DC"

/datum/reagent/paracetamol/on_mob_life(mob/living/carbon/C)
	if(volume > overdose)
		C.hallucinate(1 SECOND) // This wears off straight away, which clears any fake pain.
	. = ..()

/datum/reagent/tramadol
	name = "Tramadol"
	description = "A simple, yet effective painkiller."

	reagent_state = REAGENT_LIQUID
	overdose = 30
	color = "#C8A5DC"

/datum/reagent/tramadol/on_mob_life(mob/living/carbon/C)
	if(volume > overdose)
		C.hallucinate(1 SECOND) // This wears off straight away, which clears any fake pain.
	. = ..()

/datum/reagent/oxycodone
	name = "Oxycodone"
	description = "An effective and very addictive painkiller."

	reagent_state = REAGENT_LIQUID
	overdose = 20
	color = "#C805DC"

/datum/reagent/oxycodone/on_mob_life(mob/living/carbon/C)
	if(volume > overdose)
		C.make_druggy(10)
		C.hallucinate(3 SECONDS)
	. = ..()