//Returns TRUE if mob can be infected, FALSE otherwise. Checks his clothing.
/proc/get_infection_chance(mob/living/carbon/M, vector = "Airborne")
	var/score = 0
	if(!istype(M))
		return FALSE

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(vector == "Airborne")
			if(M.internal)	//not breathing infected air helps greatly
				score = 30
			if(M.wear_mask)
				score += 5
				if(istype(H.wear_mask, /obj/item/clothing/mask/surgical) && !M.internal)
					score += 10
			if(istype(H.wear_suit, /obj/item/clothing/suit/space) && istype(H.head, /obj/item/clothing/head/helmet/space))
				score += 20
			if(istype(H.wear_suit, /obj/item/clothing/suit/bio_suit) && istype(H.head, /obj/item/clothing/head/bio_hood))
				score += 30


		if(vector == "Contact")
			if(H.gloves)
				score += 15
			if(istype(H.wear_suit, /obj/item/clothing/suit/space) && istype(H.head, /obj/item/clothing/head/helmet/space))
				score += 15
			if(istype(H.wear_suit, /obj/item/clothing/suit/bio_suit) && istype(H.head, /obj/item/clothing/head/bio_hood))
				score += 15


//	log_debug("[M]'s resistance to [vector] viruses: [score]")
	if(score >= 30)
		return FALSE
	else if(score == 25 && prob(99))
		return FALSE
	else if(score == 20 && prob(95))
		return FALSE
	else if(score == 15 && prob(75))
		return FALSE
	else if(score == 10 && prob(55))
		return FALSE
	else if(score == 5 && prob(35))
		return FALSE
//	log_debug("Infection got through")
	return TRUE

//Checks if table-passing table can reach target (5 tile radius)
/proc/airborne_can_reach(turf/source, turf/target)
	var/obj/dummy = new(source)
	SET_PASS_FLAGS(dummy, PASS_FLAG_TABLE)

	for(var/i = 0, i < 5, i++)
		if(!step_towards(dummy, target))
			break

	var/rval = dummy.Adjacent(target)
	dummy.forceMove(null)
	dummy = null
	return rval

//Attemptes to infect mob M with virus. Set forced to 1 to ignore protective clothnig
/proc/infect_virus2(mob/living/carbon/M, datum/disease2/disease/disease, forced = 0)
	if(!istype(disease))
//		log_debug("Bad virus")
		return
	if(!istype(M))
//		log_debug("Bad mob")
		return
	if ("[disease.uniqueID]" in M.virus2)
		return
	// if one of the antibodies in the mob's body matches one of the disease's antigens, don't infect
	if((M.antibodies & disease.antigen) != 0)
		return
	if(M.reagents.has_reagent(/datum/reagent/spaceacillin))
		return

	if(isprimitive(M))
		var/mob/living/carbon/primitive/chimp = M
		if(!(chimp.greaterform in disease.affected_species))
			return

	if(ishuman(M))
		var/mob/living/carbon/human/chump = M
		if (!(chump.species.type in disease.affected_species))
			return

//	log_debug("Infecting [M]")

	if(prob(disease.infectionchance) || forced)
		// certain clothes can prevent an infection
		if(!forced && !get_infection_chance(M, disease.spreadtype))
			return

		var/datum/disease2/disease/D = disease.getcopy()
		D.minormutate()
//		log_debug("Adding virus")
		M.virus2["[D.uniqueID]"] = D
		BITSET(M.hud_updateflag, STATUS_HUD)

//Infects mob M with random lesser disease, if he doesn't have one
/proc/infect_mob_random_lesser(mob/living/carbon/M)
	var/datum/disease2/disease/D = new /datum/disease2/disease
	D.makerandom()
	D.infectionchance = 1
	infect_virus2(M, D, 1)
	BITSET(M.hud_updateflag, STATUS_HUD)

//Infects mob M with random greated disease, if he doesn't have one
/proc/infect_mob_random_greater(mob/living/carbon/M)
	var/datum/disease2/disease/D = new /datum/disease2/disease
	D.makerandom(1)
	infect_virus2(M, D, 1)
	BITSET(M.hud_updateflag, STATUS_HUD)

//Fancy prob() function.
/proc/dprob(p)
	return(prob(sqrt(p)) && prob(sqrt(p)))

/mob/living/carbon/proc/spread_disease_to(mob/living/carbon/victim, vector = "Airborne")
	if(src == victim)
		return "retardation"

//	log_debug("Spreading [vector] diseases from [src] to [victim]")
	if(length(virus2))
		for(var/ID in virus2)
//			log_debug("Attempting virus [ID]")
			var/datum/disease2/disease/V = virus2[ID]
			if(V.spreadtype != vector)
				continue

			if(vector == "Airborne")
				if(airborne_can_reach(GET_TURF(src), GET_TURF(victim)))
//					log_debug("In range, infecting")
					infect_virus2(victim, V)
				else
//					log_debug("Could not reach target")

			if(vector == "Contact")
				if(in_range(src, victim))
//					log_debug("In range, infecting")
					infect_virus2(victim, V)

	//contact goes both ways
	if(length(victim.virus2) && vector == "Contact")
//		log_debug("Spreading [vector] diseases from [victim] to [src]")
		var/nudity = 1

		if(ishuman(victim))
			var/mob/living/carbon/human/H = victim
			var/datum/organ/external/select_area = H.get_organ(src.get_target_zone())
			var/list/clothes = list(H.head, H.wear_mask, H.wear_suit, H.wear_uniform, H.gloves, H.shoes)
			for(var/obj/item/clothing/C in clothes)
				if(C && istype(C))
					if(C.body_parts_covered & select_area.body_part)
						nudity = 0
		if(nudity)
			for(var/ID in victim.virus2)
				var/datum/disease2/disease/V = victim.virus2[ID]
				if(V && V.spreadtype != vector)
					continue
				infect_virus2(src, V)
