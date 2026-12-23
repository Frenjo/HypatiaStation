/*
 * Projectiles Process
 *
 * Moves everything which has been fired, except for beams as those hit instantly.
 */
PROCESS_DEF(projectiles)
	name = "Projectiles"

	var/static/list/obj/projectile/processing_list = list()

/datum/process/projectiles/setup()
	schedule_interval = world.tick_lag / 2 // This makes sure that we never skip a tick, as that'd make shots stutter.

/datum/process/projectiles/do_work()
	for_no_type_check(var/obj/projectile/shot, processing_list)
		if(GC_DESTROYED(shot)) // Something else could have deleted it while we were moving the others.
			continue
		if(shot.arrives_at > world.time) // It's still crossing its tile.
			continue
		try
			shot.process()
		catch(var/exception/e)
			catch_exception(e, shot)
			qdel(shot) // Otherwise it'd be stuck in the air.
		SCHECK

/datum/process/projectiles/stat_entry()
	return list("[length(processing_list)] projectile\s")