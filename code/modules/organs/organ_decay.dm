/*
 * Organ Decay
 *
 * Organs slowly go bad while they're outside of a living body, unless they're kept somewhere cold.
 * One that started out healthy is bruised after about ten minutes, then rotten and useless after about twenty.
 * Bruised organs can still be transplanted and mended afterwards.
 */
#define DECAY_TICKS_PER_DAMAGE 30 // Organs are processed every two seconds, so this is about a minute.

// Returns TRUE if we're the kind of organ that goes bad.
/obj/item/organ/internal/proc/can_decay()
	return decays && robotic < 2

// Returns TRUE if we're too far gone to be transplanted.
/obj/item/organ/internal/proc/is_rotten()
	return can_decay() && is_broken()

// This is called every tick that we're somewhere warm without a living body to look after us.
/obj/item/organ/internal/proc/decay()
	if(++decay_ticks < DECAY_TICKS_PER_DAMAGE)
		return
	decay_ticks = 0
	damage += is_bruised() ? 2 : 1

/obj/item/organ/internal/get_examine_text()
	. = ..()
	if(!can_decay())
		return
	if(is_broken())
		. += SPAN_WARNING("It's too far gone to be any use to anybody.")
	else if(is_bruised())
		. += SPAN_WARNING("It's in a bad way, but could still be mended after being transplanted.")
	else if(damage > 0)
		. += SPAN_INFO("It's starting to go off.")
	else
		. += SPAN_INFO("It looks fresh.")

// The organs inside of a dead body go bad just as quickly as ones which have been taken out.
/mob/living/carbon/human/proc/handle_organ_decay()
	if(is_in_cold_storage())
		return
	for(var/obj/item/organ/internal/organ in internal_organs)
		if(organ.can_decay() && !organ.is_broken())
			organ.decay()

// Returns TRUE if we're inside of something that's cold enough to stop organs from decaying.
/atom/movable/proc/is_in_cold_storage()
	var/static/list/cold_storage_types = list(
		/obj/structure/closet/crate/freezer,
		/obj/structure/closet/body_bag/cryo,
		/obj/structure/morgue
	)
	var/atom/holder = loc
	while(isnotnull(holder) && !isturf(holder))
		if(is_type_in_list(holder, cold_storage_types))
			return TRUE
		holder = holder.loc
	return FALSE

#undef DECAY_TICKS_PER_DAMAGE