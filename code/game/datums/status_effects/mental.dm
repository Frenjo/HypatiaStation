/*
 * Mental Effects
 *
 * These all cloud their owner's mind.
 */
/datum/status_effect/mental

// Makes them stumble in random directions.
/datum/status_effect/mental/confused
	alert_name = "Confused"
	alert_desc = "You can't tell which way you're going."
	alert_icon_state = "confused"

/datum/status_effect/mental/confused/get_examine_text(pronoun, verb_is)
	return owner.stat == CONSCIOUS ? SPAN_WARNING("[pronoun] [verb_is] looking around in confusion.") : null

// Slows them down, blurs their vision and sometimes sends them to sleep.
/datum/status_effect/mental/drowsy
	tick_interval = STATUS_STEP
	required_mob_type = /mob/living/carbon

	alert_name = "Drowsy"
	alert_desc = "You're struggling to stay awake, which stops you from running properly."
	alert_icon_state = "drowsy"

/datum/status_effect/mental/drowsy/tick()
	if(owner.stat == DEAD)
		return

	owner.blur_eyes(2)
	if(prob(5))
		owner.AdjustSleeping(1)
		owner.Paralyse(5)

// Walking is already slow enough.
/datum/status_effect/mental/drowsy/get_movement_delay()
	var/mob/living/living_owner = owner
	return IS_RUNNING(living_owner) ? 6 : ..()

/datum/status_effect/mental/drowsy/get_examine_text(pronoun, verb_is)
	return owner.stat == CONSCIOUS ? SPAN_WARNING("[pronoun] [verb_is] struggling to stay awake.") : null

// Makes everything look very colourful.
/datum/status_effect/mental/druggy
	start_message = "Everything looks so colourful!"
	end_message = "The colours fade away."

	alert_name = "Drugged"
	alert_desc = "Everything looks very colourful."
	alert_icon_state = "drugged"