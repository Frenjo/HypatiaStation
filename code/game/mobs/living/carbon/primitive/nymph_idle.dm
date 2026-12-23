/*
 * Idle Nymphs
 *
 * What diona nymphs do when there's nobody controlling them.
 * They look for light when they're hungry or hurt, eat the weeds and pests in hydroponics trays, and stay near each other.
 */
#define NYMPH_HUNGRY 250	// They start looking for light below this much nutrition.
#define NYMPH_FULL 450		// They stop feeding above this much nutrition.
#define NYMPH_MIN_LIGHT 0.7	// How bright it has to be for light to heal them.
#define NYMPH_MIN_WEEDS 3	// How many weeds and pests a tray needs for them to bother with it.
#define NYMPH_SIGHT 5		// How far away they notice things.

/mob/living/carbon/primitive/nymph
	idle_emotes = list(/decl/emote/scratch, /decl/emote/jump, /decl/emote/monkey/chirp, /decl/emote/tail)

	var/is_feeding = FALSE			// Whether it's hungry or hurt, and wants to stay in the light.
	var/turf/idle_goal = null		// Where it's heading for.
	COOLDOWN_DECLARE(look_cooldown)	// How long until it can look around again.

/mob/living/carbon/primitive/nymph/handle_idle()
	if(isnotnull(client) || stat != CONSCIOUS || !canmove || !isturf(loc) || isnotnull(pulledby))
		idle_goal = null
		return ..()

	if(getBruteLoss() || getToxLoss() || getOxyLoss() || nutrition < NYMPH_HUNGRY)
		is_feeding = TRUE
	else if(nutrition >= NYMPH_FULL)
		is_feeding = FALSE

	if(eat_nearby_weeds())
		return

	var/turf/here = loc
	if(COOLDOWN_FINISHED(src, look_cooldown))
		if(isnotnull(idle_goal)) // It's probably behind a window, so we'll do something else for a while.
			idle_goal = null
			COOLDOWN_START(src, look_cooldown, 30 SECONDS)
		else
			idle_goal = is_feeding ? find_brighter_turf() : find_weedy_turf()
			COOLDOWN_START(src, look_cooldown, isnull(idle_goal) ? 5 SECONDS : 15 SECONDS)
	if(isnotnull(idle_goal))
		if(here == idle_goal || !step_to(src, idle_goal)) // We're either there or can't get there.
			idle_goal = null
		return

	if(here.get_lumcount() >= NYMPH_MIN_LIGHT)
		if(is_feeding)
			idle_about(0, idle_emotes) // This is a good spot, so we'll stay here until we're done.
			return
		if(prob(1))
			var/decl/emote/chirp = GET_DECL_INSTANCE(/decl/emote/monkey/chirp)
			chirp.do_emote(src)
		if(prob(10) && move_to_friend())
			return
		idle_about(10, idle_emotes)
		return

	if(prob(10) && move_to_friend())
		return
	return ..()

// Returns the brightest turf that we can see, or null if none of them are noticeably brighter than here.
/mob/living/carbon/primitive/nymph/proc/find_brighter_turf()
	RETURN_TYPE(/turf)

	var/turf/here = loc
	var/best_light = here.get_lumcount()
	if(best_light >= NYMPH_MIN_LIGHT)
		return null

	best_light += 0.1
	for(var/turf/open/T in oview(NYMPH_SIGHT, src))
		if(isspace(T))
			continue
		var/light = T.get_lumcount()
		if(light > best_light)
			best_light = light
			. = T

// Returns the turf of the nearest tray that needs weeding, or null if we can't see any.
/mob/living/carbon/primitive/nymph/proc/find_weedy_turf()
	RETURN_TYPE(/turf)

	var/best_distance = INFINITY
	for(var/obj/machinery/hydroponics/tray in oview(NYMPH_SIGHT, src))
		var/distance = get_dist(src, tray)
		if(distance < best_distance && tray.weedlevel + tray.pestlevel >= NYMPH_MIN_WEEDS)
			best_distance = distance
			. = tray.loc

// Eats all of the weeds and pests in a tray next to us, and returns TRUE if there were any.
/mob/living/carbon/primitive/nymph/proc/eat_nearby_weeds()
	if(restrained() || istype(wear_mask, /obj/item/clothing/mask/muzzle))
		return FALSE

	for(var/obj/machinery/hydroponics/tray in range(1, src))
		var/amount = tray.weedlevel + tray.pestlevel
		if(amount < NYMPH_MIN_WEEDS || !Adjacent(tray))
			continue
		tray.weedlevel = 0
		tray.pestlevel = 0
		tray.updateicon()
		nutrition = min(nutrition + amount * 5, 500)
		idle_goal = null
		visible_message(SPAN_NOTICE("\The [src] roots through \the [tray], ripping out weeds and pests and eating them noisily."))
		return TRUE
	return FALSE

// Takes a step towards the nearest nymph or diona if they're not already close by, and returns TRUE if we moved.
/mob/living/carbon/primitive/nymph/proc/move_to_friend()
	var/mob/living/carbon/friend = null
	var/best_distance = INFINITY
	for(var/mob/living/carbon/C in oview(NYMPH_SIGHT, src))
		if(C.stat == DEAD)
			continue
		var/mob/living/carbon/human/H = C
		if(!istype(C, /mob/living/carbon/primitive/nymph) && !(istype(H) && istype(H.species, /decl/species/diona)))
			continue
		var/distance = get_dist(src, C)
		if(distance < best_distance)
			best_distance = distance
			friend = C

	if(isnull(friend) || best_distance <= 2)
		return FALSE
	return step_to(src, friend, 2)

#undef NYMPH_HUNGRY
#undef NYMPH_FULL
#undef NYMPH_MIN_LIGHT
#undef NYMPH_MIN_WEEDS
#undef NYMPH_SIGHT