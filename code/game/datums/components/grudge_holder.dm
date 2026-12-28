/*
 * Grudge Holder
 *
 * Lets a mob remember who's wronged it, then chase after and attack them, or run away if it's badly hurt.
 * The mob has to call act() itself each time it processes, and this removes itself once every grudge is gone.
 * Based on how /tg/station's monkeys hold grudges.
 */
/datum/component/grudge_holder
	VAR_PRIVATE/list/datum/weakref/grudges = list() // The mobs that we hold a grudge against, and how strong each one is.
	VAR_PRIVATE/is_busy = FALSE // Whether we're already chasing or running away from somebody.
	VAR_PRIVATE/datum/weakref/hiding_behind // Whoever we've hidden behind while running away.

	COOLDOWN_DECLARE(attack_cooldown)

/datum/component/grudge_holder/initialise()
	. = ..()
	if(!isliving(parent_datum))
		. = FALSE
		CRASH("A grudge holder component was added to a non-living parent: [parent_datum.type]!")

// Starts holding a grudge against somebody, or refreshes the one that we already have.
/datum/component/grudge_holder/proc/add_grudge(mob/living/enemy, strength = 4)
	var/mob/living/parent = parent_datum
	if(!has_grudge(enemy) && parent.stat == CONSCIOUS)
		parent.visible_message(SPAN_WARNING("\The [parent] bares \his teeth at \the [enemy]!"))
	var/datum/weakref/enemy_ref = enemy.get_weakref()
	grudges[enemy_ref] = max(grudges[enemy_ref], strength)

/datum/component/grudge_holder/proc/has_grudge(mob/living/enemy)
	return (enemy.weak_reference in grudges)

/datum/component/grudge_holder/proc/ease_grudge(mob/living/enemy, amount = 1)
	var/datum/weakref/enemy_ref = enemy.get_weakref()
	grudges[enemy_ref] -= amount
	if(grudges[enemy_ref] <= 0)
		grudges.Remove(enemy_ref)

// Goes after somebody if we can. Returns TRUE if we're still angry with anybody.
/datum/component/grudge_holder/proc/act()
	var/mob/living/parent = parent_datum
	var/mob/living/enemy = find_enemy()
	if(!length(grudges))
		parent.visible_message(SPAN_INFO("\The [parent] calms down."))
		parent.remove_component(src)
		return FALSE

	if(istype(parent.loc, /obj/item/holder))
		var/obj/item/holder/holder = parent.loc
		if(ismob(holder.loc))
			to_chat(holder.loc, SPAN_WARNING("\The [parent] wriggles out of your grip!"))
		holder.release()
	else if(isnotnull(enemy))
		if(is_scared())
			run_away(enemy)
		else if(can_fight())
			chase(enemy)
	return TRUE

// Returns the closest enemy that we can see, and forgives anybody who's been knocked out.
// Grudges slowly fade against everybody else.
/datum/component/grudge_holder/proc/find_enemy()
	var/mob/living/parent = parent_datum
	var/list/seen = view(9, GET_TURF(parent))
	for_no_type_check(var/datum/weakref/enemy_ref, grudges.Copy())
		var/mob/living/enemy = enemy_ref.resolve()
		if(isnull(enemy) || enemy.stat != CONSCIOUS)
			grudges.Remove(enemy_ref)
		else if(!(enemy in seen))
			if(prob(10))
				ease_grudge(enemy)
		else if(isnull(.) || get_dist(parent, enemy) < get_dist(parent, .))
			. = enemy

/datum/component/grudge_holder/proc/can_fight()
	var/mob/living/parent = parent_datum
	if(isnotnull(parent.client) || !isturf(parent.loc) || parent.incapacitated())
		return FALSE
	return !parent.is_muzzled()

/datum/component/grudge_holder/proc/can_move()
	var/mob/living/parent = parent_datum
	return parent.canmove && isturf(parent.loc) && isnull(parent.pulledby) && !length(parent.grabbed_by)

/datum/component/grudge_holder/proc/is_scared()
	var/mob/living/parent = parent_datum
	return parent.health < parent.maxHealth * 0.4

// Waits until we can take another step. Returns TRUE if we should still be chasing or running away from them.
/datum/component/grudge_holder/proc/wait_for_step(mob/living/enemy)
	var/mob/living/parent = parent_datum
	sleep(clamp(parent.movement_delay() + 1, 4, 20)) // This is slightly slower than somebody who's running.
	if(GC_DESTROYED(src) || GC_DESTROYED(enemy) || isnotnull(parent.client))
		return FALSE
	return has_grudge(enemy) && enemy.stat == CONSCIOUS

