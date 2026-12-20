///////////////////////////////////////////////////////////////////////////////////
/datum/chemical_reaction/nitroglycerin
	name = "Nitroglycerin"
	result = /datum/reagent/nitroglycerin
	required_reagents = alist(/datum/reagent/glycerol = 1, /datum/reagent/toxin/acid/polyacid = 1, /datum/reagent/toxin/acid = 1)
	result_amount = 2

/datum/chemical_reaction/nitroglycerin/on_reaction(datum/reagents/holder, created_volume)
	var/datum/effect/system/reagents_explosion/e = new /datum/effect/system/reagents_explosion()
	e.set_up(round (created_volume/2, 1), holder.my_atom, 0, 0)
	e.holder_damage(holder.my_atom)
	if(isliving(holder.my_atom))
		e.amount *= 0.5
		var/mob/living/L = holder.my_atom
		if(L.stat != DEAD)
			e.amount *= 0.5
	e.start()

	holder.clear_reagents()

/datum/chemical_reaction/explosion_potassium
	name = "Explosion"
	required_reagents = alist(/datum/reagent/potassium = 1, /datum/reagent/water = 1)
	result_amount = 2

/datum/chemical_reaction/explosion_potassium/on_reaction(datum/reagents/holder, created_volume)
	var/datum/effect/system/reagents_explosion/e = new /datum/effect/system/reagents_explosion()
	e.set_up(round(created_volume/10, 1), holder.my_atom, 0, 0)
	e.holder_damage(holder.my_atom)
	if(isliving(holder.my_atom))
		e.amount *= 0.5
		var/mob/living/L = holder.my_atom
		if(L.stat != DEAD)
			e.amount *= 0.5
	e.start()
	holder.clear_reagents()

/datum/chemical_reaction/emp_pulse
	name = "EMP Pulse"
	required_reagents = alist(/datum/reagent/iron = 1, /datum/reagent/uranium = 1) // Yes, laugh, it's the best recipe I could think of that makes a little bit of sense
	result_amount = 2

/datum/chemical_reaction/emp_pulse/on_reaction(datum/reagents/holder, created_volume)
	// 100 created volume = 4 heavy range & 7 light range. A few tiles smaller than traitor EMP grandes.
	// 200 created volume = 8 heavy range & 14 light range. 4 tiles larger than traitor EMP grenades.
	empulse(GET_TURF(holder.my_atom), round(created_volume / 24), round(created_volume / 14), 1)
	holder.clear_reagents()

/datum/chemical_reaction/flash_powder
	name = "Flash powder"
	required_reagents = alist(/datum/reagent/aluminium = 1, /datum/reagent/potassium = 1, /datum/reagent/sulfur = 1)
	result_amount = null

/datum/chemical_reaction/flash_powder/on_reaction(datum/reagents/holder, created_volume)
	var/turf/location = GET_TURF(holder.my_atom)
	make_sparks(2, TRUE, location)
	for(var/mob/living/carbon/M in viewers(world.view, location))
		switch(get_dist(M, location))
			if(0 to 3)
				if(istype(astype(M, /mob/living/carbon/human)?.glasses, /obj/item/clothing/glasses/sunglasses))
					continue

				M.flash_screen("e_flash")
				M.Weaken(15)

			if(4 to 5)
				if(istype(astype(M, /mob/living/carbon/human)?.glasses, /obj/item/clothing/glasses/sunglasses))
					continue

				M.flash_screen("e_flash")
				M.Stun(5)

/datum/chemical_reaction/napalm
	name = "Napalm"
	required_reagents = alist(/datum/reagent/aluminium = 1, /datum/reagent/plasma = 1, /datum/reagent/toxin/acid = 1)
	result_amount = 1

/datum/chemical_reaction/napalm/on_reaction(datum/reagents/holder, created_volume)
	var/turf/location = GET_TURF(holder.my_atom)
	for(var/turf/open/floor/target_tile in RANGE_TURFS(location, 0))
		target_tile.assume_gas(/decl/xgm_gas/volatile_fuel, created_volume, 400 + T0C)
		spawn(0)
			target_tile.hotspot_expose(700, 400)
	// holder.del_reagent("napalm")
	// "napalm" isn't actually a reagent apparently.

