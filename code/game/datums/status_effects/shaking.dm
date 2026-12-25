/*
 * Shaking Effects
 *
 * These get weaker as they wear off, and only do anything once they're strong enough.
 */
/datum/status_effect/shaking
	required_mob_type = /mob/living/carbon/human

	var/is_shaking = FALSE

/datum/status_effect/shaking/process()
	. = ..()
	if(!GC_DESTROYED(src) && !is_shaking && get_strength() > SHAKING_MIN_STRENGTH)
		shake()

/datum/status_effect/shaking/on_remove()
	. = ..()
	if(is_shaking)
		stop_shaking()

// Resting makes these wear off faster.
/datum/status_effect/shaking/get_speed()
	var/mob/living/living_owner = owner
	return living_owner.resting ? 5 : ..()

// There's nothing to show until we're strong enough.
/datum/status_effect/shaking/should_show_alert()
	return is_shaking && ..()

// Returns how strong we are, up to SHAKING_MAX_STRENGTH.
// This only changes every couple of seconds, as dizziness is only smooth while its strength stays the same.
/datum/status_effect/shaking/proc/get_strength()
	return round(get_time_left() / SHAKING_STRENGTH_DURATION, 3)

/datum/status_effect/shaking/proc/shake()
	set waitfor = FALSE

	is_shaking = TRUE
	start_shaking()
	owner.update_status_alerts()
	while(!GC_DESTROYED(src))
		var/strength = get_strength()
		if(strength <= SHAKING_MIN_STRENGTH)
			is_shaking = FALSE
			stop_shaking()
			owner.update_status_alerts()
			return
		update_shaking(strength)
		sleep(1)

// Called when we've become strong enough to do something.
/datum/status_effect/shaking/proc/start_shaking()
	return

// Called constantly while we're strong enough.
/datum/status_effect/shaking/proc/update_shaking(strength)
	return

// Called when we've worn off, or aren't strong enough anymore.
/datum/status_effect/shaking/proc/stop_shaking()
	return

// Makes their view sway around.
/datum/status_effect/shaking/dizzy
	alert_name = "Dizzy"
	alert_desc = "The room won't stop spinning. Resting makes this wear off faster."
	alert_icon_state = "dizzy"

/datum/status_effect/shaking/dizzy/get_examine_text(pronoun, verb_is)
	return (is_shaking && owner.stat == CONSCIOUS && !owner.is_lying_down()) ? SPAN_WARNING("[pronoun] [verb_is] swaying on the spot.") : null

/datum/status_effect/shaking/dizzy/update_shaking(strength)
	var/client/owner_client = owner.client
	if(isnull(owner_client))
		return
	var/amplitude = strength * (sin(strength * 0.044 * world.time) + 1) / 70
	owner_client.pixel_x = amplitude * sin(0.008 * strength * world.time)
	owner_client.pixel_y = amplitude * cos(0.008 * strength * world.time)

/datum/status_effect/shaking/dizzy/stop_shaking()
	var/client/owner_client = owner.client
	if(isnull(owner_client))
		return
	owner_client.pixel_x = 0
	owner_client.pixel_y = 0

// Makes them visibly shake.
/datum/status_effect/shaking/jittery
	alert_name = "Jittery"
	alert_desc = "You can't stop shaking. Resting makes this wear off faster."
	alert_icon_state = "jittery"

	// Where they were before they started shaking.
	var/old_pixel_x = 0
	var/old_pixel_y = 0

/datum/status_effect/shaking/jittery/get_examine_text(pronoun, verb_is)
	if(!is_shaking)
		return null
	switch(get_strength())
		if(300 to INFINITY)
			return SPAN_DANGER("[pronoun] [verb_is] convulsing violently!")
		if(200 to 300)
			return SPAN_WARNING("[pronoun] [verb_is] extremely jittery.")
		else
			return SPAN_WARNING("[pronoun] [verb_is] twitching ever so slightly.")

/datum/status_effect/shaking/jittery/start_shaking()
	old_pixel_x = owner.pixel_x
	old_pixel_y = owner.pixel_y

/datum/status_effect/shaking/jittery/update_shaking(strength)
	var/amplitude = min(4, strength / 100)
	owner.pixel_x = old_pixel_x + rand(-amplitude, amplitude)
	owner.pixel_y = old_pixel_y + rand(-amplitude / 3, amplitude / 3)

/datum/status_effect/shaking/jittery/stop_shaking()
	owner.pixel_x = old_pixel_x
	owner.pixel_y = old_pixel_y