/*
 * Hallucinating
 *
 * Makes somebody see and hear things that aren't there, see /decl/hallucination.
 * The more time that this has left, the more often it happens. Nothing happens for the last 20 seconds.
 */
/datum/status_effect/hallucinating
	tick_interval = STATUS_STEP
	required_mob_type = /mob/living/carbon/human

	var/is_picking = FALSE // Whether pick_hallucinations() is running.

/datum/status_effect/hallucinating/on_remove()
	. = ..()
	var/mob/living/carbon/human/victim = owner
	for_no_type_check(var/atom/fake_attacker, victim.hallucinations)
		qdel(fake_attacker)
	victim.hallucinations.Cut()
	// Any fake pain goes away with it, unless it was cured early.
	if(world.time >= ends_at)
		victim.setHalLoss(0)

/datum/status_effect/hallucinating/tick()
	if(owner.stat == DEAD || get_time_left() < 20 SECONDS)
		return

	if(prob(3))
		fake_attack(owner)
	if(!is_picking)
		pick_hallucinations()

/datum/status_effect/hallucinating/proc/pick_hallucinations()
	set waitfor = FALSE

	is_picking = TRUE
	while(get_time_left() > 20 SECONDS)
		sleep(rand(20 SECONDS, 50 SECONDS) / (get_time_left() / (25 SECONDS)))
		if(GC_DESTROYED(src))
			return
		var/mob/living/carbon/human/victim = owner
		var/decl/hallucination/picked = victim.pick_hallucination()
		picked?.affect(victim)
		if(GC_DESTROYED(src))
			return
	is_picking = FALSE