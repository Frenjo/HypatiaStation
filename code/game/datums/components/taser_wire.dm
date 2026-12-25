/*
 * Taser Wire Component
 *
 * This is on whatever is tasing somebody, such as a gun or a turret, for as long as its electrodes are attached to them.
 * It can't fire anything else until they come off.
 */
/datum/component/taser_wire
	var/mob/living/carbon/victim = null
	var/atom/movable/shooter = null // Whoever or whatever fired the electrodes.
	var/atom/movable/origin = null // Where the wires run from, which is the exosuit if the shooter is piloting one.
	var/damage = 0 // How much stamina damage they do each second.
	var/ends_at = INFINITY
	var/last_tased = 0
	var/datum/beam/taser/beam = null

/datum/component/taser_wire/initialise(mob/living/carbon/new_victim, atom/movable/new_shooter, new_damage)
	. = ..()
	var/datum/status_effect/tased/effect = new_victim.apply_status_effect(/datum/status_effect/tased, INFINITY)
	if(isnull(effect))
		return FALSE

	victim = new_victim
	shooter = new_shooter
	origin = ismecha(shooter.loc) ? shooter.loc : shooter
	damage = new_damage
	last_tased = world.time
	if(isnull(astype(shooter, /mob)?.client)) // Anything without a player gives up after a while, or sooner if something else is already tasing them.
		ends_at = world.time + (length(effect.wires) ? 2 SECONDS : 8 SECONDS)
	effect.wires += src

	if(origin == victim) // They've managed to tase themselves.
		return
	beam = new /datum/beam/taser(origin, victim, 'icons/effects/beam.dmi', "electrodes", INFINITY, TASER_WIRE_LENGTH + 1, /obj/effect/ebeam/taser)
	beam.wires = src
	spawn()
		beam?.Start()

/datum/component/taser_wire/Destroy()
	QDEL_NULL(beam)
	var/datum/status_effect/tased/effect = victim?.get_status_effect(/datum/status_effect/tased)
	if(isnotnull(effect?.wires)) // This is null if the status effect is what's deleting us.
		effect.wires -= src
		if(!length(effect.wires))
			qdel(effect)
	victim = null
	shooter = null
	origin = null
	return ..()

// The process for status effects could still be referencing us.
/datum/component/taser_wire/finalize_qdel()
	queue_for_garbage()

// Called constantly by the status effect on our victim.
/datum/component/taser_wire/proc/tase()
	var/seconds = (world.time - last_tased) / (1 SECOND)
	last_tased = world.time
	if(!can_keep_tasing(seconds))
		detach()
		return

	victim.take_stamina_damage(damage * seconds)
	if(ismob(shooter))
		var/mob/mob_shooter = shooter
		mob_shooter.apply_status_effect(/datum/status_effect/tasing, 0.5 SECONDS)

/datum/component/taser_wire/proc/can_keep_tasing(seconds)
	if(world.time >= ends_at || GC_DESTROYED(shooter) || GC_DESTROYED(origin))
		return FALSE
	if(!isturf(origin.loc) || !isturf(victim.loc) || origin.z != victim.z)
		return FALSE
	if(get_dist(origin, victim) > TASER_WIRE_LENGTH)
		return FALSE
	// This starts from the next tile over, as exosuits and turrets could block their own view.
	if(!can_see(get_step_towards(origin, victim), victim, TASER_WIRE_LENGTH))
		return FALSE
	var/atom/movable/source = parent_datum
	return source.keep_tasing(shooter, seconds)

/datum/component/taser_wire/proc/detach()
	victim.visible_message(
		SPAN_WARNING("The electrodes come loose from [victim]."),
		SPAN_NOTICE("The electrodes stop shocking you.")
	)
	qdel(src)

// Called when our shooter tries to fire again. Clicking on whoever they're tasing lets go of them.
/datum/component/taser_wire/proc/try_let_go(mob/user, atom/target)
	if(target == victim)
		detach()
	else
		to_chat(user, SPAN_WARNING("You're still tasing [victim]! Click on them to let go."))

// Called when something moves through our wires.
/datum/component/taser_wire/proc/tangle(atom/movable/mover)
	if(!isliving(mover) || mover == victim || mover == shooter)
		return
	if(!mover.density || HAS_PASS_FLAGS(mover, PASS_FLAG_TABLE)) // They can fit underneath.
		return

	mover.visible_message(
		SPAN_WARNING("[mover] gets tangled in the electrodes!"),
		SPAN_WARNING("You get tangled in the electrodes!")
	)
	if(iscarbon(mover))
		var/mob/living/carbon/tangled = mover
		tangled.take_stamina_damage(90)
		tangled.apply_status_effect(/datum/status_effect/incapacitating/weakened, 5 SECONDS)
		tangled.make_jittery(10 SECONDS)
	detach()

// Returns TRUE if we've got electrodes attached to somebody.
/atom/movable/proc/is_tasing()
	return isnotnull(get_component(/datum/component/taser_wire))

// Called while we're tasing somebody, to use up some power. Returns FALSE if we can't anymore.
/atom/movable/proc/keep_tasing(atom/movable/shooter, seconds)
	return TRUE

/*
 * Wires
 */
/datum/beam/taser
	var/datum/component/taser_wire/wires = null

/datum/beam/taser/Destroy()
	wires = null
	return ..()

// This is still being drawn when it gets deleted.
/datum/beam/taser/finalize_qdel()
	queue_for_garbage()

/obj/effect/ebeam/taser
	name = "electrodes"
	anchored = TRUE
	mouse_opacity = FALSE

/obj/effect/ebeam/taser/Crossed(atom/movable/mover)
	. = ..()
	var/datum/beam/taser/beam = owner
	beam?.wires?.tangle(mover)