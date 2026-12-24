// Alien larva are quite simple.
/mob/living/carbon/alien/handle_living_steps()
	// GROW!
	update_progression()
	return ..()

/mob/living/carbon/alien/finish_life()
	. = ..()
	update_icons()

/mob/living/carbon/alien/handle_mutations_and_radiation()
	// Currently both Dionaea and larvae like to eat radiation, so I'm defining the
	// rad absorbtion here. This will need to be changed if other baby aliens are added.
	if(!radiation)
		return

	var/rads = radiation / 25
	radiation -= rads
	nutrition += rads
	heal_overall_damage(rads, rads)
	adjustOxyLoss(-rads)
	adjustToxLoss(-rads)
	return

/mob/living/carbon/alien/handle_environment(datum/gas_mixture/enviroment)
	//TODO: Work out if larvae breathe/suffer from pressure/suffer from heat.
	if(isnull(enviroment))
		return

// Our body temperature never settles back down, so this hurts us instead of heating us up.
/mob/living/carbon/alien/handle_burning(burn_temperature)
	if(burn_temperature > BODYTEMP_HEAT_DAMAGE_LIMIT)
		take_overall_damage(0, 3)

/mob/living/carbon/alien/handle_chemicals_in_body()
	return // Nothing yet. Maybe check it out at a later date.

/mob/living/carbon/alien/handle_regular_status_updates()
	// TODO: sleep, blind, stunned, paralyzed?
	return

/mob/living/carbon/alien/handle_regular_hud_updates()
	return //TODO: Not sure what to do with this yet.