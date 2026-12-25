/*
 * Speech Effects
 *
 * These all change how their owner speaks.
 */
/datum/status_effect/speech

// This stays set for as long as they still have something wrong with their speech, see handle_speech_problems().
/datum/status_effect/speech/on_apply()
	. = ..()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.speech_problem_flag = 1

/datum/status_effect/speech/stuttering

// This also dulls a little bit of pain, as it's usually from being drunk.
/datum/status_effect/speech/slurring

// Stops them from speaking. This is separate from the mute trait, which never wears off.
/datum/status_effect/speech/silenced
	alert_name = "Silenced"
	alert_desc = "You can't speak."
	alert_icon_state = "silenced"