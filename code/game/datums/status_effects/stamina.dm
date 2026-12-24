/*
 * Stamina Effects
 *
 * Stamina damage wears somebody out without hurting them, and all of it goes away at once if they haven't taken any for a while.
 * These shouldn't be applied directly, use take_stamina_damage() instead.
 */
/datum/status_effect/stamina_loss
	required_mob_type = /mob/living/carbon

	var/amount = 0

/datum/status_effect/stamina_loss/on_remove()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/incapacitating/exhausted)
	update_hud()

/datum/status_effect/stamina_loss/get_movement_delay()
	return amount >= STAMINA_LOSS_SLOWDOWN ? amount / 25 : ..()

/datum/status_effect/stamina_loss/proc/add_damage(damage, limit)
	amount = max(amount, min(amount + damage, limit))
	if(amount >= STAMINA_LOSS_COLLAPSE)
		owner.apply_status_effect(/datum/status_effect/incapacitating/exhausted, INFINITY)
	update_hud()

/datum/status_effect/stamina_loss/proc/update_hud()
	owner.hud_used?.stamina_icon?.update_status(owner)

// Knocks them over and stops them from doing anything, but they stay awake. This lasts until they get their stamina back.
// It has no icon as their stamina bar shows it instead.
/datum/status_effect/incapacitating/exhausted
	required_flag = CANSTUN
	required_mob_type = /mob/living/carbon

	var/hits_taken = 0 // How many times they've been hit since they collapsed.

/datum/status_effect/incapacitating/exhausted/on_apply()
	. = ..()
	if(owner.stat == CONSCIOUS)
		owner.visible_message(
			"<B>[owner]</B> slumps to the ground, too weak to continue fighting.",
			SPAN_NOTICE("You're too exhausted to keep going...")
		)

// Returns TRUE if being hit again should stop them from recovering.
// Each hit makes the next one less effective, so nobody can be kept on the ground forever.
/datum/status_effect/incapacitating/exhausted/proc/take_hit(damage)
	. = ceil(sqrt(damage) / 2) > hits_taken
	hits_taken++