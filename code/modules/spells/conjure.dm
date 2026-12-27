/datum/action/spell/aoe_turf/conjure
	name = "Conjure"
	desc = "This spell conjures objs of the specified types in range."

	var/list/summon_type = list() // The typepaths of what could be summoned.

	var/summon_lifespan = 0 // How long they last for, or 0 if they're permanent.
	var/summon_amt = 1 // How many are summoned.
	var/summon_ignore_density = FALSE // Whether they can be summoned on dense turfs.
	var/summon_ignore_prev_spawn_points = FALSE // Whether each of them has to be summoned on a different turf.

	// The vars of the summoned objects will be replaced with those where they meet.
	// This should have a format of list("emagged" = 1, "name" = "Wizard's Justicebot"), for example.
	var/list/newVars = list()
	var/delay = 1 // How long the caster has to stand still for.

/datum/action/spell/aoe_turf/conjure/cast(list/targets, mob/living/user)
	if(!summon_ignore_density)
		for(var/turf/T in targets)
			if(T.density)
				targets.Remove(T)
	playsound(user, 'sound/items/welder.ogg', 50, 1)

	if(!do_after(user, delay))
		revert_cast(user)
		return

	for(var/i in 1 to summon_amt)
		if(!length(targets))
			break
		var/turf/spawn_place = pick(targets)
		if(summon_ignore_prev_spawn_points)
			targets.Remove(spawn_place)
		var/summoned_type = pick(summon_type)
		if(ispath(summoned_type, /turf))
			spawn_place.change_turf(summoned_type)
			continue

		var/atom/summoned = new summoned_type(spawn_place)
		for(var/var_name in newVars)
			if(var_name in summoned.vars)
				summoned.vars[var_name] = newVars[var_name]
		if(summon_lifespan)
			QDEL_IN(summoned, summon_lifespan)

/datum/action/spell/aoe_turf/conjure/summonEdSwarm //test purposes
	name = "Dispense Wizard Justice"
	desc = "This spell dispenses wizard justice."
	button_icon_state = "ed209"

	summon_type = list(/mob/living/bot/security/ed209)
	summon_amt = 10
	range = 3
	newVars = list("emagged" = 1, "name" = "Wizard's Justicebot")


//This was previously left in the old wizard code, not being included.
//Wasn't sure if I should transfer it here, or to code/datums/spells.dm
//But I decided because it is a conjuration related object it would fit better here
//Feel free to change this, I don't know.
/obj/effect/forcefield
	desc = "A space wizard's magic wall."
	name = "FORCEWALL"
	icon = 'icons/effects/effects.dmi'
	icon_state = "m_shield"
	anchored = TRUE
	opacity = FALSE
	density = TRUE

/obj/effect/forcefield/bullet_act(obj/projectile/Proj, def_zone)
	var/turf/T = GET_TURF(src)
	if(isnotnull(T))
		for(var/mob/M in T)
			Proj.on_hit(M, M.bullet_act(Proj, def_zone))
	return