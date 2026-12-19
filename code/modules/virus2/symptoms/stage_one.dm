/*
 * Stage One Symptoms
 */
/decl/virus_symptom/invisible
	name = "Waiting Syndrome"
	stage = 1

/decl/virus_symptom/sneeze
	name = "Coldingtons Effect"
	stage = 1

/decl/virus_symptom/sneeze/activate(mob/living/carbon/mob, multiplier)
	if(prob(30))
		to_chat(mob, SPAN_WARNING("You feel like you are about to sneeze!"))
	sleep(5)
	mob.say("*sneeze")
	for(var/mob/living/carbon/M in get_step(mob, mob.dir))
		mob.spread_disease_to(M)
	if(prob(50))
		var/obj/effect/decal/cleanable/mucus/M = new /obj/effect/decal/cleanable/mucus(GET_TURF(mob))
		M.virus2 = virus_copylist(mob.virus2)

/decl/virus_symptom/gunck
	name = "Flemmingtons"
	stage = 1

/decl/virus_symptom/gunck/activate(mob/living/carbon/mob, multiplier)
	to_chat(mob, SPAN_WARNING("Mucus runs down the back of your throat."))

/decl/virus_symptom/drool
	name = "Saliva Effect"
	stage = 1

/decl/virus_symptom/drool/activate(mob/living/carbon/mob, multiplier)
	mob.say("*drool")

/decl/virus_symptom/twitch
	name = "Twitcher"
	stage = 1

/decl/virus_symptom/twitch/activate(mob/living/carbon/mob, multiplier)
	mob.say("*twitch")

/decl/virus_symptom/headache
	name = "Headache"
	stage = 1

/decl/virus_symptom/headache/activate(mob/living/carbon/mob, multiplier)
	to_chat(mob, SPAN_NOTICE("Your head hurts a bit"))