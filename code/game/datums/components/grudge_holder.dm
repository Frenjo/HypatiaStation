/*
 * Grudge Holder
 *
 * Lets a mob remember who's wronged it, then chase after and attack them.
 * The mob has to call act() itself each time it processes, and this removes itself once every grudge is gone.
 * Based on how /tg/station's monkeys hold grudges.
 */
/datum/component/grudge_holder
	VAR_PRIVATE/list/grudges = list() // The mobs that we hold a grudge against, and how strong each one is.
	VAR_PRIVATE/is_chasing = FALSE

	COOLDOWN_DECLARE(attack_cooldown)

/datum/component/grudge_holder/initialise()
	. = ..()
	if(!isliving(parent_datum))
		. = FALSE
		CRASH("A grudge holder component was added to a non-living parent: [parent_datum.type]!")

/datum/component/grudge_holder/Destroy()
	grudges.Cut()
	return ..()

// Starts holding a grudge against somebody, or refreshes the one that we already have.
/datum/component/grudge_holder/proc/add_grudge(mob/living/enemy, strength = 4)
	var/mob/living/parent = parent_datum
	if(!(enemy in grudges) && parent.stat == CONSCIOUS)
		parent.visible_message(SPAN_WARNING("\The [parent] bares \his teeth at \the [enemy]!"))
	grudges[enemy] = max(grudges[enemy], strength)

/datum/component/grudge_holder/proc/has_grudge(mob/living/enemy)
	return (enemy in grudges)

/datum/component/grudge_holder/proc/ease_grudge(mob/living/enemy)
	grudges[enemy]--
	if(grudges[enemy] <= 0)
		grudges.Remove(enemy)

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
	else if(isnotnull(enemy) && can_fight())
		chase(enemy)
	return TRUE

// Returns the closest enemy that we can see, and forgives anybody who's been knocked out.
// Grudges slowly fade against everybody else.
/datum/component/grudge_holder/proc/find_enemy()
	var/mob/living/parent = parent_datum
	var/list/seen = view(9, GET_TURF(parent))
	grudges.Remove(null) // In case somebody was deleted while we were knocked out.
	for(var/mob/living/enemy in grudges.Copy())
		if(GC_DESTROYED(enemy) || enemy.stat != CONSCIOUS)
			grudges.Remove(enemy)
		else if(!(enemy in seen))
			if(prob(10))
				ease_grudge(enemy)
		else if(isnull(.) || get_dist(parent, enemy) < get_dist(parent, .))
			. = enemy

/datum/component/grudge_holder/proc/can_fight()
	var/mob/living/parent = parent_datum
	if(isnotnull(parent.client) || !isturf(parent.loc) || parent.incapacitated())
		return FALSE
	return !istype(parent.wear_mask, /obj/item/clothing/mask/muzzle)

/datum/component/grudge_holder/proc/can_chase()
	var/mob/living/parent = parent_datum
	return parent.canmove && isnull(parent.pulledby) && !length(parent.grabbed_by)

// Runs after somebody for about as long as it takes for us to process again, and attacks them if we catch up.
/datum/component/grudge_holder/proc/chase(mob/living/enemy)
	set waitfor = FALSE

	if(is_chasing)
		return

	is_chasing = TRUE
	var/mob/living/parent = parent_datum
	for(var/i in 1 to 5)
		if(parent.Adjacent(enemy))
			attack(enemy)
			break
		// If they're just around a corner then we have to get closer than one tile away.
		if(!can_chase() || !step_to(parent, enemy, get_dist(parent, enemy) > 1))
			break

		sleep(clamp(parent.movement_delay() + 1, 4, 20)) // This is slightly slower than somebody who's running.
		if(GC_DESTROYED(src))
			return
		if(!has_grudge(enemy) || GC_DESTROYED(enemy) || enemy.stat != CONSCIOUS || !can_fight())
			break
	is_chasing = FALSE

/datum/component/grudge_holder/proc/attack(mob/living/enemy)
	if(!COOLDOWN_FINISHED(src, attack_cooldown))
		return
	COOLDOWN_START(src, attack_cooldown, 1.5 SECONDS)

	var/mob/living/parent = parent_datum
	var/old_intent = parent.a_intent
	parent.set_dir(get_dir(parent, enemy))
	parent.a_intent = INTENT_HARM
	parent.UnarmedAttack(enemy, TRUE)
	parent.a_intent = old_intent
	if(prob(50))
		ease_grudge(enemy)