// Runs after somebody for about as long as it takes for us to process again, and attacks them if we catch up.
// If there's a weapon nearby then we'll go and get that first.
/datum/component/grudge_holder/proc/chase(mob/living/enemy)
	set waitfor = FALSE

	if(is_busy)
		return

	is_busy = TRUE
	hiding_behind = null
	var/mob/living/parent = parent_datum
	var/obj/item/weapon = find_weapon()
	for(var/i in 1 to 5)
		if(isnotnull(weapon))
			if(!isturf(weapon.loc)) // Somebody else got to it first.
				weapon = null
			else if(weapon.Adjacent(parent))
				grab_weapon(weapon)
				weapon = null

		if(parent.Adjacent(enemy))
			attack(enemy)
			break
		if(!can_move())
			break

		// If it's just around a corner then we have to get closer than one tile away.
		var/atom/movable/target = weapon || enemy
		if(!step_to(parent, target, get_dist(parent, target) > 1))
			if(isnull(weapon))
				break
			weapon = null // We can't reach it, so just go after them instead.
			continue
		if(!wait_for_step(enemy) || !can_fight())
			break
	is_busy = FALSE

// Keeps away from somebody, by hiding behind somebody friendly if there's anybody around.
/datum/component/grudge_holder/proc/run_away(mob/living/enemy)
	set waitfor = FALSE

	if(is_busy)
		return

	is_busy = TRUE
	show_fear(enemy)
	if(prob(10)) // Otherwise we'd never stop being scared of somebody who stays nearby.
		ease_grudge(enemy)

	var/mob/living/parent = parent_datum
	var/mob/living/protector = find_protector(enemy)
	for(var/i in 1 to 5)
		if(!can_move())
			break

		var/turf/cover = isnotnull(protector) ? get_step(protector, get_dir(enemy, protector)) : null
		if(isnotnull(cover) && parent.loc == cover)
			if(hiding_behind != protector.get_weakref())
				hiding_behind = protector.get_weakref()
				parent.emote("me", EMOTE_VISIBLE, "hides behind [protector]!")
		else if(isnull(cover) || !step_to(parent, cover))
			protector = null
			step_away(parent, enemy, 9)

		if(!wait_for_step(enemy))
			break
	is_busy = FALSE

// Returns the closest person on help intent who we can get to before our enemy does.
/datum/component/grudge_holder/proc/find_protector(mob/living/enemy)
	var/mob/living/parent = parent_datum
	for(var/mob/living/carbon/human/person in view(world.view, parent))
		if(!person.is_person() || has_grudge(person) || person.a_intent != INTENT_HELP || person.incapacitated())
			continue
		var/distance = get_dist(parent, person)
		if(distance <= get_dist(enemy, person) && (isnull(.) || distance < get_dist(parent, .)))
			. = person

/datum/component/grudge_holder/proc/show_fear(mob/living/enemy)
	if(!prob(20))
		return

	var/mob/living/parent = parent_datum
	switch(rand(1, 5))
		if(1)
			parent.emote("me", EMOTE_VISIBLE, "shows [enemy] its fangs!")
		if(2)
			parent.emote("me", EMOTE_AUDIBLE, "gnarls at [enemy].")
		if(3)
			parent.emote("me", EMOTE_VISIBLE, "eyes [enemy] fearfully.")
		if(4)
			parent.emote("me", EMOTE_VISIBLE, "trembles heavily.")
		if(5)
			parent.emote("whimper")

// Whether something would hurt more than our bare hands. Handcuffs are heavy enough, but we don't know how to use them.
/datum/component/grudge_holder/proc/is_weapon(obj/item/I)
	if(!istype(I) || I.force < 5 || HAS_ITEM_FLAGS(I, ITEM_FLAG_NO_BLUDGEON))
		return FALSE
	return !istype(I, /obj/item/gun) && !istype(I, /obj/item/handcuffs)

// Returns the best weapon that's lying around nearby, unless we're already holding one.
/datum/component/grudge_holder/proc/find_weapon()
	var/mob/living/parent = parent_datum
	if(!iscarbon(parent) || is_weapon(parent.get_active_hand()))
		return null

	for(var/obj/item/I in view(3, parent))
		if(!isturf(I.loc) || I.anchored || I.invisibility || I.w_class > WEIGHT_CLASS_BULKY || !is_weapon(I))
			continue
		var/obj/item/best = .
		if(isnull(best) || I.force > best.force)
			. = I

/datum/component/grudge_holder/proc/grab_weapon(obj/item/weapon)
	var/mob/living/parent = parent_datum
	parent.drop_from_inventory(parent.get_active_hand())
	if(isnotnull(parent.get_active_hand())) // It wouldn't come off.
		return

	weapon.attack_paw(parent)
	if(parent.get_active_hand() == weapon)
		parent.visible_message(SPAN_WARNING("\The [parent] grabs \the [weapon]!"))

/datum/component/grudge_holder/proc/attack(mob/living/enemy)
	if(!COOLDOWN_FINISHED(src, attack_cooldown))
		return
	COOLDOWN_START(src, attack_cooldown, 1.5 SECONDS)

	var/mob/living/parent = parent_datum
	var/old_intent = parent.a_intent
	parent.set_dir(get_dir(parent, enemy))
	parent.a_intent = INTENT_HARM
	var/obj/item/weapon = parent.get_active_hand()
	if(is_weapon(weapon))
		ease_grudge(enemy, round(weapon.force / 5, 1)) // Harder hits calm us down faster, so that weapons aren't too deadly.
		weapon.handle_attack(enemy, parent)
	else
		if(prob(50))
			ease_grudge(enemy)
		parent.UnarmedAttack(enemy, TRUE)
	parent.a_intent = old_intent