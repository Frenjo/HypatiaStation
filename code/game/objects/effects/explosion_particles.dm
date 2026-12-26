// Originally from code/WorkInProgress/explosion_particles.dm.
/obj/effect/expl_particles
	name = "explosive particles"
	icon = 'icons/effects/effects.dmi'
	icon_state = "explosion_particle"
	opacity = TRUE
	anchored = TRUE
	mouse_opacity = FALSE

/obj/effect/expl_particles/initialise()
	. = ..()
	QDEL_IN(src, 1.5 SECONDS)

/datum/effect/system/expl_particles/set_up(n = 10, loca)
	number = n
	location = isturf(loca) ? loca : GET_TURF(loca)

/datum/effect/system/expl_particles/start()
	var/i = 0
	for(i = 0, i < src.number, i++)
		spawn(0)
			var/obj/effect/expl_particles/expl = new /obj/effect/expl_particles(src.location)
			var/direct = pick(GLOBL.alldirs)
			for(i = 0, i < pick(1;25, 2;50, 3, 4;200), i++)
				sleep(1)
				step(expl, direct)

/obj/effect/explosion
	name = "explosive particles"
	icon = 'icons/effects/96x96.dmi'
	icon_state = "explosion"
	opacity = TRUE
	anchored = TRUE
	mouse_opacity = FALSE
	pixel_x = -32
	pixel_y = -32

/obj/effect/explosion/initialise()
	. = ..()
	QDEL_IN(src, 1 SECOND)

/datum/effect/system/explosion/set_up(loca)
	location = isturf(loca) ? loca : GET_TURF(loca)

/datum/effect/system/explosion/start()
	new/obj/effect/explosion(location)
	var/datum/effect/system/expl_particles/P = new/datum/effect/system/expl_particles()
	P.set_up(10, location)
	P.start()
	spawn(5)
		make_smoke(5, FALSE, location)