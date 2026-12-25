#define HEAT_DAMAGE_LEVEL_1 2 //Amount of damage applied when your body temperature just passes the 360.15k safety point
#define HEAT_DAMAGE_LEVEL_2 4 //Amount of damage applied when your body temperature passes the 400K point
#define HEAT_DAMAGE_LEVEL_3 8 //Amount of damage applied when your body temperature passes the 1000K point

#define COLD_DAMAGE_LEVEL_1 0.5 //Amount of damage applied when your body temperature just passes the 260.15k safety point
#define COLD_DAMAGE_LEVEL_2 1.5 //Amount of damage applied when your body temperature passes the 200K point
#define COLD_DAMAGE_LEVEL_3 3 //Amount of damage applied when your body temperature passes the 120K point

/mob/living/carbon/human/handle_environment(datum/gas_mixture/environment)
	if(isnull(environment))
		return

	//Stuff like the xenomorph's plasma regen happens here.
	species.handle_environment_special(src)

	// This has to come first as everything below is skipped in normal air, which can still have plasma in it.
	handle_contaminants(environment)

	//Moved pressure calculations here for use in skip-processing check.
	var/pressure = environment.return_pressure()
	var/adjusted_pressure = calculate_affecting_pressure(pressure) //Returns how much pressure actually affects the mob.

	if(!isspace(GET_TURF(src))) //space is not meant to change your body temperature.
		var/loc_temp = T0C
		if(ismecha(loc))
			var/obj/mecha/M = loc
			loc_temp = M.return_temperature()
		else if(isspace(GET_TURF(src)))
		else if(istype(loc, /obj/machinery/atmospherics/unary/cryo_cell))
			var/obj/machinery/atmospherics/unary/cryo_cell/cell = loc
			loc_temp = cell.air_contents.temperature
		else
			loc_temp = environment.temperature

		if(adjusted_pressure < species.warning_high_pressure && adjusted_pressure > species.warning_low_pressure && abs(loc_temp - bodytemperature) < 20 && bodytemperature < species.heat_level_1 && bodytemperature > species.cold_level_1)
			pressure_alert = 0
			return // Temperatures are within normal ranges, fuck all this processing. ~Ccomp

		//Body temperature adjusts depending on surrounding atmosphere based on your thermal protection
		var/temp_adj = 0
		if(loc_temp < bodytemperature)			//Place is colder than we are
			var/thermal_protection = get_cold_protection(loc_temp) //This returns a 0 - 1 value, which corresponds to the percentage of protection based on what you're wearing and what you're exposed to.
			if(thermal_protection < 1)
				temp_adj = (1 - thermal_protection) * ((loc_temp - bodytemperature) / BODYTEMP_COLD_DIVISOR)	//this will be negative
		else if(loc_temp > bodytemperature)			//Place is hotter than we are
			var/thermal_protection = get_heat_protection(loc_temp) //This returns a 0 - 1 value, which corresponds to the percentage of protection based on what you're wearing and what you're exposed to.
			if(thermal_protection < 1)
				temp_adj = (1 - thermal_protection) * ((loc_temp - bodytemperature) / BODYTEMP_HEAT_DIVISOR)

		//Use heat transfer as proportional to the gas density. However, we only care about the relative density vs standard 101 kPa/20 C air. Therefore we can use mole ratios
		var/relative_density = environment.total_moles / MOLES_CELLSTANDARD
		temp_adj *= relative_density

		if(temp_adj > BODYTEMP_HEATING_MAX)
			temp_adj = BODYTEMP_HEATING_MAX
		if(temp_adj < BODYTEMP_COOLING_MAX)
			temp_adj = BODYTEMP_COOLING_MAX
		//to_world("Environment: [loc_temp], [src]: [bodytemperature], Adjusting: [temp_adj]")
		bodytemperature += temp_adj

	// +/- 50 degrees from 310.15K is the 'safe' zone, where no damage is dealt.
	if(bodytemperature > species.heat_level_1)
		//Body temperature is too hot.
		fire_alert = max(fire_alert, 1)
		if(has_trait(/decl/trait/godmode))
			return TRUE	//godmode

		var/burn_damage = 0
		if(bodytemperature < species.heat_level_2)
			burn_damage = HEAT_DAMAGE_LEVEL_1
		else if(bodytemperature < species.heat_level_3)
			burn_damage = HEAT_DAMAGE_LEVEL_2
		else
			burn_damage = HEAT_DAMAGE_LEVEL_3
		take_overall_damage(burn = burn_damage, used_weapon = "High Body Temperature")
		fire_alert = max(fire_alert, 2)

	else if(bodytemperature < species.cold_level_1)
		fire_alert = max(fire_alert, 1)
		if(has_trait(/decl/trait/godmode))
			return TRUE	//godmode

		if(!istype(loc, /obj/machinery/atmospherics/unary/cryo_cell))
			var/burn_damage = 0
			if(bodytemperature < species.cold_level_3)
				burn_damage = COLD_DAMAGE_LEVEL_3
			else if(bodytemperature < species.cold_level_2)
				burn_damage = COLD_DAMAGE_LEVEL_2
			else
				burn_damage = COLD_DAMAGE_LEVEL_1
			take_overall_damage(burn = burn_damage, used_weapon = "Low Body Temperature")
			fire_alert = max(fire_alert, 1)

	// Account for massive pressure differences.  Done by Polymorph
	// Made it possible to actually have something that can protect against high pressure... Done by Errorage. Polymorph now has an axe sticking from his head for his previous hardcoded nonsense!
	if(has_trait(/decl/trait/godmode))
		return TRUE	//godmode

	if(adjusted_pressure >= species.hazard_high_pressure)
		var/pressure_damage = min(((adjusted_pressure / species.hazard_high_pressure) - 1) * PRESSURE_DAMAGE_COEFFICIENT , MAX_HIGH_PRESSURE_DAMAGE)
		take_overall_damage(brute = pressure_damage, used_weapon = "High Pressure")
		pressure_alert = 2
	else if(adjusted_pressure >= species.warning_high_pressure)
		pressure_alert = 1
	else if(adjusted_pressure >= species.warning_low_pressure)
		pressure_alert = 0
	else if(adjusted_pressure >= species.hazard_low_pressure || (MUTATION_COLD_RESISTANCE in mutations))
		pressure_alert = -1
	else
		pressure_alert = -2
		if(stat != DEAD) // Otherwise bodies left in space would keep on getting worse.
			take_overall_damage(brute = LOW_PRESSURE_DAMAGE, used_weapon = "Low Pressure")

