/*
 * Space Ruins
 *
 * Every ruin in the current map's ruins list is put somewhere random each round, on any level that has MAP_LEVEL_FLAG_RUINS.
 * A ruin can have different versions by giving it subtypes with their own maps, and one of them is picked each time.
 */
// How far away ruins have to be from the edges of the level.
#define RUIN_EDGE_DISTANCE 20
// How much empty space there has to be around a ruin.
#define RUIN_GAP 10
// How many random places are tried before giving up on a ruin.
#define RUIN_ATTEMPTS 100

/datum/map_template/ruin

/datum/map_template/ruin/derelict
	name = "derelict"
	path = "maps/~templates/ruins/derelict.dmm"

/datum/map_template/ruin/dj_station
	name = "DJ station"
	path = "maps/~templates/ruins/dj_station.dmm"

/datum/map_template/ruin/white_ship
	name = "white ship"
	path = "maps/~templates/ruins/white_ship.dmm"

/datum/map_template/ruin/bananium_shuttle
	name = "bananium shuttle"
	path = "maps/~templates/ruins/bananium_shuttle.dmm"

/datum/map_template/ruin/abandoned_teleporter
	name = "abandoned teleporter"
	path = "maps/~templates/ruins/abandoned_teleporter.dmm"

// Puts this ruin somewhere random, returning whether there was room for it.
/datum/map_template/ruin/proc/place()
	. = FALSE
	var/datum/parsed_map/map = get_map()
	if(!map.width || !map.height)
		return

	for(var/i in 1 to RUIN_ATTEMPTS)
		var/x = rand(RUIN_EDGE_DISTANCE + 1, world.maxx - RUIN_EDGE_DISTANCE - map.width + 1)
		var/y = rand(RUIN_EDGE_DISTANCE + 1, world.maxy - RUIN_EDGE_DISTANCE - map.height + 1)
		var/z = pick(GLOBL.current_map.ruin_levels)
		if(!has_room(x, y, z))
			continue
		TO_WORLD_LOG("Placing the [name] at [x], [y], [z].")
		return load(locate(x, y, z))

	TO_WORLD_LOG("WARNING: Couldn't find anywhere with enough room for the [name].")

// Returns whether there's nothing but space in and around where this ruin would go.
/datum/map_template/ruin/proc/has_room(x, y, z)
	for_no_type_check(var/turf/T, block(x - RUIN_GAP, y - RUIN_GAP, z, x + parsed_map.width - 1 + RUIN_GAP, y + parsed_map.height - 1 + RUIN_GAP, z))
		if(T.type != /turf/space || T.loc.type != /area/space || length(T.contents))
			return FALSE
	return TRUE

#undef RUIN_EDGE_DISTANCE
#undef RUIN_GAP
#undef RUIN_ATTEMPTS

// Called during startup, before the startup hooks and the master controller.
/datum/map/proc/place_ruins()
	if(!length(ruin_levels))
		return

	for(var/ruin_type in ruins)
		var/version = pick(typesof(ruin_type))
		var/datum/map_template/ruin/ruin = new version()
		ruin.place()