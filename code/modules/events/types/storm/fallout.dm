/*
 * Fallout
 *
 * This is left behind if the station's nuclear device melts down, so it never happens at random. It's weaker than a radiation storm, but it
 * lasts for much longer. Somebody without any protection has about a minute before they collapse.
 * Anywhere that's safe from a storm is safe from this too, and so are shuttles.
 */
/datum/round_event/storm/fallout
	announce_when = 0
	start_when = 0
	end_when = 300 // Ten minutes.

/datum/round_event/storm/fallout/announce()
	priority_announce(
		"[station_name()]'s nuclear device has partially detonated, and radiation has spread throughout the station. It will take about ten minutes to clear. Please take shelter in maintenance or the dormitories.",
		"Radiation Alert", 'sound/AI/radiation.ogg'
	)
	make_maint_all_access(src)

/datum/round_event/storm/fallout/tick()
	for(var/mob/living/carbon/victim in GLOBL.living_mob_list)
		if(is_exposed(victim))
			victim.apply_effect(rand(3, 8), IRRADIATE, 0)

	// This goes through everybody who's connected, as somebody who dies isn't in the living mob list any more.
	for_no_type_check(var/client/player, GLOBL.clients)
		var/mob/living/carbon/victim = player.mob
		if(istype(victim) && victim.stat != DEAD && is_exposed(victim))
			player.screen |= GLOBL.global_hud.rad_storm
		else
			player.screen.Remove(GLOBL.global_hud.rad_storm)

/datum/round_event/storm/fallout/end()
	priority_announce("Radiation aboard [station_name()] has returned to a safe level. Please report to medbay if you experience any unusual symptoms.", "Radiation Alert")
	for_no_type_check(var/client/player, GLOBL.clients)
		player.screen.Remove(GLOBL.global_hud.rad_storm)
	revoke_maint_all_access(src)

/datum/round_event/storm/fallout/proc/is_exposed(mob/living/carbon/victim)
	var/turf/place = GET_TURF(victim)
	if(isnull(place) || isnotstationlevel(place.z))
		return FALSE
	var/area/room = GET_AREA(place)
	return !HAS_AREA_FLAGS(room, AREA_FLAG_IS_SHIELDED) && !istype(room, /area/shuttle)
