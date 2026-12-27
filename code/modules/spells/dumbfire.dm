/*
 * Dumbfire Spells
 *
 * These fire a projectile in the direction that the caster is facing.
 */
/datum/action/spell/targeted/projectile/dumbfire/choose_targets(mob/living/user)
	var/turf/T = get_step(GET_TURF(user), user.dir)
	return isnotnull(T) ? list(T) : list() // There's nothing past the edge of the map.