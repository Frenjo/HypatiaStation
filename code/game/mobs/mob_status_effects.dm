/*
 * Mob Status Effects
 *
 * These are all for the /datum/status_effect with the provided type, and use normal lengths of time such as 5 SECONDS.
 */
/mob
	var/list/status_effects = null // Everything that's affecting us, by its type.

// Returns the effect if we have it.
/mob/proc/get_status_effect(effect_type)
	RETURN_TYPE(/datum/status_effect)

	return status_effects?[effect_type]

// Returns how long an effect has left, or 0 if we don't have it.
/mob/proc/get_status_effect_time(effect_type)
	return get_status_effect(effect_type)?.get_time_left() || 0

// Gives us an effect, or makes it last for the provided duration if it would've worn off sooner.
// Returns the effect, or null if we're immune to it.
/mob/proc/apply_status_effect(effect_type, duration, ignore_immunity = FALSE)
	RETURN_TYPE(/datum/status_effect)

	set_status_effect(effect_type, max(duration, get_status_effect_time(effect_type)), ignore_immunity)
	return get_status_effect(effect_type)

// Makes an effect last for exactly the provided duration, and removes it if that's 0.
/mob/proc/set_status_effect(effect_type, duration, ignore_immunity = FALSE)
	if(GC_DESTROYED(src))
		return
	if(duration <= 0)
		remove_status_effect(effect_type)
		return
	// Being immune doesn't stop something that we already have from being shortened.
	if(!ignore_immunity && duration > get_status_effect_time(effect_type) && is_immune_to_status_effect(effect_type))
		return

	var/datum/status_effect/effect = get_status_effect(effect_type)
	if(isnull(effect))
		new effect_type(src, duration)
	else
		effect.ends_at = world.time + duration

/mob/proc/remove_status_effect(effect_type)
	var/datum/status_effect/effect = get_status_effect(effect_type)
	if(isnotnull(effect))
		qdel(effect)

// Returns TRUE if we can't be given an effect.
/mob/proc/is_immune_to_status_effect(datum/status_effect/effect_type)
	return !istype(src, initial(effect_type.required_mob_type))

/mob/living/is_immune_to_status_effect(datum/status_effect/effect_type)
	if(..())
		return TRUE
	var/required_flag = initial(effect_type.required_flag)
	return isnotnull(required_flag) && !(status_flags & required_flag)

// Returns TRUE if we shouldn't wake up yet.
/mob/proc/stays_asleep()
	return FALSE

/*
 * Steps
 *
 * Everything below here uses steps of 2 seconds instead, see STATUS_STEPS().
 */
// Makes an effect last for a number of steps more or less than it would've done, up to the provided limit.
/mob/proc/adjust_status_steps(effect_type, amount, limit = INFINITY)
	var/duration = get_status_effect_time(effect_type) + amount * STATUS_STEP
	set_status_effect(effect_type, min(max(duration, STATUS_STEPS(amount)), STATUS_STEPS(limit)))

// Returns TRUE if we're stunned, weakened or paralysed. See incapacitated() for everything else that stops us from acting.
/mob/proc/is_stopped()
	return is_paralysed() || is_stunned() || is_weakened()

/*
 * Stunned
 */
// Being exhausted counts as being both stunned and weakened.
/mob/proc/is_stunned()
	return isnotnull(get_status_effect(/datum/status_effect/incapacitating/stunned)) || is_exhausted()

/mob/proc/Stun(amount)
	apply_status_effect(/datum/status_effect/incapacitating/stunned, STATUS_STEPS(amount))

/mob/proc/SetStunned(amount)
	set_status_effect(/datum/status_effect/incapacitating/stunned, STATUS_STEPS(amount))

/mob/proc/AdjustStunned(amount)
	adjust_status_steps(/datum/status_effect/incapacitating/stunned, amount)

/*
 * Weakened
 */
/mob/proc/is_weakened()
	return isnotnull(get_status_effect(/datum/status_effect/incapacitating/weakened)) || is_exhausted()

/mob/proc/Weaken(amount)
	apply_status_effect(/datum/status_effect/incapacitating/weakened, STATUS_STEPS(amount))

/mob/proc/SetWeakened(amount, ignore_immunity = FALSE)
	set_status_effect(/datum/status_effect/incapacitating/weakened, STATUS_STEPS(amount), ignore_immunity)

