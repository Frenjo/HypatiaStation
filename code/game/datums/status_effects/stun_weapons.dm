/*
 * Stun Weapon Effects
 */
// This lasts for as long as somebody has taser electrodes stuck in them. See /datum/component/taser_wire.
/datum/status_effect/tased
	required_mob_type = /mob/living/carbon

	tick_interval = 0.2 SECONDS

	alert_name = "Tased"
	alert_desc = "You're being tased! Resist to pull the electrodes out, if you still can."
	alert_icon_state = "stunned"

	var/list/datum/component/taser_wire/wires = list() // Everything that's tasing them.
	var/being_removed = FALSE // Whether somebody is already pulling the electrodes out.

/datum/status_effect/tased/Destroy()
	var/list/old_wires = wires
	wires = null
	QDEL_LIST(old_wires)
	return ..()

/datum/status_effect/tased/tick()
	for_no_type_check(var/datum/component/taser_wire/wire, wires.Copy())
		if(!GC_DESTROYED(wire))
			wire.tase()
	if(GC_DESTROYED(src))
		return

	owner.apply_status_effect(/datum/status_effect/speech/stuttering, 10 SECONDS)
	owner.make_jittery(10 SECONDS)

/datum/status_effect/tased/get_movement_delay()
	return 4

// Pulls out all of the electrodes, either by the owner or somebody who's helping them.
/datum/status_effect/tased/proc/pull_out(mob/living/user)
	if(being_removed)
		return

	being_removed = TRUE
	var/mob/victim = owner // We might not have an owner by the time that they're finished.
	user.visible_message(
		SPAN_WARNING("[user] tries to pull the electrodes out of [user == victim ? "their own body" : victim]!"),
		SPAN_NOTICE("You try to pull the electrodes out of [user == victim ? "yourself" : victim]...")
	)
	. = do_after(user, 5 SECONDS, victim)
	being_removed = FALSE
	if(!. || GC_DESTROYED(src))
		return
	user.visible_message(
		SPAN_WARNING("[user] pulls the electrodes out of [user == victim ? "their own body" : victim]!"),
		SPAN_NOTICE("You pull the electrodes out of [user == victim ? "yourself" : victim]!")
	)
	qdel(src)

// Slows down whoever is holding the taser.
/datum/status_effect/tasing

/datum/status_effect/tasing/get_movement_delay()
	return 2

// This is from being hit by a stun baton, which can't stun them again until it wears off.
/datum/status_effect/batoned
	tick_interval = 2 SECONDS

	var/knockdown_time = 0 // How long they're knocked over for, which happens shortly after they're hit.

/datum/status_effect/batoned/tick()
	if(!owner.is_weakened())
		to_chat(owner, SPAN_WARNING("Your muscles seize up, making you collapse!"))
	owner.apply_status_effect(/datum/status_effect/incapacitating/weakened, knockdown_time)