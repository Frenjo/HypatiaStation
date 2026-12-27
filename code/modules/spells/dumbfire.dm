/*
 * Dumbfire Spells
 *
 * These fire a projectile towards whatever the caster clicks on, no matter how far away it is.
 */
/datum/action/spell/targeted/projectile/dumbfire/get_aimed_target(atom/clicked)
	return GET_TURF(clicked) != GET_TURF(owner) ? clicked : null // Otherwise they'd be firing it at themselves.