// Handles gases which contaminate our clothes and burn us, such as plasma.
/mob/living/carbon/human/proc/handle_contaminants(datum/gas_mixture/environment)
	if(has_trait(/decl/trait/godmode))
		return

	var/decl/xgm_gas_data/gas_data = GET_DECL_INSTANCE(/decl/xgm_gas_data)
	for(var/gas_path, gas_moles in environment.gas)
		if(gas_data.flags[gas_path] & XGM_GAS_CONTAMINANT && gas_moles > gas_data.overlay_limit[gas_path] + 1)
			pl_effects()
			return

/mob/living/carbon/human/calculate_affecting_pressure(pressure)
	..()
	var/pressure_difference = abs(pressure - ONE_ATMOSPHERE)
	var/pressure_adjustment_coefficient = 1	//Determins how much the clothing you are wearing protects you in percent.

	if(isnotnull(head) && HAS_ITEM_FLAGS(head, ITEM_FLAG_STOPS_PRESSURE_DAMAGE))
		pressure_adjustment_coefficient -= PRESSURE_HEAD_REDUCTION_COEFFICIENT

	if(isnotnull(wear_suit) && HAS_ITEM_FLAGS(wear_suit, ITEM_FLAG_STOPS_PRESSURE_DAMAGE))
		pressure_adjustment_coefficient -= PRESSURE_SUIT_REDUCTION_COEFFICIENT

		//Handles breaches in your space suit. 10 suit damage equals a 100% loss of pressure reduction.
		if(istype(wear_suit, /obj/item/clothing/suit/space))
			var/obj/item/clothing/suit/space/S = wear_suit
			if(S.can_breach && S.damage)
				var/pressure_loss = S.damage * 0.1
				pressure_adjustment_coefficient += pressure_loss

	pressure_adjustment_coefficient = min(1, max(pressure_adjustment_coefficient, 0)) //So it isn't less than 0 or larger than 1.

	pressure_difference = pressure_difference * pressure_adjustment_coefficient

	if(pressure > ONE_ATMOSPHERE)
		return ONE_ATMOSPHERE + pressure_difference
	else
		return ONE_ATMOSPHERE - pressure_difference

/mob/living/carbon/human/proc/stabilize_body_temperature()
	if(HAS_SPECIES_FLAGS(species, SPECIES_FLAG_IS_SYNTHETIC))
		bodytemperature += get_heat_gain()		//just keep putting out heat.
		return

	var/body_temperature_difference = species.body_temperature - bodytemperature

	if(abs(body_temperature_difference) < 0.5)
		return //fuck this precision
	if(on_fire)
		return //too busy for pesky convection

	if(bodytemperature < species.cold_level_1) //260.15 is 310.15 - 50, the temperature where you start to feel effects.
		if(nutrition >= 2) //If we are very, very cold we'll use up quite a bit of nutriment to heat us up.
			nutrition -= 2
		var/recovery_amt = max((body_temperature_difference / BODYTEMP_AUTORECOVERY_DIVISOR), BODYTEMP_AUTORECOVERY_MINIMUM)
		//to_world("Cold. Difference = [body_temperature_difference]. Recovering [recovery_amt]")
