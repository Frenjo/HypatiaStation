/*
 * Dumbfire Spells
 *
 * These fly in the direction that the caster is facing, until they hit something.
 */
/datum/action/spell/targeted/projectile/dumbfire
	proj_type = /datum/action/spell

	proj_homing = FALSE
	proj_trigger_range = 1
	proj_lifespan = 100

/datum/action/spell/targeted/projectile/dumbfire/choose_targets(mob/living/user)
	var/turf/T = GET_TURF(user)
	for(var/i in 1 to range - 1)
		var/turf/new_turf = get_step(T, user.dir)
		if(isnull(new_turf) || new_turf.density)
			break
		T = new_turf
	return list(T)

// Anybody nearby or anything in the way sets this off, it affects their turf instead of them.
/datum/action/spell/targeted/projectile/dumbfire/get_hit(obj/effect/spell_projectile/projectile, atom/destination, mob/living/user, is_blocked)
	if(is_blocked)
		return projectile.loc
	var/mob/living/victim = locate(/mob/living) in range(projectile, proj_trigger_range) - user
	return victim?.loc