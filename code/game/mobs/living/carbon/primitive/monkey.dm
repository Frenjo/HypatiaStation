/*
 * Monkeys
 */
/mob/living/carbon/primitive/monkey
	name = "monkey"
	voice_name = "monkey"
	speak_emote = list("chimpers")
	icon_state = "monkey1"

	death_message = "lets out a faint chimper as it collapses and stops moving..."

	greaterform = /decl/species/human

	var/co2overloadtime = null

/mob/living/carbon/primitive/monkey/tajara
	name = "farwa"
	voice_name = "farwa"
	speak_emote = list("mews")
	icon_state = "tajkey1"
	uni_append = list(0x0A0, 0xE00) // 0A0E00

/mob/living/carbon/primitive/monkey/skrell
	name = "neaera"
	voice_name = "neaera"
	speak_emote = list("squicks")
	icon_state = "skrellkey1"
	uni_append = list(0x01C, 0xC92) // 01CC92

/mob/living/carbon/primitive/monkey/soghun
	name = "stok"
	voice_name = "stok"
	speak_emote = list("hisses")
	icon_state = "stokkey1"
	uni_append = list(0x044, 0xC5D) // 044C5D

/mob/living/carbon/primitive/monkey/soghun/New()
	..()
	dna.mutantrace = "lizard"
	greaterform = /decl/species/soghun
	add_language(/decl/language/soghun)

/mob/living/carbon/primitive/monkey/skrell/New()
	..()
	dna.mutantrace = "skrell"
	greaterform = /decl/species/skrell
	add_language(/decl/language/skrell)

/mob/living/carbon/primitive/monkey/tajara/New()
	..()
	dna.mutantrace = "tajaran"
	greaterform = /decl/species/tajaran
	add_language(/decl/language/tajaran_sign)

/mob/living/carbon/primitive/monkey/handle_breathing()
	//First, resolve location and get a breath
	if(global.PCair.current_cycle % 4 == 2)
		//Only try to take a breath every 4 seconds, unless suffocating
		breathe()
	else //Still give containing object the chance to interact
		if(isobj(loc))
			var/obj/location_as_object = loc
			location_as_object.handle_internal_lifeform(src, 0)

/mob/living/carbon/primitive/monkey/proc/breathe()
	if(reagents)

		if(reagents.has_reagent(/datum/reagent/toxin/lexorin)) return

	if(!loc) return //probably ought to make a proper fix for this, but :effort: --NeoFite

	var/datum/gas_mixture/environment = loc.return_air()
	var/datum/gas_mixture/breath
	if(health < 0)
		losebreath++
	if(losebreath>0) //Suffocating so do not take a breath
		losebreath--
		if (prob(75)) //High chance of gasping for air
			spawn emote("gasp")
		if(istype(loc, /obj/))
			var/obj/location_as_object = loc
			location_as_object.handle_internal_lifeform(src, 0)
	else
		//First, check for air from internal atmosphere (using an air tank and mask generally)
		breath = get_breath_from_internal(BREATH_VOLUME)

		//No breath from internal atmosphere so get breath from location
		if(!breath)
			if(istype(loc, /obj/))
				var/obj/location_as_object = loc
				breath = location_as_object.handle_internal_lifeform(src, BREATH_VOLUME)
			else if(istype(loc, /turf/))
				var/breath_moles = environment.total_moles *BREATH_PERCENTAGE
				breath = loc.remove_air(breath_moles)

				if(istype(wear_mask, /obj/item/clothing/mask) && breath)
					var/obj/item/clothing/mask/M = wear_mask
					var/datum/gas_mixture/filtered = M.filter_air(breath)
					loc.assume_air(filtered)

				// Handle chem smoke effect  -- Doohl
				var/block = 0
				if(wear_mask)
					if(istype(wear_mask, /obj/item/clothing/mask/gas))
						block = 1

				if(!block)
					for(var/obj/effect/smoke/chem/smoke in view(1, src))
						if(smoke.reagents.total_volume)
							smoke.reagents.reaction(src, INGEST)
							spawn(5)
								if(smoke)
									smoke.reagents.copy_to(src, 10) // I dunno, maybe the reagents enter the blood stream through the lungs?
							break // If they breathe in the nasty stuff once, no need to continue checking


		else //Still give containing object the chance to interact
			if(istype(loc, /obj/))
				var/obj/location_as_object = loc
				location_as_object.handle_internal_lifeform(src, 0)

	handle_breath(breath)

	if(breath)
		loc.assume_air(breath)

/mob/living/carbon/primitive/monkey/proc/get_breath_from_internal(volume_needed)
	if(internal)
		if (!contents.Find(internal))
			internal = null
		if(isnull(wear_mask) || !HAS_ITEM_FLAGS(wear_mask, ITEM_FLAG_AIRTIGHT))
			internal = null
		if(internal)
			update_internals_icon()
			return internal.remove_air_volume(volume_needed)
		update_internals_icon()
	return null

