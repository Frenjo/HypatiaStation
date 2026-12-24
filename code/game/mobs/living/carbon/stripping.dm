/*
 * Stripping
 *
 * This is for other people taking things off us or putting things on us, which takes a while.
 * Which slots can be reached and what they're called is in /decl/inventory_slot.
 */
/mob/living/carbon/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(!can_be_stripped_by(user))
		return

	if(topic.has("strip"))
		strip_slot(user, topic.get_decl("strip", /decl/inventory_slot))
	else if(topic.has("strip_pockets"))
		strip_pockets(user)
	else if(topic.has("strip_internals"))
		strip_internals(user)
	else if(topic.has("strip_splints"))
		strip_splints(user)

/mob/living/carbon/proc/can_be_stripped_by(mob/living/user)
	if(!istype(user) || issimple(user)) // Animals can't strip people.
		return FALSE
	return user.stat == CONSCIOUS && user.canmove && !user.restrained() && in_range(src, user)

// Makes somebody spend some time doing something to us, which we can stop by resisting.
// Returns TRUE if they weren't interrupted.
/mob/living/carbon/proc/handled_by(mob/living/user, delay = strip_delay)
	if(!do_mob(user, src, delay, incapacitation_flags = INCAPACITATION_RESTRAINED, can_be_resisted = TRUE))
		return FALSE
	return !LinkBlocked(user.loc, loc)

// Updates the user's window, if it's still showing us.
/mob/living/carbon/proc/refresh_inv(mob/living/user)
	if(user.machine == src)
		show_inv(user)

// Returns a row of our strip panel, or null if we have nowhere to wear it.
/mob/living/carbon/proc/get_inv_row(label, slot)
	if(!can_use_slot(slot))
		return null
	return "<BR><B>[label]:</B> <A href='byond://?src=\ref[src];strip=[slot]'>[get_item_by_slot(slot) || "Nothing"]</A>"

// Takes off whatever's in a slot, or puts whatever the user's holding there if it's empty.
/mob/living/carbon/proc/strip_slot(mob/living/user, decl/inventory_slot/inventory_slot)
	set waitfor = FALSE

	if(isnull(inventory_slot?.strip_place) || !can_use_slot(inventory_slot.type))
		return
	if(istype(inventory_slot, /decl/inventory_slot/hand) && istype(get_item_by_slot(SLOT_ID_WEAR_SUIT), /obj/item/clothing/suit/straight_jacket))
		to_chat(user, SPAN_WARNING("[src]'s hands are inside \the [get_item_by_slot(SLOT_ID_WEAR_SUIT)]!"))
		return

	var/obj/item/worn = inventory_slot.get_item(src)
	if(isnotnull(worn))
		take_off_by(user, worn, inventory_slot)
	else
		put_on_by(user, user.get_active_hand(), inventory_slot.type)

/mob/living/carbon/proc/take_off_by(mob/living/user, obj/item/worn, decl/inventory_slot/inventory_slot)
	var/place = inventory_slot.get_strip_place(src)
	attack_log += "\[[time_stamp()]\] <font color='orange'>Has had \the [worn] taken from their [place] by [user.name] ([user.ckey])</font>"
	user.attack_log += "\[[time_stamp()]\] <font color='red'>Attempted to take \the [worn] from [name]'s ([ckey]) [place]</font>"

	if(inventory_slot.strip_searches_pockets && search_pockets(user))
		return
	if(worn.is_stuck_on())
		visible_message(SPAN_DANGER("[user] fails to take off \the [worn] from [src]'s [place]!"))
		return

	visible_message(SPAN_DANGER(inventory_slot.get_strip_message(worn, src, user)))
	if(!handled_by(user))
		return
	if(inventory_slot.get_item(src) != worn || worn.is_stuck_on())
		return

	worn.add_fingerprint(user)
	drop_from_inventory(worn)
	refresh_inv(user)

/mob/living/carbon/proc/put_on_by(mob/living/user, obj/item/item, slot)
	set waitfor = FALSE

	if(isnull(item) || user.get_active_hand() != item || isrobot(user)) // Cyborgs can't give away their modules.
		return
	if(!item.mob_can_equip(src, slot, TRUE))
		if(isprimitive(src) && slot == SLOT_ID_R_HAND)
			to_chat(user, SPAN_WARNING("\The [item] won't fit in [src]'s mouth!"))
		else
			to_chat(user, SPAN_WARNING("You can't put \the [item] there!"))
		return

	item.add_fingerprint(user)
	visible_message(SPAN_DANGER("[user] is trying to put \a [item] on [src]!"))
	if(!handled_by(user) || !item.mob_can_equip(src, slot, TRUE))
		return

	user.drop_from_inventory(item)
	if(GC_DESTROYED(item)) // Some things delete themselves when they're dropped.
		return
	equip_to_slot_if_possible(item, slot, disable_warning = TRUE)
	refresh_inv(user)

