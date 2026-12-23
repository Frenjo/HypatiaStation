/*
 * Overriding
 *
 * Hivebots only have whatever access has been shared with their hive, so they have to override anything else before they can use it.
 * This takes ten seconds for machines and bots, which works from a distance. Airlocks take two minutes from right next to them, but
 * then give us the same control over them as an AI has. Either way, it only lasts until we move away or use something else.
 * Headsets can be overridden too, see hivebot_radio.dm.
 */
#define MACHINE_OVERRIDE_TIME (10 SECONDS)
#define AIRLOCK_OVERRIDE_TIME (2 MINUTES)
#define OVERRIDE_SPARK_INTERVAL (5 SECONDS)

/mob/living/silicon/robot/hivebot
	var/atom/movable/overriding_thing = null // What we're in the middle of overriding.
	var/override_id = 0 // Goes up whenever an override starts or stops, so that an old one can't finish a newer one.

	var/atom/movable/overridden_thing = null // What we've overridden, which we can use until we move away from it.
	var/turf/overridden_from = null // Where we were when we overrode it.

/mob/living/silicon/robot/hivebot/can_access(atom/movable/thing)
	return shell_controller?.can_access(thing) || has_overridden(thing) || hivebot_hive?.has_access(thing)

/mob/living/silicon/robot/hivebot/can_control_airlock(obj/machinery/door/airlock/airlock)
	return shell_controller?.can_control_airlock(airlock) || has_overridden(airlock)

/mob/living/silicon/robot/hivebot/proc/has_overridden(atom/movable/thing)
	return isnotnull(thing) && thing == overridden_thing && is_near_override()

/mob/living/silicon/robot/hivebot/Move()
	. = ..()
	check_override()

/mob/living/silicon/robot/hivebot/interface_with(atom/A)
	if(A != overridden_thing)
		stop_using_override()

	if(try_scan(A))
		return

	if(!has_ai_inside() && (try_survey(A) || try_read_records(A))) // An AI would rather use them.
		return

	if(istype(A, /obj/item/radio/headset))
		override_headset(A)
		return

	if(istype(A, /obj/machinery/door/airlock))
		interface_with_airlock(A)
		return

	if(istype(A, /obj/machinery) || isbot(A))
		var/atom/movable/thing = A
		if(!thing.allowed(src) && !try_override(thing, MACHINE_OVERRIDE_TIME))
			return
	..()

// Airlocks that we have access to just open and close. We only get to control the rest of one by overriding it.
/mob/living/silicon/robot/hivebot/proc/interface_with_airlock(obj/machinery/door/airlock/airlock)
	if(istype(airlock, /obj/machinery/door/airlock/hivebot)) // These can't be overridden, even by an AI.
		airlock.attack_ai(src)
		return
	if(!can_control_airlock(airlock))
		if(airlock.allowed(src) && !airlock.locked)
			if(airlock.density)
				airlock.open()
			else
				airlock.close()
			return
		if(!can_override_airlock(airlock) || !try_override(airlock, AIRLOCK_OVERRIDE_TIME))
			return
	if(airlock.canAIControl()) // Somebody might have cut the wire since.
		airlock.add_hiddenprint(src)
		airlock.attack_ai(src)
	else
		to_chat(src, SPAN_WARNING("\The [airlock] isn't responding to you."))

/mob/living/silicon/robot/hivebot/proc/can_override_airlock(obj/machinery/door/airlock/airlock)
	if(!airlock.Adjacent(src))
		to_chat(src, SPAN_WARNING("You need to be next to \the [airlock] to override it."))
		return FALSE
	if(!airlock.has_power() || !airlock.canAIControl())
		to_chat(src, SPAN_WARNING("\The [airlock] isn't responding to you."))
		return FALSE
	return TRUE

// Tries to override something. Returns TRUE if we can now use it.
/mob/living/silicon/robot/hivebot/proc/try_override(atom/movable/thing, time)
	if(!run_override(thing, time))
		return FALSE
	overridden_thing = thing
	overridden_from = loc
	to_chat(src, SPAN_NOTICE("You have overridden \the [thing]. This will last until you move away or use something else."))
	return TRUE

// Spends some time overriding something. Returns TRUE if we finish.
/mob/living/silicon/robot/hivebot/proc/run_override(atom/movable/thing, time)
	if(isnotnull(overriding_thing))
		to_chat(src, SPAN_WARNING("You're already overriding \the [overriding_thing]."))
		return FALSE
	var/obj/machinery/machine = thing
	if(istype(machine) && (machine.stat & (BROKEN | NOPOWER)))
		to_chat(src, SPAN_WARNING("\The [machine] isn't responding to you."))
		return FALSE

	var/is_airlock = istype(thing, /obj/machinery/door/airlock)
	var/current_id = ++override_id
	overriding_thing = thing
	to_chat(src, SPAN_NOTICE("You start to override \the [thing]. This will take [get_seconds_or_minutes_text(time)], and you need to stay still."))
	if(is_airlock)
		warn_ais_of_hacking(thing)
	spawn(0)
		spark_while_overriding(current_id)

	var/finished = do_after(src, time, isbot(thing) ? null : thing) // Bots can keep moving around.
	if(current_id != override_id) // We've already been stopped by something else.
		return FALSE
	cancel_override()
	if(GC_DESTROYED(thing))
		return FALSE
	if(finished && is_airlock)
		finished = can_override_airlock(thing)
	if(!finished)
		to_chat(src, SPAN_WARNING("The override has failed."))
		return FALSE
	return TRUE

// Lets anybody nearby see what we're doing.
/mob/living/silicon/robot/hivebot/proc/spark_while_overriding(current_id)
	while(current_id == override_id && !GC_DESTROYED(overriding_thing))
		make_sparks(3, TRUE, overriding_thing)
		sleep(OVERRIDE_SPARK_INTERVAL)

/mob/living/silicon/robot/hivebot/proc/cancel_override()
	override_id++
	overriding_thing = null

/mob/living/silicon/robot/hivebot/proc/is_near_override()
	return loc == overridden_from || overridden_thing.Adjacent(src)

// Gives up whatever we've overridden if we've moved away from it.
/mob/living/silicon/robot/hivebot/proc/check_override()
	if(isnotnull(overridden_thing) && (GC_DESTROYED(overridden_thing) || !is_near_override()))
		stop_using_override()

// Gives up whatever we've overridden, and closes its windows.
/mob/living/silicon/robot/hivebot/proc/stop_using_override()
	if(isnull(overridden_thing))
		return
	if(machine == overridden_thing)
		unset_machine()
	if(istype(overridden_thing, /obj/machinery/door/airlock))
		CLOSE_BROWSER(src, "window=airlock")
	global.PCnanoui.close_user_uis(src, overridden_thing)
	if(!GC_DESTROYED(overridden_thing))
		to_chat(src, SPAN_NOTICE("You are no longer overriding \the [overridden_thing]."))
	overridden_thing = null
	overridden_from = null

#undef MACHINE_OVERRIDE_TIME
#undef AIRLOCK_OVERRIDE_TIME
#undef OVERRIDE_SPARK_INTERVAL