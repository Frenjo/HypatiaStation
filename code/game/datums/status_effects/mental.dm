/*
 * Mental Effects
 *
 * These all cloud their owner's mind.
 */
/datum/status_effect/mental

// Makes them stumble in random directions.
/datum/status_effect/mental/confused

// Slows them down, blurs their vision and sometimes sends them to sleep.
/datum/status_effect/mental/drowsy
	tick_interval = STATUS_STEP
	required_mob_type = /mob/living/carbon

/datum/status_effect/mental/drowsy/tick()
	if(owner.stat == DEAD)
		return

	owner.blur_eyes(2)
	if(prob(5))
		owner.AdjustSleeping(1)
		owner.Paralyse(5)

// Makes everything look very colourful.
/datum/status_effect/mental/druggy