/*
 * attack_self()
 *
 * Called when the item is in the active hand, and clicked; alternatively, there is an 'activate held object' verb.
 */
/obj/item/proc/attack_self(mob/user)
	storage?.handle_attack_self(user)

/*
 * attack_emag()
 *
 * Called by /obj/item/card/emag/handle_attack().
 * Returns TRUE if emagged successfully, FALSE if not.
 */
/atom/proc/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	return FALSE

/*
 * attack_ninja()
 *
 * Called by /obj/item/clothing/gloves/ninja/Touch().
 * Returns TRUE if the gloves did something, FALSE if it should be treated as a normal click with an empty hand.
 */
/atom/proc/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	return FALSE

/*
 * attack_grab()
 *
 * Called by /obj/item/grab/handle_attack().
 * Returns TRUE if the grab was used successfully, FALSE if not.
 */
/atom/proc/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	return FALSE

/*
 * This proc is the hopeful foundation of a new interaction system.
 * Eventually, things will be split up into different procs for different interactions.
 * We might have attack_tool(), attack_emag(), attack_user(), etc.
 * Returns TRUE if the attack was handled successfully.
 */
/obj/item/proc/handle_attack(atom/thing, mob/source)
	// I think the general order of checks in this proc will be something like...
	// attack_tool() -> attack_by() -> whack someone with it, or just use it on them.
	. = thing.attack_tool(src, source) // First, checks for tool attacks.
	if(!.)
		. = thing.attack_by(src, source) // Secondly, checks for any other item interactions.
	if(!.)
		if(source.has_hostile_intent())
			. = thing.attack_weapon(src, source) // Thirdly, checks for actual weapon attacks.
		else if(isliving(thing) && !hostile_use)
			. = attack(thing, source) // Things like food and medicine can still be used on people, but this won't hit them.

	thing?.after_attack(src, source, .) // Runs post-attack behaviour, unless it was deleted straight away.

/*
 * would_hit()
 *
 * Returns TRUE if handle_attack() would go on to hit something with this.
 * This is for attack_by() procs which do something for any item, like opening a locker.
 * Returning this at the end of them stops the item from also hitting the thing, but still lets afterattack() run otherwise.
 * That way, things like explosives, hand labelers and scanners can still be used on it.
 */
/obj/item/proc/would_hit(mob/user)
	return !HAS_ITEM_FLAGS(src, ITEM_FLAG_NO_BLUDGEON) && user.has_hostile_intent()

// Returns TRUE if using an item on something should hit it.
/mob/proc/has_hostile_intent()
	return a_intent == INTENT_DISARM || a_intent == INTENT_HARM

/*
 * attack_tool()
 *
 * Called as the first part of handle_attack()'s attack chain.
 * Overridden on subtypes which have interactions with various tool types.
 * Returns TRUE if the interaction was handled, FALSE if not.
 */
/atom/proc/attack_tool(obj/item/tool, mob/user)
	SHOULD_CALL_PARENT(TRUE)

	return FALSE

/mob/living/attack_tool(obj/item/tool, mob/user)
	if(can_operate(src) && do_surgery(src, user, tool))
		return TRUE
	return ..()

/*
 * attack_by()
 *
 * Called as the second part of handle_attack()'s attack chain.
 * Overridden on subtypes which have interactions with any other type of item.
 * Returns TRUE if the interaction was handled, FALSE if not.
 */
/atom/proc/attack_by(obj/item/I, mob/user)
	SHOULD_CALL_PARENT(TRUE)

	for_no_type_check(var/datum/component/component, datum_components)
		if(component.on_attack_by(I, user))
			return TRUE
	return FALSE

/*
 * attack_weapon()
 *
 * Called as the third part of handle_attack()'s attack chain IF the attacking mob is on disarm or harm intent.
 * This is for actual weapon attacks, IE things that are intending to do damage.
 * Returns TRUE if the interaction was handled, FALSE if not.
 */
/atom/proc/attack_weapon(obj/item/W, mob/user)
	SHOULD_CALL_PARENT(TRUE)

	if(!HAS_ITEM_FLAGS(W, ITEM_FLAG_NO_BLUDGEON))
		user.visible_message(
			SPAN_DANGER("[user] hits \the [src] with \a [W]!"),
			SPAN_DANGER("You hit \the [src] with \the [W]!"),
			SPAN_WARNING("You hear something being hit.")
		)
		return TRUE

	return FALSE

/mob/living/attack_weapon(obj/item/W, mob/user)
	if(istype(W))
		return W.attack(src, user)
	return ..()

/*
 * attack_mecha()
 *
 * Called by /obj/mecha/combat/melee_action() when a combat exosuit hits something on its destroyable_obj list.
 * Returns nothing.
 */
/atom/proc/attack_mecha(obj/mecha/mecha, mob/user)
	return

/*
 * after_attack()
 *
 * Called by handle_attack() after the full attack chain has run.
 * Returns nothing.
 */
/atom/proc/after_attack(obj/item/I, mob/user, attack_handled)
	return

// Proximity_flag is 1 if this afterattack was called on something adjacent, in your square, or on your person.
// Click parameters is the params string from byond Click() code, see that documentation.
/obj/item/proc/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	return

/*
 * attack()
 *
 * Called when we're used on a mob, whichever intent the user is on unless we've got hostile_use set.
 * Overridden on subtypes which do something else to people, like food and medicine.
 * This is an ordinary hit, so it only happens on disarm or harm intent.
 */
/obj/item/proc/attack(mob/living/M, mob/living/user, def_zone)
	if(!istype(M)) // not sure if this is the right thing...
		return
	if(!user.has_hostile_intent())
		return FALSE

	if(hitsound)
		playsound(loc, hitsound, 50, 1, -1)

	M.lastattacker = user
	if(force)
		M.was_attacked(user)
	var/timestamp = time_stamp()
	var/attack_details = "with [name] (INTENT: [uppertext(user.a_intent)]) (DAMTYE: [uppertext(damtype)])"
	user.attack_log += "\[[timestamp]\] <font color='red'>Attacked [M.name] ([M.ckey]) [attack_details]</font>"
	M.attack_log += "\[[timestamp]\] <font color='orange'>Attacked by [user.name] ([user.ckey]) [attack_details]</font>"
	msg_admin_attack("[key_name(user)] attacked [key_name(M)] [attack_details]")

	return M.attacked_by(src, user, def_zone)

/*
 * attacked_by()
 *
 * Called by /obj/item/proc/attack() when the mob is hit with an item.
 * Overridden on subtypes which take damage differently, or block or resist certain hits.
 * Returns TRUE if the hit landed, FALSE if not.
 */
/mob/living/proc/attacked_by(obj/item/I, mob/living/user, def_zone)
	var/power = I.force
	if(MUTATION_HULK in user.mutations)
		power *= 2

	var/showname = (user in viewers(src, null)) ? " by [user]" : ""
	if(length(I.attack_verb))
		visible_message(SPAN_DANGER("[src] has been [pick(I.attack_verb)] with [I][showname]."))
	else
		visible_message(SPAN_DANGER("[src] has been attacked with [I][showname]."))

	switch(I.damtype)
		if("brute")
			take_organ_damage(power)
			if(prob(33) && isopenturf(loc)) // Added blood for whacking non-humans too
				var/turf/open/location = loc
				location.add_blood_floor(src)
		if("fire")
			if(!(MUTATION_COLD_RESISTANCE in mutations))
				take_organ_damage(0, power)
				to_chat(src, "Aargh it burns!")
	updatehealth()
	I.add_fingerprint(user)
	return TRUE