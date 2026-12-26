/*
 * Organ Decay
 *
 * Organs slowly go bad while they're outside of a living body, unless they're kept somewhere cold.
 * One that started out healthy is bruised after about ten minutes, then rotten and useless after about twenty.
 * Bruised organs can still be transplanted and mended afterwards.
 *
 * Severed limbs rot at the same speed. The longer they've been off for, the worse the infection is after they're reattached.
 */
#define DECAY_TICKS_PER_DAMAGE 30 // Organs are processed every two seconds, so this is about a minute.
#define LIMB_ROT_TICKS 600 // This is about twenty minutes.

// Returns TRUE if we're the kind of organ that goes bad.
/obj/item/organ/proc/can_decay()
	return FALSE

// Returns TRUE if we're too far gone to be put into anybody.
/obj/item/organ/proc/is_rotten()
	return FALSE

// This is called every tick that we're somewhere warm without a living body to look after us.
/obj/item/organ/proc/decay()
	return

// This is called by the object process while we're not inside of anybody.
/obj/item/organ/proc/process_loose()
	if(is_rotten())
		return PROCESS_KILL
	if(!is_in_cold_storage())
		decay()

/*
 * Internal Organs
 */
/obj/item/organ/internal/can_decay()
	return decays && robotic < 2

/obj/item/organ/internal/is_rotten()
	return can_decay() && is_broken()

/obj/item/organ/internal/decay()
	if(++decay_ticks < DECAY_TICKS_PER_DAMAGE)
		return
	decay_ticks = 0
	damage += is_bruised() ? 2 : 1

/obj/item/organ/internal/get_examine_text()
	. = ..()
	if(robotic >= 2)
		if(is_broken())
			. += SPAN_WARNING("It's broken.")
		else if(is_bruised())
			. += SPAN_WARNING("It's damaged.")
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

/*
 * Limbs
 */
/obj/item/organ/external/can_decay()
	return !(status & ORGAN_ROBOT)

// Otherwise this would turn into a race, the same as with brains.
/obj/item/organ/external/head/can_decay()
	return FALSE

/obj/item/organ/external/is_rotten()
	return can_decay() && (status & ORGAN_DEAD || get_rot_germs() >= INFECTION_LEVEL_THREE)

/obj/item/organ/external/decay()
	rot_ticks++

// Returns how infected we'd be if we were reattached now, which gets worse more quickly as time goes on.
/obj/item/organ/external/proc/get_rot_germs()
	return max(germ_level, round(INFECTION_LEVEL_THREE * (rot_ticks / LIMB_ROT_TICKS) ** 2))

/obj/item/organ/external/get_examine_text()
	. = ..()
	if(is_cut_open())
		. += SPAN_INFO("It's been cut open.")
	if(!can_decay())
		return
	if(is_rotten())
		. += SPAN_WARNING("It's rotten, and too far gone to be any use to anybody.")
	else if(get_rot_germs() >= INFECTION_LEVEL_TWO)
		. += SPAN_WARNING("It's in a bad way. It could still be reattached, but the infection would be a nasty one.")
	else if(get_rot_germs() >= INFECTION_LEVEL_ONE)
		. += SPAN_INFO("It's starting to go off. It'd need antibiotics if it was reattached.")
	else
		. += SPAN_INFO("It looks fresh.")

/*
 * Bodies
 */
// The organs and limbs of a dead body go bad just as quickly as ones which have been taken out or cut off.
// How rotten a limb is only matters once it's been cut off, so this doesn't do anything to the limbs of somebody who's revived.
/mob/living/carbon/human/handle_organ_decay()
	if(is_in_cold_storage())
		return
	for(var/obj/item/organ/internal/organ in internal_organs)
		if(organ.can_decay() && !organ.is_broken())
			organ.decay()
	for(var/obj/item/organ/external/limb in organs)
		if(limb.can_decay() && !limb.is_rotten())
			limb.decay()

// Returns TRUE if we're inside of something that's cold enough to stop organs from decaying.
/atom/movable/proc/is_in_cold_storage()
	var/static/list/cold_storage_types = list(
		/obj/structure/closet/crate/freezer,
		/obj/structure/closet/body_bag/cryo,
		/obj/structure/body_container/morgue
	)
	var/atom/holder = loc
	while(isnotnull(holder) && !isturf(holder))
		if(is_type_in_list(holder, cold_storage_types))
			return TRUE
		holder = holder.loc
	return FALSE

#undef LIMB_ROT_TICKS
#undef DECAY_TICKS_PER_DAMAGE