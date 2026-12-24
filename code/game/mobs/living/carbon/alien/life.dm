// Alien larva are quite simple.
/mob/living/carbon/alien/handle_living_steps()
	// GROW!
	update_progression()
	return ..()

/mob/living/carbon/alien/finish_life()
	. = ..()
	update_icons()

// We can see people through walls, and a bit further than them in the dark.
/mob/living/carbon/alien/update_sight()
	. = ..()
	if(stat == DEAD || (MUTATION_XRAY in mutations))
		return
	sight |= SEE_MOBS
	see_in_dark = 4
	see_invisible = SEE_INVISIBLE_LEVEL_TWO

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
	updatehealth()

	if(stat == DEAD)
		blinded = 1
		set_silence(0)
		return
	if(health <= get_death_health())
		death()
		blinded = 1
		set_silence(0)
		return

	// Critically hurt.
	if(getOxyLoss() > 25 || health < 0)
		if(!reagents.has_reagent(/datum/reagent/inaprovaline))
			adjustOxyLoss(1)
		Paralyse(3)

	if(is_paralysed() || is_sleeping())
		blinded = 1
		set_stat(UNCONSCIOUS)
	else
		set_stat(CONSCIOUS)

	if(has_trait(/decl/trait/blind) || is_temporarily_blind())
		blinded = 1

	if(!is_deaf() && ear_damage < 25) // Ear damage heals slowly under this threshold.
		ear_damage = max(ear_damage - 0.05, 0)
