/*
 * Diona Gestalt
 *
 * A rolling ball of diona nymphs, which is made when one nymph twines together with another.
 * All of the nymphs inside can move it, and it picks up more nymphs, loose items and small creatures as it goes.
 * Hitting it knocks things back out of it, and it falls apart without enough nymphs to hold it together.
 * They can also vote on what shape to take, see diona_gestalt_vote.dm for that.
 * Ported from Nebula.
 */
/obj/structure/diona_gestalt
	name = "nascent diona gestalt"
	desc = "A heaving mass of nymphs. Chirp?"
	icon = 'icons/obj/structures/diona_gestalt.dmi'
	icon_state = "gestalt"
	density = TRUE

	var/list/mob/living/carbon/primitive/nymph/nymphs = list() // All of the living nymphs in here, whether or not they have players.
	var/datum/gestalt_vote/current_vote = null
	COOLDOWN_DECLARE(move_cooldown)

/obj/structure/diona_gestalt/New()
	. = ..()
	add_overlay(mutable_appearance(icon, "eyes", UNLIT_EFFECTS_PLANE))

/obj/structure/diona_gestalt/Destroy()
	QDEL_NULL(current_vote)
	if(isnotnull(loc))
		for_no_type_check(var/atom/movable/mover, src)
			release(mover)
	return ..()

/obj/structure/diona_gestalt/get_examine_text(mob/user)
	. = ..()
	. += SPAN_INFO("It seems to be made up of at least [length(nymphs)] nymph\s.")

/obj/structure/diona_gestalt/Entered(atom/movable/mover)
	. = ..()
	var/mob/living/carbon/primitive/nymph/nymph = mover
	if(!istype(nymph) || nymph.stat == DEAD)
		return
	nymphs.Add(nymph)
	update_size()

/obj/structure/diona_gestalt/Exited(atom/movable/mover)
	. = ..()
	if(!nymphs.Remove(mover))
		return
	update_size()
	check_nymphs()

/obj/structure/diona_gestalt/proc/update_size()
	transform = matrix().Scale(clamp(length(nymphs) * 0.1, 1, 2))

// Falls apart if there aren't enough nymphs left, or if none of them have players.
/obj/structure/diona_gestalt/proc/check_nymphs()
	set waitfor = FALSE

	sleep(0) // Whatever's just left might not have finished moving yet.
	if(GC_DESTROYED(src))
		return
	if(length(nymphs) >= 2)
		for_no_type_check(var/mob/living/carbon/primitive/nymph/nymph, nymphs)
			if(isnotnull(nymph.client))
				return
	visible_message(SPAN_DANGER("\The [src] has completely split apart!"))
	qdel(src)

/*
 * Rolling
 */
// Anybody can steer, so they'll have to agree on where they're going.
/obj/structure/diona_gestalt/relaymove(mob/user, direction)
	if(!(user in nymphs) || !isturf(loc) || !COOLDOWN_FINISHED(src, move_cooldown))
		return
	COOLDOWN_START(src, move_cooldown, 0.5 SECONDS)
	glide_size = DELAY_TO_GLIDE_SIZE(0.5 SECONDS)
	step(src, direction)

/obj/structure/diona_gestalt/Move()
	. = ..()
	if(!. || !isturf(loc))
		return
	for_no_type_check(var/atom/movable/mover, loc)
		roll_up(mover, TRUE)

/obj/structure/diona_gestalt/Bump(atom/A, yes)
	. = ..()
	if(!yes)
		return
	spawn(0)
		if(!GC_DESTROYED(src) && !GC_DESTROYED(A) && A.Adjacent(src))
			roll_into(A)

/obj/structure/diona_gestalt/Bumped(atom/movable/AM)
	. = ..()
	if(istype(AM, /mob/living/carbon/primitive/nymph) && AM.Adjacent(src))
		roll_up(AM)

// Picks up whatever we've just bumped into if we can, and takes its place.
/obj/structure/diona_gestalt/proc/roll_into(atom/movable/thing)
	var/atom/old_loc = thing.loc
	var/obj/structure/diona_gestalt/other = thing
	if(istype(other))
		combine_with(other)
	else if(!roll_up(thing))
		return
	step_towards(src, old_loc)

/obj/structure/diona_gestalt/proc/combine_with(obj/structure/diona_gestalt/other)
	for_no_type_check(var/atom/movable/mover, other)
		engulf(mover)
	qdel(other)
	visible_message(SPAN_NOTICE("The nascent gestalts combine together!"))

// Returns TRUE if we managed to pick it up.
/obj/structure/diona_gestalt/proc/roll_up(atom/movable/thing, silent = FALSE)
	if(!can_roll_up(thing))
		return FALSE
	if(!silent)
		visible_message(SPAN_NOTICE("\The [thing] is engulfed by \the [src]."))
	engulf(thing)
	return TRUE

