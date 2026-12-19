/*
 * Extendable Weapon
 *
 * Lets an item be extended and retracted, which changes its force and size.
 * The item has to call toggle_extended() from attack_self(), and set its icon for each state in update_icon().
 */
/datum/component/extendable_weapon
	VAR_PRIVATE/extended = FALSE
	VAR_PRIVATE/force_retracted
	VAR_PRIVATE/force_extended
	VAR_PRIVATE/size_retracted
	VAR_PRIVATE/size_extended
	VAR_PRIVATE/extend_sound
	VAR_PRIVATE/retract_sound

/datum/component/extendable_weapon/initialise(force_extended, size_extended, extend_sound = null, retract_sound = null)
	. = ..()
	if(!isitem(parent_datum))
		. = FALSE
		CRASH("An extendable weapon component was added to a non-item: [parent_datum.type]!")

	// Items start off retracted, so their own values are the retracted ones.
	var/obj/item/parent = parent_datum
	force_retracted = parent.force
	size_retracted = parent.w_class
	src.force_extended = force_extended
	src.size_extended = size_extended
	src.extend_sound = extend_sound
	src.retract_sound = retract_sound

/datum/component/extendable_weapon/proc/is_extended()
	return extended

// Extends or retracts the item on behalf of the user.
/datum/component/extendable_weapon/proc/toggle(mob/user)
	var/obj/item/parent = parent_datum
	extended = !extended
	parent.force = extended ? force_extended : force_retracted
	parent.w_class = extended ? size_extended : size_retracted
	parent.update_icon()

	var/toggle_sound = extended ? extend_sound : retract_sound
	if(isnotnull(toggle_sound))
		playsound(parent, toggle_sound, 50, 1)

	user.update_inv_l_hand()
	user.update_inv_r_hand()
	parent.add_fingerprint(user)

// Returns TRUE if this is an extendable weapon which is currently extended.
/obj/item/proc/is_extended()
	GET_COMPONENT(extension, /datum/component/extendable_weapon)
	return isnotnull(extension) && extension.is_extended()

// Extends or retracts this if it's an extendable weapon. Returns TRUE if it's now extended.
/obj/item/proc/toggle_extended(mob/user)
	GET_COMPONENT(extension, /datum/component/extendable_weapon)
	extension?.toggle(user)
	return is_extended()