//Xenomicrobes
/datum/disease/xeno_transformation
	name = "Xenomorph Transformation"
	max_stages = 5
	spread = "Syringe"
	spread_type = SPECIAL
	cure = "Spaceacillin & Glycerol"
	cure_id = list(/datum/reagent/spaceacillin, /datum/reagent/glycerol)
	cure_chance = 5
	agent = "Rip-LEY Alien Microbes"
	affected_species = list(/mob/living/carbon/human)
	affects_lesser_forms = FALSE

	var/gibbed = 0

/datum/disease/xeno_transformation/stage_act()
	..()
	switch(stage)
		if(2)
			if(prob(8))
				to_chat(affected_mob, "Your throat feels scratchy.")
				affected_mob.take_organ_damage(1)
			if(prob(9))
				to_chat(affected_mob, SPAN_WARNING("Kill..."))
			if(prob(9))
				to_chat(affected_mob, SPAN_WARNING("Kill..."))
		if(3)
			if(prob(8))
				to_chat(affected_mob, SPAN_WARNING("Your throat feels very scratchy."))
				affected_mob.take_organ_damage(1)
			/*
			if (prob(8))
				affected_mob.say(pick("Beep, boop", "beep, beep!", "Boop...bop"))
			*/
			if(prob(10))
				to_chat(affected_mob, "Your skin feels tight.")
				affected_mob.take_organ_damage(5)
			if(prob(4))
				to_chat(affected_mob, SPAN_WARNING("You feel a stabbing pain in your head."))
				affected_mob.Paralyse(2)
			if(prob(4))
				to_chat(affected_mob, SPAN_WARNING("You can feel something move... inside."))
		if(4)
			if(prob(10))
				to_chat(affected_mob, SPAN_WARNING(pick("Your skin feels very tight.", "Your blood boils!")))
				affected_mob.take_organ_damage(8)
			if(prob(20))
				affected_mob.say(pick("You look delicious.", "Going to... devour you...", "Hsssshhhhh!"))
			if(prob(8))
				to_chat(affected_mob, SPAN_WARNING("You can feel... something... inside you."))
		if(5)
			to_chat(affected_mob, SPAN_WARNING("Your skin feels impossibly calloused..."))
			affected_mob.adjustToxLoss(10)
			affected_mob.updatehealth()
			if(prob(40))
				if(gibbed != 0)
					return FALSE
				var/turf/T = find_loc(affected_mob)
				gibs(T)
				gibbed = 1
				var/mob/living/carbon/human/H = affected_mob
				if(H.is_person()) // They might've become a monkey since catching it.
					H.Alienize()
				cure(0) // This deletes us, so it has to come last.