/mob/proc/AdjustWeakened(amount)
	adjust_status_steps(/datum/status_effect/incapacitating/weakened, amount)

/*
 * Paralysed
 */
/mob/proc/is_paralysed()
	return isnotnull(get_status_effect(/datum/status_effect/incapacitating/paralysed))

/mob/proc/Paralyse(amount, ignore_immunity = FALSE)
	apply_status_effect(/datum/status_effect/incapacitating/paralysed, STATUS_STEPS(amount), ignore_immunity)

/mob/proc/SetParalysis(amount)
	set_status_effect(/datum/status_effect/incapacitating/paralysed, STATUS_STEPS(amount))

/mob/proc/AdjustParalysis(amount)
	adjust_status_steps(/datum/status_effect/incapacitating/paralysed, amount)

/*
 * Exhausted
 */
/mob/proc/is_exhausted()
	return isnotnull(get_status_effect(/datum/status_effect/incapacitating/exhausted))

/*
 * Sleeping
 */
/mob/proc/is_sleeping()
	return isnotnull(get_status_effect(/datum/status_effect/incapacitating/sleeping))

/mob/proc/Sleeping(amount)
	apply_status_effect(/datum/status_effect/incapacitating/sleeping, STATUS_STEPS(amount))

/mob/proc/SetSleeping(amount)
	set_status_effect(/datum/status_effect/incapacitating/sleeping, STATUS_STEPS(amount))

/mob/proc/AdjustSleeping(amount)
	adjust_status_steps(/datum/status_effect/incapacitating/sleeping, amount)

/*
 * Blindness
 */
// This doesn't include the blind trait, or anything else which stops us from seeing.
/mob/proc/is_temporarily_blind()
	return isnotnull(get_status_effect(/datum/status_effect/sense/blinded))

// Returns TRUE if our eyes don't work, no matter if it's permanent or not. See is_sightless() for whether we can see at the moment.
/mob/proc/is_blinded()
	return has_trait(/decl/trait/blind) || is_temporarily_blind()

/mob/proc/blind_eyes(amount)
	apply_status_effect(/datum/status_effect/sense/blinded, STATUS_STEPS(amount))

/mob/proc/set_blindness(amount)
	set_status_effect(/datum/status_effect/sense/blinded, STATUS_STEPS(amount))

/mob/proc/adjust_blindness(amount)
	adjust_status_steps(/datum/status_effect/sense/blinded, amount)

/*
 * Blurry Eyes
 */
/mob/proc/has_blurry_eyes()
	return isnotnull(get_status_effect(/datum/status_effect/sense/blurry_eyes))

/mob/proc/blur_eyes(amount)
	apply_status_effect(/datum/status_effect/sense/blurry_eyes, STATUS_STEPS(amount))

/mob/proc/set_blurriness(amount)
	set_status_effect(/datum/status_effect/sense/blurry_eyes, STATUS_STEPS(amount))

/mob/proc/adjust_blurriness(amount, limit = INFINITY)
	adjust_status_steps(/datum/status_effect/sense/blurry_eyes, amount, limit = limit)

/*
 * Deafness
 */
// Returns TRUE if we can't hear anything, no matter if it's permanent or not.
/mob/proc/is_deaf()
	return has_trait(/decl/trait/deaf) || isnotnull(get_status_effect(/datum/status_effect/sense/deafened))

/mob/proc/deafen(amount)
	apply_status_effect(/datum/status_effect/sense/deafened, STATUS_STEPS(amount))

/mob/proc/set_deafness(amount)
	set_status_effect(/datum/status_effect/sense/deafened, STATUS_STEPS(amount))

/mob/proc/adjust_deafness(amount)
	adjust_status_steps(/datum/status_effect/sense/deafened, amount)

/*
 * Stuttering
 */
/mob/proc/is_stuttering()
	return isnotnull(get_status_effect(/datum/status_effect/speech/stuttering))

/mob/proc/make_stutter(amount)
	apply_status_effect(/datum/status_effect/speech/stuttering, STATUS_STEPS(amount))

/mob/proc/set_stuttering(amount)
	set_status_effect(/datum/status_effect/speech/stuttering, STATUS_STEPS(amount))

/mob/proc/adjust_stuttering(amount)
	adjust_status_steps(/datum/status_effect/speech/stuttering, amount)

