/*
 * Common Levels
 *
 * These are always compiled in, no matter which map is used, so maps don't need to include or list them.
 * They come after the map's own levels, which means that this has to stay below the map in the .dme.
 */
#include "centcom.dmm"
#include "transit.dmm"

// This has to match the order of the includes above.
/datum/map/var/list/common_levels = list(
	/datum/map_level/centcom,
	/datum/map_level/transit
)

/datum/map_level/centcom
	name = "Central Command"
	flags = MAP_LEVEL_FLAG_ADMIN

/datum/map_level/transit
	name = "Transit"