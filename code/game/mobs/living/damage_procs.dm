
/*
 * Damage
 *
 * Every kind of mob takes and heals damage through the procs in this file, and only overrides the ones that it does differently.
 *
 * apply_damage() is for being hit somewhere by something, and can be blocked.
 * take_organ_damage() and heal_organ_damage() are for one random limb or part, for anybody who has them.
 * take_overall_damage() and heal_overall_damage() are for all over.
 * adjustToxLoss() and so on are for one kind of damage without anything else, and need updatehealth() calling afterwards.
 *
 * Nothing should set health by itself. It's worked out from the damage by updatehealth().
 */

/*
 * Health
 */
// Works out our health from how hurt we are.
/mob/living/proc/updatehealth()
	if(has_trait(/decl/trait/godmode))
		health = get_full_health()
		set_stat(CONSCIOUS)
		return
	health = get_full_health() - get_total_damage()

// Returns the health that we have when we're not hurt.
/mob/living/proc/get_full_health()
	return maxHealth

// Returns how much damage counts against our health. Override this for anything that some kinds of damage don't matter to.
/mob/living/proc/get_total_damage()
	return getOxyLoss() + getToxLoss() + getFireLoss() + getBruteLoss() + getCloneLoss()

/*
 * Kinds Of Damage
 */
// Returns what the provided amount of damage should be after it changes. This stays the same if we can't be hurt.
/mob/living/proc/get_changed_damage(current_damage, change)
	if(has_trait(/decl/trait/godmode))
		return current_damage
	return clamp(current_damage + change, 0, maxHealth * 2)

/mob/living/proc/getBruteLoss()
	return bruteloss

/mob/living/proc/adjustBruteLoss(amount)
	bruteloss = get_changed_damage(bruteloss, amount)

/mob/living/proc/getFireLoss()
	return fireloss

/mob/living/proc/adjustFireLoss(amount)
	fireloss = get_changed_damage(fireloss, amount)

/mob/living/proc/getOxyLoss()
	return oxyloss

/mob/living/proc/adjustOxyLoss(amount)
	oxyloss = get_changed_damage(oxyloss, amount)

/mob/living/proc/setOxyLoss(amount)
	if(!has_trait(/decl/trait/godmode))
		oxyloss = amount

/mob/living/proc/getToxLoss()
	return toxloss

/mob/living/proc/adjustToxLoss(amount)
	toxloss = get_changed_damage(toxloss, amount)

/mob/living/proc/setToxLoss(amount)
	if(!has_trait(/decl/trait/godmode))
		toxloss = amount

/mob/living/proc/getCloneLoss()
	return cloneloss

/mob/living/proc/adjustCloneLoss(amount)
	cloneloss = get_changed_damage(cloneloss, amount)

/mob/living/proc/setCloneLoss(amount)
	if(!has_trait(/decl/trait/godmode))
		cloneloss = amount

/mob/living/proc/getBrainLoss()
	return brainloss

/mob/living/proc/adjustBrainLoss(amount)
	brainloss = get_changed_damage(brainloss, amount)

/mob/living/proc/setBrainLoss(amount)
	if(!has_trait(/decl/trait/godmode))
		brainloss = amount

// How worn out we are, which is separate from our health. See /datum/status_effect/stamina_loss.
/mob/living/proc/get_stamina_loss()
	var/datum/status_effect/stamina_loss/effect = get_status_effect(/datum/status_effect/stamina_loss)
	return effect?.amount || 0

// Wears us out, up to the provided limit.
/mob/living/proc/take_stamina_damage(amount, limit = STAMINA_LOSS_MAX)
	if(amount <= 0 || stat == DEAD || has_trait(/decl/trait/godmode))
		return
	var/datum/status_effect/incapacitating/exhausted/exhaustion = get_status_effect(/datum/status_effect/incapacitating/exhausted)
	if(isnotnull(exhaustion) && !exhaustion.take_hit(amount))
		return

	apply_status_effect(/datum/status_effect/stamina_loss, STAMINA_RECOVERY_TIME)
	var/datum/status_effect/stamina_loss/effect = get_status_effect(/datum/status_effect/stamina_loss)
	effect?.add_damage(amount, limit)

/*
 * Whole Body
 */
// Heals one random limb or part that's hurt, for anybody who has them.
/mob/living/proc/heal_organ_damage(brute, burn)
	heal_overall_damage(brute, burn)

// Damages one random limb or part, for anybody who has them.
/mob/living/proc/take_organ_damage(brute, burn, sharp = FALSE, edge = FALSE)
	take_overall_damage(brute, burn, sharp, edge)

