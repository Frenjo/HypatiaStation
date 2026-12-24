/*
 * Status Effects Process
 */
PROCESS_DEF(status_effects)
	name = "Status Effects"
	schedule_interval = 0.2 SECONDS

	var/static/list/datum/status_effect/processing_list = list()

/datum/process/status_effects/do_work()
	for_no_type_check(var/datum/status_effect/effect, processing_list)
		if(GC_DESTROYED(effect)) // Something else could have ended it while we were processing the others.
			continue
		try
			effect.process()
		catch(var/exception/e)
			catch_exception(e, effect)
			qdel(effect) // Otherwise its owner could be stuck with it.
		SCHECK

/datum/process/status_effects/stat_entry()
	return list("[length(processing_list)] effect\s")