//		log_debug("Cold. Difference = [body_temperature_difference]. Recovering [recovery_amt]")
		bodytemperature += recovery_amt
	else if(species.cold_level_1 <= bodytemperature && bodytemperature <= species.heat_level_1)
		var/recovery_amt = body_temperature_difference / BODYTEMP_AUTORECOVERY_DIVISOR
		//to_world("Norm. Difference = [body_temperature_difference]. Recovering [recovery_amt]")
//		log_debug("Norm. Difference = [body_temperature_difference]. Recovering [recovery_amt]")
		bodytemperature += recovery_amt
	else if(bodytemperature > species.heat_level_1) //360.15 is 310.15 + 50, the temperature where you start to feel effects.
		//We totally need a sweat system cause it totally makes sense...~
		var/recovery_amt = min((body_temperature_difference / BODYTEMP_AUTORECOVERY_DIVISOR), -BODYTEMP_AUTORECOVERY_MINIMUM)	//We're dealing with negative numbers
		//to_world("Hot. Difference = [body_temperature_difference]. Recovering [recovery_amt]")
//		log_debug("Hot. Difference = [body_temperature_difference]. Recovering [recovery_amt]")
		bodytemperature += recovery_amt

//This proc returns a number made up of the flags for body parts which you are protected on. (such as HEAD, UPPER_TORSO, LOWER_TORSO, etc. See setup.dm for the full list)
/mob/living/carbon/human/proc/get_heat_protection_flags(temperature) //Temperature is the temperature you're being exposed to.
	. = 0
	for(var/obj/item/clothing/worn in list(head, wear_suit, wear_uniform, shoes, gloves, wear_mask))
		if(worn.max_heat_protection_temperature && worn.max_heat_protection_temperature >= temperature)
			. |= worn.heat_protection

//See proc/get_heat_protection_flags(temperature) for the description of this proc.
/mob/living/carbon/human/proc/get_cold_protection_flags(temperature)
	. = 0
	for(var/obj/item/clothing/worn in list(head, wear_suit, wear_uniform, shoes, gloves, wear_mask))
		if(worn.min_cold_protection_temperature && worn.min_cold_protection_temperature <= temperature)
			. |= worn.cold_protection

// Returns how protected we are from 0 to 1, going by the flags of the body parts that are covered.
/mob/living/carbon/human/proc/get_thermal_protection(protection_flags)
	. = 0
	if(protection_flags & HEAD)
		. += THERMAL_PROTECTION_HEAD
	if(protection_flags & UPPER_TORSO)
		. += THERMAL_PROTECTION_UPPER_TORSO
	if(protection_flags & LOWER_TORSO)
		. += THERMAL_PROTECTION_LOWER_TORSO
	if(protection_flags & LEG_LEFT)
		. += THERMAL_PROTECTION_LEG_LEFT
	if(protection_flags & LEG_RIGHT)
		. += THERMAL_PROTECTION_LEG_RIGHT
	if(protection_flags & FOOT_LEFT)
		. += THERMAL_PROTECTION_FOOT_LEFT
	if(protection_flags & FOOT_RIGHT)
		. += THERMAL_PROTECTION_FOOT_RIGHT
	if(protection_flags & ARM_LEFT)
		. += THERMAL_PROTECTION_ARM_LEFT
	if(protection_flags & ARM_RIGHT)
		. += THERMAL_PROTECTION_ARM_RIGHT
	if(protection_flags & HAND_LEFT)
		. += THERMAL_PROTECTION_HAND_LEFT
	if(protection_flags & HAND_RIGHT)
		. += THERMAL_PROTECTION_HAND_RIGHT

	return min(1, .)

/mob/living/carbon/human/proc/get_heat_protection(temperature) //Temperature is the temperature you're being exposed to.
	return get_thermal_protection(get_heat_protection_flags(temperature))

/mob/living/carbon/human/proc/get_cold_protection(temperature)
	if(MUTATION_COLD_RESISTANCE in mutations)
		return 1 //Fully protected from the cold.

	temperature = max(temperature, 2.7) //There is an occasional bug where the temperature is miscalculated in ares with a small amount of gas on them, so this is necessary to ensure that that bug does not affect this calculation. Space's temperature is 2.7K and most suits that are intended to protect against any cold, protect down to 2.0K.
	return get_thermal_protection(get_cold_protection_flags(temperature))

/mob/living/carbon/human/handle_burning(burn_temperature)
	var/thermal_protection = get_heat_protection(burn_temperature)

	if(thermal_protection < 1 && bodytemperature < burn_temperature)
		bodytemperature += round(BODYTEMP_HEATING_MAX * (1 - thermal_protection), 1)

#undef HEAT_DAMAGE_LEVEL_1
#undef HEAT_DAMAGE_LEVEL_2
#undef HEAT_DAMAGE_LEVEL_3

#undef COLD_DAMAGE_LEVEL_1
#undef COLD_DAMAGE_LEVEL_2
#undef COLD_DAMAGE_LEVEL_3