// Heals as many limbs or parts as it can, in a random order.
/mob/living/proc/heal_overall_damage(brute, burn)
	if(brute)
		adjustBruteLoss(-brute)
	if(burn)
		adjustFireLoss(-burn)
	updatehealth()

// Damages as many limbs or parts as it can, in a random order.
/mob/living/proc/take_overall_damage(brute, burn, sharp = FALSE, edge = FALSE, used_weapon = null)
	if(has_trait(/decl/trait/godmode))
		return
	if(brute)
		adjustBruteLoss(brute)
	if(burn)
		adjustFireLoss(burn)
	updatehealth()

// Heals the provided amount of damage in total, dents before burns. This is for repairing machines.
/mob/living/proc/repair_damage(amount)
	var/brute = min(amount, getBruteLoss())
	heal_overall_damage(brute, amount - brute)

/*
 * Being Hit
 */
/*
	apply_damage(a,b,c)
	args
	a:damage - How much damage to take
	b:damage_type - What type of damage to take, brute, burn
	c:def_zone - Where to take the damage if its brute or burn
	Returns
	standard 0 if fail
*/
/mob/living/proc/apply_damage(damage = 0, damagetype = BRUTE, def_zone = null, blocked = 0, sharp = 0, edge = 0, used_weapon = null)
	if(!damage || blocked >= 2)
		return FALSE
	switch(damagetype)
		if(BRUTE)
			adjustBruteLoss(damage / (blocked + 1))
		if(BURN)
			if(MUTATION_COLD_RESISTANCE in mutations)
				damage = 0
			adjustFireLoss(damage / (blocked + 1))
		if(TOX)
			adjustToxLoss(damage / (blocked + 1))
		if(OXY)
			adjustOxyLoss(damage / (blocked + 1))
		if(CLONE)
			adjustCloneLoss(damage / (blocked + 1))
		if(STAMINA)
			take_stamina_damage(damage / (blocked + 1))
	updatehealth()
	return TRUE


/mob/living/proc/apply_damages(brute = 0, burn = 0, tox = 0, oxy = 0, clone = 0, stamina = 0, def_zone = null, blocked = 0)
	if(blocked >= 2)
		return FALSE
	if(brute)
		apply_damage(brute, BRUTE, def_zone, blocked)
	if(burn)
		apply_damage(burn, BURN, def_zone, blocked)
	if(tox)
		apply_damage(tox, TOX, def_zone, blocked)
	if(oxy)
		apply_damage(oxy, OXY, def_zone, blocked)
	if(clone)
		apply_damage(clone, CLONE, def_zone, blocked)
	if(stamina)
		apply_damage(stamina, STAMINA, def_zone, blocked)
	return TRUE



/mob/living/proc/apply_effect(effect = 0, effecttype = STUN, blocked = 0)
	if(!effect || blocked >= 2)
		return FALSE
	switch(effecttype)
		if(STUN)
			Stun(effect / (blocked + 1))
		if(WEAKEN)
			Weaken(effect / (blocked + 1))
		if(PARALYZE)
			Paralyse(effect / (blocked + 1))
		if(IRRADIATE)
			radiation += max((((effect - (effect * (getarmor(null, "rad") / 100)))) / (blocked + 1)), 0) //Rads auto check armor
		if(STUTTER)
			if(status_flags & CANSTUN) // stun is usually associated with stutter
				make_stutter(effect / (blocked + 1))
		if(EYE_BLUR)
			blur_eyes(effect / (blocked + 1))
		if(DROWSY)
			make_drowsy(effect / (blocked + 1))
	updatehealth()
	return TRUE


/mob/living/proc/apply_effects(stun = 0, weaken = 0, paralyze = 0, irradiate = 0, stutter = 0, eyeblur = 0, drowsy = 0, stamina = 0, blocked = 0)
	if(blocked >= 2)
		return FALSE
	if(stun)
		apply_effect(stun, STUN, blocked)
	if(weaken)
		apply_effect(weaken, WEAKEN, blocked)
	if(paralyze)
		apply_effect(paralyze, PARALYZE, blocked)
	if(irradiate)
		apply_effect(irradiate, IRRADIATE, blocked)
	if(stutter)
		apply_effect(stutter, STUTTER, blocked)
	if(eyeblur)
		apply_effect(eyeblur, EYE_BLUR, blocked)
	if(drowsy)
		apply_effect(drowsy, DROWSY, blocked)
	if(stamina)
		take_stamina_damage(stamina / (blocked + 1))
	return TRUE
