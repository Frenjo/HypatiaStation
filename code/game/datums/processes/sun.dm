/*
 * Sun Process
 *
 * Moves the sun once a minute, then tells every solar control computer so that they can update their panels.
 * This used to just poke the global /datum/sun instance, but now it's all internal.
 */
PROCESS_DEF(sun)
	name = "Sun"
	schedule_interval = 1 MINUTE

	var/angle = 0	// The direction that the sun is in, clockwise from north.
	var/dx = 0		// How far to move along each axis for every step towards the sun.
	var/dy = 1
	var/rate

/datum/process/sun/setup()
	rate = rand(750, 1250) / 1000			// 75.0% - 125.0% of standard rotation
	if(prob(50))
		rate = -rate

/datum/process/sun/do_work()
	/*
	 * Yields a 45 - 75 IC minute rotational period
	 * Rotation rate can vary from 4.8 deg/min to 8 deg/min (288 to 480 deg/hr)
	*/
	angle = ((rate * world.time / 100) % 360 + 360) % 360

	// The larger of the two is always a whole step.
	var/s = sin(angle)
	var/c = cos(angle)
	var/largest = max(abs(s), abs(c))
	dx = s / largest
	dy = c / largest

	FOR_MACHINES_SUBTYPED(computer, /obj/machinery/power/solar_control)
		if(!GC_DESTROYED(computer))
			computer.update()
		SCHECK

// Returns TRUE if there's a solid turf between something and the sun.
/datum/process/sun/proc/is_shaded(atom/thing)
	var/ax = thing.x
	var/ay = thing.y
	for(var/i in 1 to 20) // 20 steps is enough.
		ax += dx
		ay += dy
		var/turf/T = locate(round(ax, 0.5), round(ay, 0.5), thing.z)
		if(isnull(T) || T.x == 1 || T.x == world.maxx || T.y == 1 || T.y == world.maxy) // It reached the edge of the map.
			return FALSE
		if(T.density)
			return TRUE
	return FALSE