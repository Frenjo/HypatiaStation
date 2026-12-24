/*
 * Scoopable
 *
 * Lets a mob be picked up and carried around, by somebody on grab intent dragging it onto themselves.
 * It's put inside a /obj/item/holder while it's being carried, see that for how it gets out again.
 * Based on /tg/station's can_be_held element, with Baystation12's way of picking them up.
 */
/datum/component/scoopable
	VAR_PROTECTED/holder_type // The typepath of the holder that the mob goes into.

/datum/component/scoopable/initialise(holder_type = /obj/item/holder)
	. = ..()
	if(!isliving(parent_datum))
		. = FALSE
		CRASH("A scoopable component was added to a non-living parent: [parent_datum.type]!")

	src.holder_type = holder_type

/datum/component/scoopable/get_examine_text(mob/user)
	return is_big_enough(user) ? SPAN_INFO("You can pick it up by dragging it onto yourself on grab intent.") : null

// Called when the user drags the parent onto themselves.
// Returns TRUE if they were trying to pick it up, whether or not they managed to.
/datum/component/scoopable/proc/try_scoop(mob/living/carbon/human/user)
	if(!is_big_enough(user) || user.a_intent != INTENT_GRAB)
		return FALSE

	if(can_scoop(user))
		scoop(user)
	return TRUE

// Small creatures can't pick each other up.
/datum/component/scoopable/proc/is_big_enough(mob/user)
	return ishuman(user) && !user.is_lesser_form()

/datum/component/scoopable/proc/can_scoop(mob/living/carbon/human/user)
	var/mob/living/parent = parent_datum
	if(user.next_move > world.time || user.incapacitated(INCAPACITATION_RESTRAINED))
		return FALSE

	if(isnotnull(parent.buckled))
		to_chat(user, SPAN_WARNING("\The [parent] is buckled to \the [parent.buckled]!"))
		return FALSE

	var/obj/item/organ/external/hand = user.get_active_hand_organ()
	if(isnotnull(hand) && !hand.is_usable())
		to_chat(user, SPAN_WARNING("You can't use your [hand.display_name]."))
		return FALSE

	var/obj/item/held_item = user.get_active_hand()
	if(isnotnull(held_item) && !is_grabbing_parent(held_item))
		to_chat(user, SPAN_WARNING("You need an empty hand to pick up \the [parent]!"))
		return FALSE
	return TRUE

// Returns TRUE if the item is a grab that's being used on the parent.
/datum/component/scoopable/proc/is_grabbing_parent(obj/item/grab/grab)
	return istype(grab) && grab.affecting == parent_datum

/datum/component/scoopable/proc/scoop(mob/living/carbon/human/user)
	var/mob/living/parent = parent_datum
	for(var/obj/item/grab/grab in parent.grabbed_by.Copy())
		qdel(grab)
	parent.pulledby?.stop_pulling()

	var/obj/item/holder/holder = new holder_type(GET_TURF(parent))
	holder.hold(parent)
	user.next_move = world.time + 2
	holder.add_fingerprint(user)
	if(!user.put_in_active_hand(holder))
		holder.release()
		return

	to_chat(user, SPAN_INFO("You scoop up \the [parent]."))
	to_chat(parent, SPAN_INFO("[user] scoops you up."))