/*
/datum/chemical_reaction/smoke
	name = "Smoke"
	required_reagents = alist("potassium" = 1, "sugar" = 1, "phosphorus" = 1)
	result_amount = null
	secondary = 1

/datum/chemical_reaction/smoke/on_reaction(var/datum/reagents/holder, var/created_volume)
	var/turf/location = GET_TURF(holder.my_atom)
	var/datum/effect/system/bad_smoke_spread/S = new /datum/effect/system/bad_smoke_spread()
	S.attach(location)
	S.set_up(10, 0, location)
	playsound(location, 'sound/effects/smoke.ogg', 50, 1, -3)
	spawn(0)
		S.start()
			sleep(10)
		S.start()
		sleep(10)
		S.start()
		sleep(10)
		S.start()
		sleep(10)
		S.start()
	holder.clear_reagents()
*/

/datum/chemical_reaction/chemsmoke
	name = "Chemsmoke"
	required_reagents = alist(/datum/reagent/potassium = 1, /datum/reagent/phosphorus = 1, /datum/reagent/sugar = 1)
	result_amount = 0.4
	secondary = TRUE

/datum/chemical_reaction/chemsmoke/on_reaction(datum/reagents/holder, created_volume)
	var/turf/location = GET_TURF(holder.my_atom)
	make_chem_smoke(created_volume, FALSE, location, holder, location)
	playsound(location, 'sound/effects/smoke.ogg', 50, 1, -3)
	holder.clear_reagents()

/datum/chemical_reaction/foam
	name = "Foam"
	required_reagents = alist(/datum/reagent/fluorosurfactant = 1, /datum/reagent/water = 1)
	result_amount = 2

/datum/chemical_reaction/foam/on_reaction(datum/reagents/holder, created_volume)
	var/turf/location = GET_TURF(holder.my_atom)
	for(var/mob/M in viewers(5, location))
		to_chat(M, SPAN_WARNING("The solution violently bubbles!"))

	location = GET_TURF(holder.my_atom)

	for(var/mob/M in viewers(5, location))
		to_chat(M, SPAN_WARNING("The solution spews out foam!"))

	//to_world("Holder volume is [holder.total_volume]")
	//for(var/datum/reagent/R in holder.reagent_list)
		//to_world("[R.name] = [R.volume]")

	var/datum/effect/system/foam_spread/s = new /datum/effect/system/foam_spread()
	s.set_up(created_volume, location, holder, 0)
	s.start()
	holder.clear_reagents()

/datum/chemical_reaction/metalfoam
	name = "Metal Foam"
	required_reagents = alist(/datum/reagent/aluminium = 3, /datum/reagent/foaming_agent = 1, /datum/reagent/toxin/acid/polyacid = 1)
	result_amount = 5

/datum/chemical_reaction/metalfoam/on_reaction(datum/reagents/holder, created_volume)
	var/turf/location = GET_TURF(holder.my_atom)

	for(var/mob/M in viewers(5, location))
		to_chat(M, SPAN_WARNING("The solution spews out a metalic foam!"))

	var/datum/effect/system/foam_spread/s = new /datum/effect/system/foam_spread()
	s.set_up(created_volume, location, holder, 1)
	s.start()

/datum/chemical_reaction/ironfoam
	name = "Iron Foam"
	required_reagents = alist(/datum/reagent/foaming_agent = 1, /datum/reagent/iron = 3, /datum/reagent/toxin/acid/polyacid = 1)
	result_amount = 5

/datum/chemical_reaction/ironfoam/on_reaction(datum/reagents/holder, created_volume)
	var/turf/location = GET_TURF(holder.my_atom)

	for(var/mob/M in viewers(5, location))
		to_chat(M, SPAN_WARNING("The solution spews out a metalic foam!"))

	var/datum/effect/system/foam_spread/s = new /datum/effect/system/foam_spread()
	s.set_up(created_volume, location, holder, 2)
	s.start()