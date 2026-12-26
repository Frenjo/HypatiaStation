// The reaction procs must NEVER delete src, as the reagent is still in its container and the callers remove what was used.
// Deleting src also ends the proc, so nothing after it would happen.

/datum/reagent
	var/name = "Reagent"
	var/description = ""
	var/datum/reagents/holder = null
	var/reagent_state = REAGENT_SOLID
	var/list/data = list()
	var/volume = 0
	var/nutriment_factor = 0
	var/custom_metabolism = REAGENTS_METABOLISM
	var/overdose = 0
	var/overdose_dam = 1
	//var/list/viruses = list()
	var/color = "#000000" // rgb: 0, 0, 0 (does not support alpha channels - yet!)

	// How this reagent looks in a drinking glass, if it's the main reagent in one.
	var/glass_name = null
	var/glass_desc = null
	var/glass_icon_state = null

	// How a condiment bottle looks, if this is the main reagent in one.
	var/condiment_name = null
	var/condiment_desc = null
	var/condiment_icon_state = null

/datum/reagent/Destroy() // This should only be called by the holder, so it's already handled clearing its references
	holder = null
	return ..()

/datum/reagent/proc/reaction_mob(mob/M, method = TOUCH, volume) // By default we have a chance to transfer some of the reagent to the mob on TOUCHING it.
	if(!isliving(M))
		return FALSE

	if(!istype(holder?.my_atom, /obj/effect/smoke/chem))
		// If the chemicals are in a smoke cloud, do not try to let the chemicals "penetrate" into the mob's system (balance station 13) -- Doohl
		if(method == TOUCH)
			var/chance = 1
			var/block = 0

			for(var/obj/item/clothing/C in M.get_equipped_items())
				if(C.permeability_coefficient < chance)
					chance = C.permeability_coefficient
				if(istype(C, /obj/item/clothing/suit/bio_suit))
					// bio suits are just about completely fool-proof - Doohl
					// kind of a hacky way of making bio suits more resistant to chemicals but w/e
					if(prob(75))
						block = 1

				if(istype(C, /obj/item/clothing/head/bio_hood))
					if(prob(75))
						block = 1

			chance = chance * 100

			if(prob(chance) && !block)
				M.reagents?.add_reagent(type, src.volume / 2)
	return TRUE

/datum/reagent/proc/reaction_obj(obj/O, volume)
	// Smoke touches everything several times, so this would multiply what was in it.
	if(istype(holder?.my_atom, /obj/effect/smoke/chem))
		return

	//By default we transfer a small part of the reagent to the object if it can hold reagents.
	O.reagents?.add_reagent(type, volume / 3)

/datum/reagent/proc/reaction_turf(turf/T, volume)
	return

/datum/reagent/proc/on_mob_life(mob/living/carbon/C, alien)
	SHOULD_CALL_PARENT(TRUE)

	if(!istype(C))
		return //Noticed runtime errors from pacid trying to damage ghosts, this should fix. --NEO
	if(overdose > 0 && volume >= overdose) //Overdosing, wooo
		C.adjustToxLoss(overdose_dam)
	C.nutrition += nutriment_factor
	holder.remove_reagent(type, custom_metabolism) //By default it slowly disappears.

// Cools the person that we're inside of, more so the longer that we've been there.
/datum/reagent/proc/chill(mob/living/carbon/C)
	if(!data["special"])
		data["special"] = 1
	switch(data["special"])
		if(1 to 15)
			C.bodytemperature -= 5 * TEMPERATURE_DAMAGE_COEFFICIENT
			holder.remove_reagent(/datum/reagent/capsaicin, 5)
			if(isslime(C))
				C.bodytemperature -= rand(5, 20)
		if(15 to 25)
			C.bodytemperature -= 10 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(C))
				C.bodytemperature -= rand(10, 20)
		if(25 to INFINITY)
			C.bodytemperature -= 15 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(prob(1))
				C.emote("shiver")
			if(isslime(C))
				C.bodytemperature -= rand(15, 20)
	data["special"]++

/datum/reagent/proc/on_move(mob/M)
	return

// Called after add_reagents creates a new reagent.
/datum/reagent/proc/on_new(data)
	return

// Called when two reagents of the same are mixing.
/datum/reagent/proc/on_merge(data)
	return

/datum/reagent/proc/on_update(atom/A)
	return