/obj/structure/diona_gestalt/proc/can_roll_up(atom/movable/thing)
	if(!ismovable(thing) || GC_DESTROYED(thing) || thing.anchored || !isturf(thing.loc))
		return FALSE
	if(isitem(thing))
		var/obj/item/item = thing
		return item.w_class <= get_max_item_size()
	if(!isliving(thing))
		return FALSE
	var/mob/living/living = thing
	if(isnotnull(living.buckled))
		return FALSE
	return is_small_creature(living) || (length(nymphs) >= 20 && ishuman(living))

// Bigger gestalts can hold onto bigger items.
/obj/structure/diona_gestalt/proc/get_max_item_size()
	switch(length(nymphs))
		if(0 to 2)
			return WEIGHT_CLASS_SMALL
		if(3 to 4)
			return WEIGHT_CLASS_NORMAL
		if(5 to 6)
			return WEIGHT_CLASS_BULKY
	return WEIGHT_CLASS_HUGE

/obj/structure/diona_gestalt/proc/is_small_creature(mob/living/living)
	// These are small enough too, but can still open doors, so they don't have the trait.
	var/static/list/small_types = list(
		/mob/living/carbon/primitive,
		/mob/living/carbon/alien/larva,
		/mob/living/silicon/robot/drone,
		/mob/living/simple/borer,
		/mob/living/simple/cat,
		/mob/living/simple/corgi,
		/mob/living/simple/tomato
	)
	if(living.has_trait(/decl/trait/small) || living.is_lesser_form())
		return TRUE
	for(var/small_type in small_types)
		if(istype(living, small_type))
			return TRUE
	return FALSE

// Moves something into us, without checking whether it should be able to.
/obj/structure/diona_gestalt/proc/engulf(atom/movable/thing)
	thing.pulledby?.stop_pulling()
	var/mob/living/carbon/primitive/nymph/nymph = thing
	if(istype(nymph) && nymph.stat != DEAD)
		nymph.join_gestalt(src)
		return
	thing.forceMove(src)

/*
 * Splitting Apart
 */
/obj/structure/diona_gestalt/proc/release(atom/movable/thing)
	var/mob/living/carbon/primitive/nymph/nymph = thing
	if(istype(nymph))
		nymph.leave_gestalt()
		return
	thing.forceMove(GET_TURF(src))

// Lets go of something. If we're not told what, then it's something that we've picked up, or one of our nymphs if there isn't anything.
/obj/structure/diona_gestalt/proc/shed(atom/movable/thing = null)
	if(isnull(thing))
		var/list/atom/movable/choices = contents - nymphs
		if(!length(choices))
			choices = nymphs
		if(!length(choices))
			return
		thing = pick(choices)

	visible_message(SPAN_DANGER("\The [thing] splits away from \the [src]!"))
	release(thing)
	return thing

// Lets go of something at random, and sends it flying.
/obj/structure/diona_gestalt/proc/knock_loose()
	set waitfor = FALSE

	var/turf/target = get_edge_target_turf(src, pick(GLOBL.alldirs))
	var/atom/movable/thing = shed()
	thing?.throw_at(target, rand(1, 3), rand(3, 5))

/obj/structure/diona_gestalt/attack_weapon(obj/item/W, mob/user)
	if(user.loc == src)
		return FALSE
	. = ..()
	if(. && W.force)
		knock_loose()

/obj/structure/diona_gestalt/attack_animal(mob/living/user)
	struck_by(user)

/obj/structure/diona_gestalt/attack_slime(mob/user)
	struck_by(user)

/obj/structure/diona_gestalt/attack_paw(mob/user)
	if(user.a_intent == INTENT_HARM)
		struck_by(user)
		return
	if(istype(user, /mob/living/carbon/primitive/nymph))
		roll_up(user)

/obj/structure/diona_gestalt/proc/struck_by(mob/living/user)
	if(user.loc == src)
		return
	var/mob/living/simple/animal = user
	if(istype(animal) && !animal.melee_damage_upper)
		return
	visible_message(SPAN_DANGER("\The [user] strikes \the [src]!"))
	knock_loose()

/obj/structure/diona_gestalt/hitby(atom/movable/AM)
	. = ..()
	if(AM.loc != loc) // Otherwise it's something that we've just thrown, which couldn't go anywhere.
		knock_loose()

/obj/structure/diona_gestalt/bullet_act(obj/projectile/bullet)
	. = ..()
	if(bullet.damage && !bullet.nodamage && (bullet.damage_type == BRUTE || bullet.damage_type == BURN))
		knock_loose()

/obj/structure/diona_gestalt/ex_act(severity)
	for(var/i in 1 to rand(1, 3))
		knock_loose()