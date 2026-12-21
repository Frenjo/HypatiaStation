/turf/ex_act(severity)
	return FALSE

/turf/bullet_act(obj/projectile/proj)
	if(istype(proj, /obj/projectile/energy/beam/pulse))
		ex_act(EX_ACT_HEAVY)
	else if(istype(proj, /obj/projectile/bullet/gyro))
		explosion(src, -1, 0, 2)
	. = ..()

/turf/proc/adjacent_fire_act(turf/open/floor/source, temperature, volume)
	return