/mob/living/carbon/primitive/monkey/proc/handle_breath(datum/gas_mixture/breath)
	if(has_trait(/decl/trait/godmode))
		return

	if(!breath || (breath.total_moles == 0))
		adjustOxyLoss(7)

		oxygen_alert = max(oxygen_alert, 1)

		return FALSE

	var/safe_oxygen_min = 16 // Minimum safe partial pressure of O2, in kPa
	//var/safe_oxygen_max = 140 // Maximum safe partial pressure of O2, in kPa (Not used for now)
	var/safe_co2_max = 10 // Yes it's an arbitrary value who cares?
	var/safe_toxins_max = 0.5
	var/SA_para_min = 0.5
	var/SA_sleep_min = 5
	var/oxygen_used = 0
	var/breath_pressure = (breath.total_moles * R_IDEAL_GAS_EQUATION * breath.temperature) / BREATH_VOLUME

	//Partial pressure of the O2 in our breath
	var/O2_pp = (breath.gas[/decl/xgm_gas/oxygen] / breath.total_moles) * breath_pressure
	// Same, but for the toxins
	var/Toxins_pp = (breath.gas[/decl/xgm_gas/plasma] / breath.total_moles) * breath_pressure
	// And CO2, lets say a PP of more than 10 will be bad (It's a little less really, but eh, being passed out all round aint no fun)
	var/CO2_pp = (breath.gas[/decl/xgm_gas/carbon_dioxide] / breath.total_moles) * breath_pressure

	if(O2_pp < safe_oxygen_min) 			// Too little oxygen
		if(prob(20))
			spawn(0) emote("gasp")
		if(O2_pp == 0)
			O2_pp = 0.01
		var/ratio = safe_oxygen_min / O2_pp
		adjustOxyLoss(min(5 * ratio, 7)) // Don't fuck them up too fast (space only does 7 after all!)
		oxygen_used = breath.gas[/decl/xgm_gas/oxygen] * ratio / 6
		oxygen_alert = max(oxygen_alert, 1)
	/*else if (O2_pp > safe_oxygen_max) 		// Too much oxygen (commented this out for now, I'll deal with pressure damage elsewhere I suppose)
		spawn(0) emote("cough")
		var/ratio = O2_pp/safe_oxygen_max
		oxyloss += 5*ratio
		oxygen_used = breath.oxygen*ratio/6
		oxygen_alert = max(oxygen_alert, 1)*/
	else 									// We're in safe limits
		adjustOxyLoss(-5)
		oxygen_used = breath.gas[/decl/xgm_gas/oxygen] / 6
		oxygen_alert = 0

	breath.adjust_gas(/decl/xgm_gas/oxygen, -oxygen_used)
	breath.adjust_gas(/decl/xgm_gas/carbon_dioxide, oxygen_used)

	if(CO2_pp > safe_co2_max)
		if(!co2overloadtime) // If it's the first breath with too much CO2 in it, lets start a counter, then have them pass out after 12s or so.
			co2overloadtime = world.time
		else if(world.time - co2overloadtime > 120)
			Paralyse(3)
			adjustOxyLoss(3) // Lets hurt em a little, let them know we mean business
			if(world.time - co2overloadtime > 300) // They've been in here 30s now, lets start to kill them for their own good!
				adjustOxyLoss(8)
		if(prob(20)) // Lets give them some chance to know somethings not right though I guess.
			spawn(0) emote("cough")

	else
		co2overloadtime = 0

	if(Toxins_pp > safe_toxins_max) // Too much toxins
		var/ratio = (breath.gas[/decl/xgm_gas/plasma] / safe_toxins_max) * 10
		//adjustToxLoss(clamp(ratio, MIN_PLASMA_DAMAGE, MAX_PLASMA_DAMAGE))	//Limit amount of damage toxin exposure can do per second
		if(reagents)
			reagents.add_reagent(/datum/reagent/plasma, clamp(ratio, MIN_PLASMA_DAMAGE, MAX_PLASMA_DAMAGE))
		toxins_alert = max(toxins_alert, 1)
	else
		toxins_alert = 0

	if(breath.gas[/decl/xgm_gas/nitrous_oxide])
		var/SA_pp = (breath.gas[/decl/xgm_gas/nitrous_oxide] / breath.total_moles) * breath_pressure
		if(SA_pp > SA_para_min) // Enough to make us paralysed for a bit
			Paralyse(3) // 3 gives them one second to wake up and run away a bit!
			if(SA_pp > SA_sleep_min) // Enough to make us sleep as well
				sleeping = max(sleeping + 2, 10)
		else if(SA_pp > 0.01)	// There is sleeping gas in their lungs, but only a little, so give them a bit of a warning
			if(prob(20))
				spawn(0) emote(pick("giggle", "laugh"))

	if(breath.temperature > (T0C+66)) // Hot air hurts :(
		if(prob(20))
			to_chat(src, SPAN_WARNING("You feel a searing heat in your lungs!"))
		fire_alert = max(fire_alert, 2)
	else
		fire_alert = 0


	//Temporary fixes to the alerts.

	return TRUE