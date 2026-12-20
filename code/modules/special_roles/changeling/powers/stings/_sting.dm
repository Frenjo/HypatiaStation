/*
 * Stings
 *
 * Powers that affect somebody nearby, without anybody else noticing.
 */
/decl/changeling_power/sting
	cooldown = 10

// Returns who the user wants to sting, or null if they can't be reached.
/decl/changeling_power/sting/proc/choose_victim(mob/living/carbon/user, datum/changeling/changeling)
	RETURN_TYPE(/mob/living/carbon)

	var/list/mob/living/carbon/victims = list()
	for(var/mob/living/carbon/nearby_mob in oview(changeling.sting_range, user))
		victims.Add(nearby_mob)
	if(!length(victims))
		to_chat(user, SPAN_WARNING("There's nobody close enough to sting."))
		return null

	var/mob/living/carbon/victim = input(user, "Who will we sting?") as null | anything in victims
	if(isnull(victim))
		return null
	if(!(victim in view(changeling.sting_range, user)) || !can_reach(user, victim, changeling.sting_range))
		to_chat(user, SPAN_WARNING("We can't reach [victim]."))
		return null
	if(isnull(get_usable_changeling(user)))
		return null
	return victim

/decl/changeling_power/sting/proc/can_reach(mob/living/carbon/user, mob/living/carbon/victim, sting_range)
	if(victim.loc == user.loc)
		return TRUE //target and source are in the same thing
	if(!isturf(user.loc) || !isturf(victim.loc))
		return FALSE //One is inside, the other is outside something.
	return !!AStar(user.loc, victim.loc, /turf/proc/AdjacentTurfs, /turf/proc/Distance, maxnodedepth = sting_range) //If a path exists, good!

/decl/changeling_power/sting/choose_target(mob/living/carbon/user, datum/changeling/changeling)
	return choose_victim(user, changeling)

// Any extra range is only for one sting.
/decl/changeling_power/sting/pay_costs(mob/living/carbon/user, datum/changeling/changeling)
	. = ..()
	changeling.sting_range = 1

/decl/changeling_power/sting/apply_power(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	if(!deliver_sting(user, victim))
		return FALSE
	return affect_victim(user, changeling, victim)

// Returns TRUE if the provided victim will be affected, which other changelings aren't.
/decl/changeling_power/sting/proc/deliver_sting(mob/living/carbon/user, mob/living/carbon/victim)
	to_chat(user, SPAN_NOTICE("We stealthily sting [victim]."))
	if(isnull(victim.mind?.changeling))
		return TRUE
	to_chat(victim, SPAN_WARNING("You feel a tiny prick."))
	return FALSE

// What the sting does. Returns TRUE if it worked.
/decl/changeling_power/sting/proc/affect_victim(mob/living/carbon/user, datum/changeling/changeling, mob/living/carbon/victim)
	return FALSE