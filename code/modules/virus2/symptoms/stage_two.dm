/*
 * Stage Two Symptoms
 */
/decl/virus_symptom/scream
	name = "Loudness Syndrome"
	stage = 2

/decl/virus_symptom/scream/activate(mob/living/carbon/mob, multiplier)
	mob.say("*scream")

/decl/virus_symptom/drowsiness
	name = "Automated Sleeping Syndrome"
	stage = 2

/decl/virus_symptom/drowsiness/activate(mob/living/carbon/mob, multiplier)
	mob.drowsyness += 10

/decl/virus_symptom/sleepy
	name = "Resting Syndrome"
	stage = 2

/decl/virus_symptom/sleepy/activate(mob/living/carbon/mob, multiplier)
	mob.say("*collapse")

/decl/virus_symptom/blind
	name = "Blackout Syndrome"
	stage = 2

/decl/virus_symptom/blind/activate(mob/living/carbon/mob, multiplier)
	mob.eye_blind = max(mob.eye_blind, 4)

/decl/virus_symptom/cough
	name = "Anima Syndrome"
	stage = 2

/decl/virus_symptom/cough/activate(mob/living/carbon/mob, multiplier)
	mob.say("*cough")
	for(var/mob/living/carbon/M in oview(2, mob))
		mob.spread_disease_to(M)

/decl/virus_symptom/hungry
	name = "Appetiser Effect"
	stage = 2

/decl/virus_symptom/hungry/activate(mob/living/carbon/mob, multiplier)
	mob.nutrition = max(0, mob.nutrition - 200)

/decl/virus_symptom/fridge
	name = "Refridgerator Syndrome"
	stage = 2

/decl/virus_symptom/fridge/activate(mob/living/carbon/mob, multiplier)
	mob.say("*shiver")

/decl/virus_symptom/hair
	name = "Hair Loss"
	stage = 2

/decl/virus_symptom/hair/activate(mob/living/carbon/mob, multiplier)
	if(!ishuman(mob))
		return
	var/mob/living/carbon/human/H = mob
	if(!H.species.can_lose_hair || H.h_style == "Bald" || H.h_style == "Balding Hair")
		return
	to_chat(H, SPAN_DANGER("Your hair starts to fall out in clumps..."))
	spawn(50)
		H.h_style = "Balding Hair"
		H.update_hair()

/decl/virus_symptom/stimulant
	name = "Adrenaline Extra"
	stage = 2

/decl/virus_symptom/stimulant/activate(mob/living/carbon/mob, multiplier)
	to_chat(mob, SPAN_NOTICE("You feel a rush of energy inside you!"))
	if(mob.reagents.get_reagent_amount(/datum/reagent/hyperzine) < 10)
		mob.reagents.add_reagent(/datum/reagent/hyperzine, 4)
	if(prob(30))
		mob.jitteriness += 10