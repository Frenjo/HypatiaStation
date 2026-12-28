/*
 * Stings
 *
 * Powers that affect somebody nearby, without anybody else noticing.
 */
/decl/changeling_power/sting
	aimed = TRUE

	cooldown = 10

/decl/changeling_power/sting/get_aim_problem(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/chosen)
	if((chosen in view(changeling.sting_range, user)) && can_reach(user, chosen, changeling.sting_range))
		return null
	return "We can't reach [chosen]."

/decl/changeling_power/sting/proc/can_reach(mob/living/carbon/user, mob/living/carbon/victim, sting_range)
	if(victim.loc == user.loc)
		return TRUE //target and source are in the same thing
	if(!isturf(user.loc) || !isturf(victim.loc))
		return FALSE //One is inside, the other is outside something.
	return !!AStar(user.loc, victim.loc, /turf/proc/AdjacentTurfs, /turf/proc/Distance, maxnodedepth = sting_range) //If a path exists, good!

// Any extra range is only for one sting.
/decl/changeling_power/sting/pay_costs(mob/living/carbon/user, datum/changeling/changeling)
	. = ..()
	changeling.sting_range = initial(changeling.sting_range)

/decl/changeling_power/sting/apply_power(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	to_chat(user, SPAN_NOTICE("We stealthily sting [victim]."))
	if(isnotnull(victim.mind?.changeling)) // Other changelings aren't affected.
		to_chat(victim, SPAN_WARNING("You feel a tiny prick."))
		return FALSE
	return affect_victim(user, changeling, victim)

// What the sting does. Returns TRUE if it worked.
/decl/changeling_power/sting/proc/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	return FALSE