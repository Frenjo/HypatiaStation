/*
 * Map Levels
 *
 * Describes a single z-level of a map.
 * These are listed in /datum/map/var/list/levels in the same order as the .dmm files are included, which is where they get their z from.
 */
/datum/map_level
	var/name = "Unknown Level"
	var/z // The z-level this describes, set by the map.

	var/flags = 0 // MAP_LEVEL_FLAG_*, see code/__DEFINES/flags/map_level.dm.

	// The chance of ending up here after drifting off the edge of another level, relative to the other levels.
	// Levels with none can't be reached via space travel.
	var/space_travel_weight = 0

	var/base_turf // The base turf for this level, defaults to world.turf if unset.

// These two are the same for every map.
/datum/map_level/centcom
	name = "Central Command"
	flags = MAP_LEVEL_FLAG_ADMIN

/datum/map_level/transit
	name = "Transit"