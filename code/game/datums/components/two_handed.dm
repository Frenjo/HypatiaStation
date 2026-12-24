/*
 * Two Handed
 *
 * Lets an item be gripped in both hands, which changes its force and takes up the user's other hand until they let go.
 * The item has to call toggle() from attack_self(), unwield() from pickup() and dropped(), and can_equip() from mob_can_equip().
 */
/datum/component/two_handed
	VAR_PRIVATE/wielded = FALSE
	VAR_PRIVATE/force_unwielded
	VAR_PRIVATE/force_wielded
	VAR_PRIVATE/wield_sound
	VAR_PRIVATE/unwield_sound
	VAR_PRIVATE/obj/item/offhand/offhand = null // This takes up the user's other hand while the item is wielded.

/datum/component/two_handed/initialise(force_unwielded, force_wielded, wield_sound = null, unwield_sound = null)
	. = ..()
	if(!isitem(parent_datum))
		. = FALSE
		CRASH("A two handed component was added to a non-item: [parent_datum.type]!")

	src.force_unwielded = force_unwielded
	src.force_wielded = force_wielded
	src.wield_sound = wield_sound
	src.unwield_sound = unwield_sound

/datum/component/two_handed/Destroy()
	release_offhand()
	return ..()

/datum/component/two_handed/proc/is_wielded()
	return wielded

// Grips the item in both hands, or goes back to holding it in one.
/datum/component/two_handed/proc/toggle(mob/user)
	var/obj/item/parent = parent_datum
	if(user.is_lesser_form())
		to_chat(user, SPAN_WARNING("It's too heavy for you to wield fully."))
		return

	if(wielded)
		unwield()
		to_chat(user, SPAN_NOTICE("You are now carrying the [parent.name] with one hand."))
		if(unwield_sound)
			playsound(parent, unwield_sound, 50, 1)
		return

	if(isnotnull(user.get_inactive_hand()))
		to_chat(user, SPAN_WARNING("You need your other hand to be empty."))
		return
	if(!user.has_limbs_for_slot(user.hand ? SLOT_ID_R_HAND : SLOT_ID_L_HAND))
		to_chat(user, SPAN_WARNING("You need both of your hands to do that."))
		return
	wield(user)
	to_chat(user, SPAN_WARNING("You grab the [initial(parent.name)] with both hands."))
	if(wield_sound)
		playsound(parent, wield_sound, 50, 1)

/datum/component/two_handed/proc/wield(mob/user)
	var/obj/item/parent = parent_datum
	wielded = TRUE
	parent.force = force_wielded
	parent.name = "[initial(parent.name)] (Wielded)"
	parent.update_icon()

	offhand = new /obj/item/offhand(user, src)
	offhand.name = "[initial(parent.name)] - offhand"
	offhand.desc = "Your second grip on the [initial(parent.name)]"
	user.put_in_inactive_hand(offhand)

/datum/component/two_handed/proc/unwield()
	var/obj/item/parent = parent_datum
	wielded = FALSE
	parent.force = force_unwielded
	parent.name = initial(parent.name)
	parent.update_icon()
	release_offhand()

/datum/component/two_handed/proc/release_offhand()
	var/obj/item/offhand/old_offhand = offhand
	offhand = null
	if(isnotnull(old_offhand))
		old_offhand.grip = null // This stops it from trying to unwield the item again.
		qdel(old_offhand)

// Called by the offhand if it gets deleted by something else.
/datum/component/two_handed/proc/on_offhand_deleted()
	offhand = null
	unwield()

// Returns TRUE if the item can be put in a slot, otherwise tells the mob why not.
/datum/component/two_handed/proc/can_equip(mob/M)
	if(!wielded)
		return TRUE
	var/obj/item/parent = parent_datum
	to_chat(M, SPAN_WARNING("Unwield the [initial(parent.name)] first!"))
	return FALSE

// Returns TRUE if this is being held in both hands.
/obj/item/proc/is_wielded()
	GET_COMPONENT(grip, /datum/component/two_handed)
	return isnotnull(grip) && grip.is_wielded()

/*
 * Offhand
 *
 * A placeholder for the second hand that's gripping an item.
 */
/obj/item/offhand
	name = "offhand"
	icon = 'icons/obj/weapons/weapons.dmi'
	icon_state = "offhand"
	w_class = WEIGHT_CLASS_HUGE

	var/datum/component/two_handed/grip = null

/obj/item/offhand/New(loc, datum/component/two_handed/new_grip)
	grip = new_grip
	return ..()

/obj/item/offhand/Destroy()
	var/datum/component/two_handed/old_grip = grip
	grip = null
	old_grip?.on_offhand_deleted()
	return ..()

// Letting go with this hand also lets go of the item.
/obj/item/offhand/dropped(mob/user)
	grip?.unwield()