// Returns TRUE if there was something nasty in our pockets, such as a mousetrap.
/mob/living/carbon/proc/search_pockets(mob/living/user)
	for_no_type_check(var/obj/item/thing, get_pocket_items())
		if(thing.on_found(user))
			return TRUE
	return FALSE

/mob/living/carbon/proc/get_pocket_items()
	RETURN_TYPE(/list/obj/item)

	. = list()
	for(var/slot in list(SLOT_ID_L_POCKET, SLOT_ID_R_POCKET))
		var/obj/item/thing = get_item_by_slot(slot)
		if(isnotnull(thing))
			. += thing

// Empties both of our pockets, or puts whatever the user's holding in one if they're already empty.
/mob/living/carbon/proc/strip_pockets(mob/living/user)
	set waitfor = FALSE

	if(!can_use_slot(SLOT_ID_L_POCKET))
		return
	var/obj/item/held = user.get_active_hand()
	if(!length(get_pocket_items()) && !isrobot(user) && held?.mob_can_equip(src, SLOT_ID_L_POCKET, TRUE))
		put_on_by(user, held, SLOT_ID_L_POCKET)
		return

	attack_log += "\[[time_stamp()]\] <font color='orange'>Has had their pockets emptied by [user.name] ([user.ckey])</font>"
	user.attack_log += "\[[time_stamp()]\] <font color='red'>Attempted to empty [name]'s ([ckey]) pockets</font>"
	if(search_pockets(user))
		return

	visible_message(SPAN_DANGER("[user] is trying to empty [src]'s pockets!"))
	if(!handled_by(user))
		return
	for_no_type_check(var/obj/item/thing, get_pocket_items())
		thing.add_fingerprint(user)
		drop_from_inventory(thing)
	refresh_inv(user)

// Turns our internals on or off.
/mob/living/carbon/proc/strip_internals(mob/living/user)
	set waitfor = FALSE

	if(isnull(internal) && isnull(get_strip_tank()))
		return

	attack_log += "\[[time_stamp()]\] <font color='orange'>Has had their internals toggled by [user.name] ([user.ckey])</font>"
	user.attack_log += "\[[time_stamp()]\] <font color='red'>Attempted to toggle [name]'s ([ckey]) internals</font>"
	visible_message(SPAN_DANGER("[user] is trying to [isnotnull(internal) ? "remove" : "set"] [src]'s internals!"))
	if(!handled_by(user))
		return

	if(isnotnull(internal))
		internal.add_fingerprint(user)
		internal = null
	else
		internal = get_strip_tank()
		if(isnull(internal))
			return
		internal.add_fingerprint(user)
		visible_message("[src] is now running on internals.")
	update_internals_icon()
	refresh_inv(user)

// Returns the tank that somebody else would connect to our mask, or null if they can't.
/mob/living/carbon/proc/get_strip_tank()
	RETURN_TYPE(/obj/item/tank)

	if(!istype(wear_mask, /obj/item/clothing/mask))
		return null
	for(var/slot in list(SLOT_ID_BACK, SLOT_ID_SUIT_STORE, SLOT_ID_BELT))
		var/obj/item/worn = get_item_by_slot(slot)
		if(istype(worn, /obj/item/tank))
			return worn
	return null

// Takes off all of our splints.
/mob/living/carbon/proc/strip_splints(mob/living/user)
	return

/mob/living/carbon/human/strip_splints(mob/living/user)
	set waitfor = FALSE

	if(!length(get_splinted_limbs()))
		to_chat(user, SPAN_WARNING("[src] isn't wearing any splints."))
		return

	visible_message(SPAN_DANGER("[user] is trying to remove [src]'s splints!"))
	if(!handled_by(user))
		return
	for_no_type_check(var/obj/item/organ/external/limb, get_splinted_limbs())
		limb.status &= ~ORGAN_SPLINTED
		var/obj/item/stack/medical/splint/splint = new(loc, 1)
		splint.add_fingerprint(user)
	refresh_inv(user)

/mob/living/carbon/human/proc/get_splinted_limbs()
	RETURN_TYPE(/list/obj/item/organ/external)

	. = list()
	for(var/organ_name in list("l_leg", "r_leg", "l_arm", "r_arm"))
		var/obj/item/organ/external/limb = get_organ(organ_name)
		if(limb?.status & ORGAN_SPLINTED)
			. += limb