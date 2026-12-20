/*
 * Hive
 *
 * Everything that a mainframe shares with its hivebots. This outlives the mainframe, as its hivebots can too.
 */
/datum/hive
	var/mob/living/silicon/hive_mainframe/mainframe = null
	var/list/mob/living/silicon/robot/hivebot/hivebots = list()

/datum/hive/New(mob/living/silicon/hive_mainframe/new_mainframe)
	. = ..()
	mainframe = new_mainframe

/datum/hive/Destroy()
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		hivebot.hive = null
	hivebots.Cut()
	mainframe = null
	return ..()

// Adds a hivebot to this hive, and removes it from any other.
/datum/hive/proc/add_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	if(hivebot.hive == src)
		return
	hivebot.hive?.remove_hivebot(hivebot)
	hivebot.hive = src
	hivebots.Add(hivebot)

/datum/hive/proc/remove_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	hivebots.Remove(hivebot)
	if(hivebot.hive == src)
		hivebot.hive = null

// Returns TRUE if the mainframe can reach something, which has to be on the same level as it.
// Hivebots which have outlived their mainframe don't need one, so they're always in range.
/datum/hive/proc/is_in_range(atom/thing)
	if(isnull(mainframe))
		return TRUE
	var/turf/mainframe_turf = GET_TURF(mainframe)
	var/turf/place = GET_TURF(thing)
	return isnotnull(place) && mainframe_turf?.z == place.z

// Returns the closest hivebot that nobody's using, or null if there aren't any.
/datum/hive/proc/get_nearest_empty_hivebot(atom/location)
	RETURN_TYPE(/mob/living/silicon/robot/hivebot)

	var/nearest_distance = INFINITY
	var/turf/start = GET_TURF(location)
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(hivebot.stat == DEAD || !hivebot.is_empty_shell())
			continue
		var/turf/place = GET_TURF(hivebot)
		var/distance = get_dist(start, place)
		if(start?.z != place?.z) // Anything on our own level is closer.
			distance += world.maxx + world.maxy
		if(distance < nearest_distance)
			nearest_distance = distance
			. = hivebot