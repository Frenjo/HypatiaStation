//NOTE: Breathing happens once per FOUR TICKS, unless the last breath fails. In which case it happens once per ONE TICK! So oxyloss healing is done once per 4 ticks while oxyloss damage is applied once per tick!
#define HUMAN_MAX_OXYLOSS 1 //Defines how much oxyloss humans can get per tick. A tile with no air at all (such as space) applies this value, otherwise it's a percentage of it.
//#define HUMAN_CRIT_MAX_OXYLOSS ( (last_tick_duration) /5) //The amount of damage you'll get when in critical condition. We want this to be a 5 minute deal = 300s. There are 100HP to get through, so (1/3)*last_tick_duration per second. Breaths however only happen every 4 ticks.
#define HUMAN_CRIT_MAX_OXYLOSS ((global.PCticker.getLastTickerTimeDuration()) / 5)

//Note that gas heat damage is only applied once every FOUR ticks.
#define HEAT_GAS_DAMAGE_LEVEL_1 2 //Amount of damage applied when the current breath's temperature just passes the 360.15k safety point
#define HEAT_GAS_DAMAGE_LEVEL_2 4 //Amount of damage applied when the current breath's temperature passes the 400K point
#define HEAT_GAS_DAMAGE_LEVEL_3 8 //Amount of damage applied when the current breath's temperature passes the 1000K point

#define COLD_GAS_DAMAGE_LEVEL_1 0.5 //Amount of damage applied when the current breath's temperature just passes the 260.15k safety point
#define COLD_GAS_DAMAGE_LEVEL_2 1.5 //Amount of damage applied when the current breath's temperature passes the 200K point
#define COLD_GAS_DAMAGE_LEVEL_3 3 //Amount of damage applied when the current breath's temperature passes the 120K point

/mob/living/carbon/human/handle_breathing()
	if(global.PCair.current_cycle % 4 == 2 || failed_last_breath) 	//First, resolve location and get a breath
		breathe() 				//Only try to take a breath every 4 ticks, unless suffocating

	else //Still give containing object the chance to interact
		if(isobj(loc))
			var/obj/location_as_object = loc
			location_as_object.handle_internal_lifeform(src, 0)

/mob/living/carbon/human/proc/breathe()
	if(reagents.has_reagent(/datum/reagent/toxin/lexorin))
		return
	if(istype(loc, /obj/machinery/atmospherics/unary/cryo_cell))
		return
	if(isnotnull(species) && (HAS_SPECIES_FLAGS(species, SPECIES_FLAG_NO_BREATHE) || HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC)))
		return

	var/datum/gas_mixture/environment = loc.return_air()
	var/datum/gas_mixture/breath

	// HACK NEED CHANGING LATER
	if(health < CONFIG_GET(/decl/configuration_entry/health_threshold_crit))
		losebreath++

	if(losebreath > 0 || lacks_organ_function(/decl/organ_function/breathing)) //Suffocating so do not take a breath
		losebreath = max(losebreath - 1, 0)
		if(prob(10)) //Gasp per 10 ticks? Sounds about right.
			spawn()
				emote("gasp")
		if(isobj(loc))
			var/obj/location_as_object = loc
			location_as_object.handle_internal_lifeform(src, 0)
	else
		//First, check for air from internal atmosphere (using an air tank and mask generally)
		breath = get_breath_from_internal(BREATH_VOLUME) // Super hacky -- TLE
		//breath = get_breath_from_internal(0.5) // Manually setting to old BREATH_VOLUME amount -- TLE

		//No breath from internal atmosphere so get breath from location
		if(!breath)
			if(isobj(loc))
				var/obj/location_as_object = loc
				breath = location_as_object.handle_internal_lifeform(src, BREATH_MOLES)
			else if(isturf(loc))
				var/breath_moles = 0
				// Not enough air around, take a percentage of what's there to model this properly
				breath_moles = environment.total_moles * BREATH_PERCENTAGE

				breath = loc.remove_air(breath_moles)

				if(istype(wear_mask, /obj/item/clothing/mask) && breath)
					var/obj/item/clothing/mask/M = wear_mask
					var/datum/gas_mixture/filtered = M.filter_air(breath)
					loc.assume_air(filtered)

				if(!is_lung_ruptured())
					if(!breath || breath.total_moles < BREATH_MOLES / 5 || breath.total_moles > BREATH_MOLES * 5)
						if(prob(5))
							rupture_lung()

				// Handle filtering
				var/block = FALSE
				if(isnotnull(wear_mask) && HAS_ITEM_FLAGS(wear_mask, ITEM_FLAG_BLOCK_GAS_SMOKE_EFFECT))
					block = TRUE
				if(isnotnull(glasses) && HAS_ITEM_FLAGS(glasses, ITEM_FLAG_BLOCK_GAS_SMOKE_EFFECT))
					block = TRUE
				if(isnotnull(head) && HAS_ITEM_FLAGS(head, ITEM_FLAG_BLOCK_GAS_SMOKE_EFFECT))
					block = TRUE

				if(!block)
					for(var/obj/effect/smoke/chem/smoke in view(1, src))
						if(smoke.reagents.total_volume)
							smoke.reagents.reaction(src, INGEST)
							spawn(5)
								if(isnotnull(smoke))
									smoke.reagents.copy_to(src, 10) // I dunno, maybe the reagents enter the blood stream through the lungs?
							break // If they breathe in the nasty stuff once, no need to continue checking

		else //Still give containing object the chance to interact
			if(isobj(loc))
				var/obj/location_as_object = loc
				location_as_object.handle_internal_lifeform(src, 0)

	handle_breath(breath)

	if(breath)
		loc.assume_air(breath)

		//spread some viruses while we are at it
		if(length(virus2))
			if(prob(10) && get_infection_chance(src))
