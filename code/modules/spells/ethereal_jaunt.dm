/datum/action/spell/targeted/ethereal_jaunt
	name = "Ethereal Jaunt"
	button_icon_state = "ethereal_jaunt"
	desc = "This spell creates your ethereal form, temporarily making you invisible and able to pass through walls."

	school = "transmutation"
	cooldown_time = 30 SECONDS
	clothes_req = TRUE
	range = -1
	include_user = TRUE
	centcom_cancast = FALSE //Prevent people from getting to centcom

	var/phaseshift = FALSE
	var/jaunt_duration = 50 //in deciseconds

/datum/action/spell/targeted/ethereal_jaunt/cast(list/targets, mob/living/user)
	for(var/mob/living/subject in targets)
		spawn(0)
			jaunt(subject)

/datum/action/spell/targeted/ethereal_jaunt/proc/jaunt(mob/living/subject)
	var/turf/mobloc = GET_TURF(subject)
	var/obj/effect/dummy/spell_jaunt/holder = new /obj/effect/dummy/spell_jaunt(mobloc)
	var/atom/movable/overlay/animation = new /atom/movable/overlay(mobloc)
	animation.name = "water"
	animation.density = FALSE
	animation.anchored = TRUE
	animation.icon = 'icons/mob/mob.dmi'
	animation.icon_state = "liquify"
	animation.layer = 5
	animation.master = holder

	if(phaseshift)
		animation.set_dir(subject.dir)
	flick(phaseshift ? "phase_shift" : "liquify", animation)
	subject.forceMove(holder)
	subject.client?.set_eye(holder)
	if(!phaseshift)
		make_steam(10, FALSE, mobloc)
	sleep(jaunt_duration)

	mobloc = GET_TURF(subject)
	animation.forceMove(mobloc)
	if(!phaseshift)
		make_steam(10, FALSE, mobloc)
	subject.canmove = FALSE
	sleep(20)

	if(phaseshift)
		animation.set_dir(subject.dir)
	flick(phaseshift ? "phase_shift2" : "reappear", animation)
	sleep(5)

	if(!subject.Move(mobloc))
		for(var/direction in list(1, 2, 4, 8, 5, 6, 9, 10))
			var/turf/T = get_step(mobloc, direction)
			if(isnotnull(T) && subject.Move(T))
				break
	subject.canmove = TRUE
	subject.client?.set_eye(subject)
	qdel(animation)
	qdel(holder)


/obj/effect/dummy/spell_jaunt
	name = "water"
	icon = 'icons/effects/effects.dmi'
	icon_state = "nothing"
	density = FALSE
	anchored = TRUE

	var/canmove = TRUE

/obj/effect/dummy/spell_jaunt/Destroy()
	// Eject contents if deleted somehow
	var/turf/T = GET_TURF(src)
	for_no_type_check(var/atom/movable/mover, src)
		mover.forceMove(T)
	return ..()

/obj/effect/dummy/spell_jaunt/relaymove(mob/user, direction)
	if(!src.canmove)
		return
	var/turf/newLoc = get_step(src, direction)
	if(!HAS_TURF_FLAGS(newLoc, TURF_FLAG_NO_JAUNT))
		abstract_move(newLoc)
	else
		to_chat(user, SPAN_WARNING("Some strange aura is blocking the way!"))
	src.canmove = FALSE
	spawn(2)
		src.canmove = TRUE

/obj/effect/dummy/spell_jaunt/ex_act(blah)
	return
/obj/effect/dummy/spell_jaunt/bullet_act(blah)
	return