/*
 * Slurring
 */
/mob/proc/is_slurring()
	return isnotnull(get_status_effect(/datum/status_effect/speech/slurring))

/mob/proc/set_slurring(amount)
	set_status_effect(/datum/status_effect/speech/slurring, STATUS_STEPS(amount))

/mob/proc/adjust_slurring(amount)
	adjust_status_steps(/datum/status_effect/speech/slurring, amount)

/*
 * Silence
 */
// This doesn't include the mute trait.
/mob/proc/is_silenced()
	return isnotnull(get_status_effect(/datum/status_effect/speech/silenced))

/mob/proc/silence(amount)
	apply_status_effect(/datum/status_effect/speech/silenced, STATUS_STEPS(amount))

/mob/proc/set_silence(amount)
	set_status_effect(/datum/status_effect/speech/silenced, STATUS_STEPS(amount))

/mob/proc/adjust_silence(amount)
	adjust_status_steps(/datum/status_effect/speech/silenced, amount)

/*
 * Confusion
 */
/mob/proc/is_confused()
	return isnotnull(get_status_effect(/datum/status_effect/mental/confused))

/mob/proc/confuse(amount)
	apply_status_effect(/datum/status_effect/mental/confused, STATUS_STEPS(amount))

/mob/proc/set_confusion(amount)
	set_status_effect(/datum/status_effect/mental/confused, STATUS_STEPS(amount))

/mob/proc/adjust_confusion(amount, limit = INFINITY)
	adjust_status_steps(/datum/status_effect/mental/confused, amount, limit = limit)

/*
 * Drowsiness
 */
/mob/proc/make_drowsy(amount)
	apply_status_effect(/datum/status_effect/mental/drowsy, STATUS_STEPS(amount))

/mob/proc/set_drowsiness(amount)
	set_status_effect(/datum/status_effect/mental/drowsy, STATUS_STEPS(amount))

/mob/proc/adjust_drowsiness(amount, limit = INFINITY)
	adjust_status_steps(/datum/status_effect/mental/drowsy, amount, limit = limit)

/*
 * Drugs
 */
/mob/proc/is_druggy()
	return isnotnull(get_status_effect(/datum/status_effect/mental/druggy))

/mob/proc/make_druggy(amount)
	apply_status_effect(/datum/status_effect/mental/druggy, STATUS_STEPS(amount))

/*
 * Shaking
 *
 * Being dizzy or jittery uses a strength from 0 to SHAKING_MAX_STRENGTH instead of steps.
 */
/mob/proc/adjust_shaking(effect_type, amount)
	var/duration = get_status_effect_time(effect_type) + amount * SHAKING_STRENGTH_DURATION
	set_status_effect(effect_type, min(duration, SHAKING_MAX_STRENGTH * SHAKING_STRENGTH_DURATION))

/mob/proc/set_dizziness(amount)
	set_status_effect(/datum/status_effect/shaking/dizzy, amount * SHAKING_STRENGTH_DURATION)

/mob/proc/adjust_dizziness(amount)
	adjust_shaking(/datum/status_effect/shaking/dizzy, amount)

/mob/proc/set_jitteriness(amount)
	set_status_effect(/datum/status_effect/shaking/jittery, amount * SHAKING_STRENGTH_DURATION)

/mob/proc/adjust_jitteriness(amount)
	adjust_shaking(/datum/status_effect/shaking/jittery, amount)

// Makes us visibly shake for at least the provided duration, which uses normal lengths of time.
/mob/proc/make_jittery(duration)
	apply_status_effect(/datum/status_effect/shaking/jittery, SHAKING_MIN_STRENGTH * SHAKING_STRENGTH_DURATION + duration)

/*
 * Hallucinations
 *
 * These use normal lengths of time instead of steps.
 */
/mob/proc/is_hallucinating()
	return isnotnull(get_status_effect(/datum/status_effect/hallucinating))

/mob/proc/hallucinate(duration)
	apply_status_effect(/datum/status_effect/hallucinating, duration)

/mob/proc/set_hallucinations(duration)
	set_status_effect(/datum/status_effect/hallucinating, duration)

/mob/proc/adjust_hallucinations(duration, limit = INFINITY)
	set_hallucinations(min(get_status_effect_time(/datum/status_effect/hallucinating) + duration, limit))