//				log_debug("[src] : Exhaling some viruses")
				for(var/mob/living/carbon/M in view(1, src))
					spread_disease_to(M)

/mob/living/carbon/human/proc/get_breath_from_internal(volume_needed)
	if(isnotnull(internal))
		if(!contents.Find(internal))
			internal = null
		if(isnull(wear_mask) || !HAS_ITEM_FLAGS(wear_mask, ITEM_FLAG_AIRTIGHT))
			internal = null
		if(internal)
			return internal.remove_air_volume(volume_needed)
		update_internals_icon()
	return null

/mob/living/carbon/human/proc/handle_breath(datum/gas_mixture/breath)
	if(has_trait(/decl/trait/godmode))
		return

	if(isnull(breath) || (breath.total_moles == 0) || suiciding)
		if(reagents.has_reagent(/datum/reagent/inaprovaline))
			return

		if(suiciding)
			adjustOxyLoss(2)//If you are suiciding, you should die a little bit faster
			failed_last_breath = TRUE
			oxygen_alert = max(oxygen_alert, 1)
			return FALSE

		if(health > CONFIG_GET(/decl/configuration_entry/health_threshold_crit))
			adjustOxyLoss(HUMAN_MAX_OXYLOSS)
			failed_last_breath = TRUE
		else
			adjustOxyLoss(HUMAN_CRIT_MAX_OXYLOSS)
			failed_last_breath = TRUE

		oxygen_alert = max(oxygen_alert, 1)

		return FALSE

	var/safe_pressure_min = 16 // Minimum safe partial pressure of breathable gas (usually O2), in kPa
	//var/safe_oxygen_max = 140 // Maximum safe partial pressure of O2, in kPa (Not used for now)
	var/safe_exhaled_max = 10 // Yes it's an arbitrary value who cares?
	var/safe_toxins_max = 0.005
	var/SA_para_min = 1
	var/SA_sleep_min = 5
	var/inhaled_gas_used = 0

	var/breath_pressure = (breath.total_moles * R_IDEAL_GAS_EQUATION * breath.temperature) / BREATH_VOLUME

	var/inhaling
	var/poison
	var/exhaling
	var/no_exhale = FALSE

	var/breath_type
	var/poison_type
	var/exhale_type

	var/failed_inhale = FALSE
	var/failed_exhale = FALSE

	if(isnotnull(species.breath_type))
		breath_type = species.breath_type
		inhaling = breath.gas[breath_type]
	else
		inhaling = /decl/xgm_gas/oxygen

	if(isnotnull(species.poison_type))
		poison_type = species.poison_type
		poison = breath.gas[poison_type]
	else
		poison = /decl/xgm_gas/plasma

	if(isnotnull(species.exhale_type))
		exhale_type = species.exhale_type
		exhaling = breath.gas[exhale_type]
	else
		no_exhale = TRUE

	var/inhale_pp = (inhaling / breath.total_moles) * breath_pressure
	var/toxins_pp = (poison / breath.total_moles) * breath_pressure
	var/exhaled_pp = (exhaling / breath.total_moles) * breath_pressure

	// Not enough to breathe
	if(inhale_pp < safe_pressure_min)
		if(prob(20))
			spawn(0)
				emote("gasp")
		if(inhale_pp > 0)
			var/ratio = inhale_pp/safe_pressure_min
			// Don't fuck them up too fast (space only does HUMAN_MAX_OXYLOSS after all!)
			// The hell? By definition ratio > 1, and HUMAN_MAX_OXYLOSS = 1... why do we even have this?
			adjustOxyLoss(min(5 * (1 - ratio), HUMAN_MAX_OXYLOSS))
			failed_inhale = TRUE
			inhaled_gas_used = inhaling * ratio / 6
		else
			adjustOxyLoss(HUMAN_MAX_OXYLOSS)
			failed_inhale = TRUE

		oxygen_alert = max(oxygen_alert, 1)

	else
		// We're in safe limits
		inhaled_gas_used = inhaling / 6
		oxygen_alert = 0

	breath.adjust_gas(breath_type, -inhaled_gas_used)

	if(!no_exhale)
		breath.adjust_gas(exhale_type, inhaled_gas_used)

	// Too much exhaled gas in the air
	if(exhaled_pp > safe_exhaled_max)
		if(!co2_alert|| prob(15))
			var/word = pick("extremely dizzy", "short of breath", "faint", "confused")
			to_chat(src, SPAN_DANGER("You feel [word]."))

		adjustOxyLoss(HUMAN_MAX_OXYLOSS)
		co2_alert = 1
		failed_exhale = TRUE

	else if(exhaled_pp > safe_exhaled_max * 0.7)
		if(!co2_alert || prob(1))
			var/word = pick("dizzy", "short of breath", "faint", "momentarily confused")
			to_chat(src, SPAN_WARNING("You feel [word]."))

		//scale linearly from 0 to 1 between safe_exhaled_max and safe_exhaled_max*0.7
		var/ratio = 1.0 - (safe_exhaled_max - exhaled_pp) / (safe_exhaled_max * 0.3)

		//give them some oxyloss, up to the limit - we don't want people falling unconcious due to CO2 alone until they're pretty close to safe_exhaled_max.
		if(getOxyLoss() < 50 * ratio)
			adjustOxyLoss(HUMAN_MAX_OXYLOSS)
		co2_alert = 1
		failed_exhale = TRUE

	else if(exhaled_pp > safe_exhaled_max * 0.6)
		if(prob(0.3))
			var/word = pick("a little dizzy", "short of breath")
			to_chat(src, SPAN_WARNING("You feel [word]."))

	else
		co2_alert = 0

	// Too much poison in the air.
	if(toxins_pp > safe_toxins_max)
		var/ratio = (poison/safe_toxins_max) * 10
		if(reagents)
			reagents.add_reagent(/datum/reagent/toxin, clamp(ratio, MIN_PLASMA_DAMAGE, MAX_PLASMA_DAMAGE))
		toxins_alert = max(toxins_alert, 1)
	else
		toxins_alert = 0

	// If there's some other shit in the air lets deal with it here.
	if(breath.gas[/decl/xgm_gas/nitrous_oxide])
		var/SA_pp = (breath.gas[/decl/xgm_gas/nitrous_oxide] / breath.total_moles) * breath_pressure
		// Enough to make us paralysed for a bit
		if(SA_pp > SA_para_min)
			// 3 gives them one second to wake up and run away a bit!
			Paralyse(3)
			// Enough to make us sleep as well
			if(SA_pp > SA_sleep_min)
				set_status_effect(/datum/status_effect/incapacitating/sleeping, min(get_status_effect_time(/datum/status_effect/incapacitating/sleeping) + 4 SECONDS, 20 SECONDS))
		// There is sleeping gas in their lungs, but only a little, so give them a bit of a warning
		else if(SA_pp > 0.15)
			if(prob(20))
				spawn(0)
					emote(pick("giggle", "laugh"))
		breath.adjust_gas(/decl/xgm_gas/nitrous_oxide, -breath.gas[/decl/xgm_gas/nitrous_oxide])

	// Were we able to breathe?
	if(failed_inhale || failed_exhale)
		failed_last_breath = TRUE
	else
		failed_last_breath = FALSE
		adjustOxyLoss(-5)

	// Hot air hurts :(
	if((breath.temperature < species.cold_level_1 || breath.temperature > species.heat_level_1) && !(MUTATION_COLD_RESISTANCE in mutations))
		if(has_trait(/decl/trait/godmode))
			return TRUE

		var/damage = 0
		if(breath.temperature < species.cold_level_1)
			if(prob(20))
				to_chat(src, SPAN_DANGER("You feel your face freezing and icicles forming in your lungs!"))
			if(breath.temperature < species.cold_level_3)
				damage = COLD_GAS_DAMAGE_LEVEL_3
			else if(breath.temperature < species.cold_level_2)
				damage = COLD_GAS_DAMAGE_LEVEL_2
			else
				damage = COLD_GAS_DAMAGE_LEVEL_1
			apply_damage(damage, BURN, "head", used_weapon = "Excessive Cold")
			fire_alert = max(fire_alert, 1)
		else if(breath.temperature > species.heat_level_1)
			if(prob(20))
				to_chat(src, SPAN_DANGER("You feel your face burning and a searing heat in your lungs!"))
			if(breath.temperature > species.heat_level_3)
				damage = HEAT_GAS_DAMAGE_LEVEL_3
			else if(breath.temperature > species.heat_level_2)
				damage = HEAT_GAS_DAMAGE_LEVEL_2
			else
				damage = HEAT_GAS_DAMAGE_LEVEL_1
			apply_damage(damage, BURN, "head", used_weapon = "Excessive Heat")
			fire_alert = max(fire_alert, 2)

		//breathing in hot/cold air also heats/cools you a bit
		var/temp_adj = breath.temperature - bodytemperature
		if(temp_adj < 0)
			temp_adj /= (BODYTEMP_COLD_DIVISOR * 5)	//don't raise temperature as much as if we were directly exposed
		else
			temp_adj /= (BODYTEMP_HEAT_DIVISOR * 5)	//don't raise temperature as much as if we were directly exposed

		var/relative_density = breath.total_moles / (MOLES_CELLSTANDARD * BREATH_PERCENTAGE)
		temp_adj *= relative_density

		if(temp_adj > BODYTEMP_HEATING_MAX)
			temp_adj = BODYTEMP_HEATING_MAX
		if(temp_adj < BODYTEMP_COOLING_MAX)
			temp_adj = BODYTEMP_COOLING_MAX
		//to_world("Breath: [breath.temperature], [src]: [bodytemperature], Adjusting: [temp_adj]")
		bodytemperature += temp_adj
	return TRUE

#undef HUMAN_MAX_OXYLOSS
#undef HUMAN_CRIT_MAX_OXYLOSS

#undef HEAT_GAS_DAMAGE_LEVEL_1
#undef HEAT_GAS_DAMAGE_LEVEL_2
#undef HEAT_GAS_DAMAGE_LEVEL_3

#undef COLD_GAS_DAMAGE_LEVEL_1
#undef COLD_GAS_DAMAGE_LEVEL_2
#undef COLD_GAS_DAMAGE_LEVEL_3