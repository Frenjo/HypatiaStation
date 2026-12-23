/*
 * Nymph Hydroponics
 *
 * Diona nymphs can look after hydroponics trays with their mouths, by clicking on one with an empty hand on help intent.
 * Eating weeds, pests and dead plants feeds them, and they can use their own nutrition to refill the tray.
 */
/mob/living/carbon/primitive/nymph/UnarmedAttack(atom/A, proximity_flag)
	if(a_intent == INTENT_HELP && istype(A, /obj/machinery/hydroponics) && tend_tray(A))
		return
	return ..()

/mob/living/carbon/primitive/nymph/proc/can_tend_trays()
	return !restrained() && !istype(wear_mask, /obj/item/clothing/mask/muzzle)

// Does the first thing that the tray needs, and returns FALSE if we didn't do anything.
/mob/living/carbon/primitive/nymph/proc/tend_tray(obj/machinery/hydroponics/tray)
	if(!can_tend_trays() || tray.harvest) // Harvesting works the same as it does for anybody else.
		return FALSE

	if(tray.dead)
		eat_dead_plant(tray)
		return TRUE
	if(tray.weedlevel > 0 || tray.pestlevel > 0)
		eat_tray_weeds(tray)
		return TRUE
	if(tray.nutrilevel < 10 && refill_nutrients(tray))
		return TRUE
	return tray.waterlevel < 100 && refill_water(tray)

/mob/living/carbon/primitive/nymph/proc/eat_dead_plant(obj/machinery/hydroponics/tray)
	tray.planted = FALSE
	tray.dead = FALSE
	QDEL_NULL(tray.myseed)
	tray.updateicon()
	nutrition = min(nutrition + 50, 500)
	visible_message(
		SPAN_NOTICE("\The [src] chews up the dead plant in \the [tray]."),
		SPAN_NOTICE("You devour the dead plant in \the [tray].")
	)

/mob/living/carbon/primitive/nymph/proc/eat_tray_weeds(obj/machinery/hydroponics/tray)
	nutrition = min(nutrition + (tray.weedlevel + tray.pestlevel) * 5, 500)
	tray.weedlevel = 0
	tray.pestlevel = 0
	tray.updateicon()
	visible_message(
		SPAN_NOTICE("\The [src] roots through \the [tray], ripping out weeds and pests and eating them noisily."),
		SPAN_NOTICE("You root through \the [tray], ripping out weeds and pests and eating them noisily.")
	)

/mob/living/carbon/primitive/nymph/proc/refill_nutrients(obj/machinery/hydroponics/tray)
	if(!spend_nutrition((10 - tray.nutrilevel) * 5))
		to_chat(src, SPAN_WARNING("You haven't eaten enough to refill \the [tray]'s nutrients."))
		return FALSE

	tray.nutrilevel = 10
	tray.updateicon()
	visible_message(
		SPAN_NOTICE("\The [src] secretes a trickle of green liquid into \the [tray]."),
		SPAN_NOTICE("You secrete some nutrients into \the [tray].")
	)
	return TRUE

/mob/living/carbon/primitive/nymph/proc/refill_water(obj/machinery/hydroponics/tray)
	var/amount = 100 - tray.waterlevel
	if(!spend_nutrition(amount * 0.5))
		to_chat(src, SPAN_WARNING("You haven't eaten enough to refill \the [tray]'s water."))
		return FALSE

	tray.waterlevel = 100
	tray.toxic = max(tray.toxic - round(amount / 4), 0) // This dilutes it the same as any other water.
	tray.updateicon()
	visible_message(
		SPAN_NOTICE("\The [src] secretes a trickle of clear liquid into \the [tray]."),
		SPAN_NOTICE("You secrete some water into \the [tray].")
	)
	return TRUE

// Uses up some of our nutrition, and returns FALSE if we don't have enough.
/mob/living/carbon/primitive/nymph/proc/spend_nutrition(amount)
	if(nutrition < amount)
		return FALSE
	nutrition -= amount
	return TRUE