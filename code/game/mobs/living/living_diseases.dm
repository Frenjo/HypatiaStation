//Methods that need to be cleaned.
/* INFORMATION
Put (mob/living/proc)s here that are in dire need of a code cleanup.
*/

/mob/living/proc/has_disease(datum/disease/virus)
	for(var/datum/disease/D in viruses)
		if(D.IsSame(virus))
			//error("[D.name]/[D.type] is the same as [virus.name]/[virus.type]")
			return TRUE
	return FALSE

// Returns TRUE if our clothes stop a disease from getting in through the provided part of our body.
/mob/living/proc/clothing_stops_disease(body_part)
	return FALSE

// This proc has some procs that should be extracted from it. I believe we can develop some helper procs from it - Rockdtben
/mob/living/proc/contract_disease(datum/disease/virus, skip_this = 0, force_species_check = 1, spread_type = -5)
	//to_world("Contract_disease called by [src] with virus [virus]")
	if(stat >= DEAD)
		//to_world("He's dead jim.")
		return
	if(istype(virus, /datum/disease/advance))
		//to_world("It's an advance virus.")
		var/datum/disease/advance/A = virus
		if(A.GetDiseaseID() in resistances)
			//to_world("It resisted us!")
			return
		if(count_by_type(viruses, /datum/disease/advance) >= 3)
			return

	else
		if(src.resistances.Find(virus.type))
			//to_world("Normal virus and resisted")
			return


	if(has_disease(virus))
		return


	if(force_species_check)
		var/fail = 1
		for(var/mob_type in virus.affected_species)
			if(istype(src, mob_type))
				fail = 0
				break
		if(fail || (!virus.affects_lesser_forms && is_lesser_form()))
			return

	if(skip_this == 1)
		//to_world("infectin")
		//if(src.virus)				< -- this used to replace the current disease. Not anymore!
			//src.virus.cure(0)
		var/datum/disease/v = new virus.type(1, virus, 0)
		src.viruses += v
		v.affected_mob = src
		v.strain_data = v.strain_data.Copy()
		v.holder = src
		if(v.can_carry && prob(5))
			v.carrier = 1
		return
	//to_world("Not skipping.")
	//if(src.virus) //
		//return //


	if(prob(15/virus.permeability_mod))
		return //the power of immunity compels this disease! but then you forgot resistances
	//to_world("past prob()")

	//chances to target this zone
	var/head_ch
	var/body_ch
	var/hands_ch
	var/feet_ch

	if(spread_type == -5)
		spread_type = virus.spread_type

	switch(spread_type)
		if(CONTACT_HANDS)
			head_ch = 0
			body_ch = 0
			hands_ch = 100
			feet_ch = 0
		if(CONTACT_FEET)
			head_ch = 0
			body_ch = 0
			hands_ch = 0
			feet_ch = 100
		else
			head_ch = 100
			body_ch = 100
			hands_ch = 25
			feet_ch = 25


	var/passed = !clothing_stops_disease(pick(head_ch;HEAD, body_ch;UPPER_TORSO, hands_ch;HANDS, feet_ch;FEET))
	if(!passed && spread_type == AIRBORNE && isnull(internal)) // Breathing from a tank protects us.
		passed = (prob((50 * virus.permeability_mod) - 1))

	if(passed)
		//to_world("Infection in the mob [src]. YAY")


		var/datum/disease/v = new virus.type(1, virus, 0)
		src.viruses += v
		v.affected_mob = src
		v.strain_data = v.strain_data.Copy()
		v.holder = src
		if(v.can_carry && prob(5))
			v.carrier = 1
		return
	return
