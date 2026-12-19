/*
 * Slippery
 *
 * Makes any carbon mob that steps on the parent slip over, unless they're wearing no-slip shoes.
 */
/datum/component/slippery
	VAR_PROTECTED/stun_amount
	VAR_PROTECTED/weaken_amount
	VAR_PROTECTED/slip_name // What somebody is told they slipped on, or null to use the parent's name.

/datum/component/slippery/initialise(stun_amount, weaken_amount, slip_name = null)
	. = ..()
	if(!ismovable(parent_datum))
		. = FALSE
		CRASH("A slippery component was added to a non-movable: [parent_datum.type]!")

	src.stun_amount = stun_amount
	src.weaken_amount = weaken_amount
	src.slip_name = slip_name

/datum/component/slippery/on_crossed(atom/movable/mover)
	if(iscarbon(mover) && can_slip(mover))
		slip(mover)

// Returns TRUE if the victim should slip over.
/datum/component/slippery/proc/can_slip(mob/living/carbon/victim)
	if(!ishuman(victim))
		return TRUE // Only humans can wear shoes.
	var/mob/living/carbon/human/human = victim
	return isnull(human.shoes) || !HAS_ITEM_FLAGS(human.shoes, ITEM_FLAG_NO_SLIP)

/datum/component/slippery/proc/slip(mob/living/carbon/victim)
	var/atom/movable/parent = parent_datum
	victim.stop_pulling()
	to_chat(victim, SPAN_INFO("You slipped on the [slip_name || parent.name]!"))
	playsound(parent, 'sound/misc/slip.ogg', 50, 1, -3)
	victim.Stun(stun_amount)
	victim.Weaken(weaken_amount)