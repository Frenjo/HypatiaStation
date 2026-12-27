GLOBAL_GLOBL_INIT(datum/map/current_map, new CURRENT_MAP_DATUM())

/datum/map
	var/name = "Default Map"
	var/station_name = "Default Station"
	var/short_name = "Station"

	// The types of this map's own levels, in the same order as their .dmm files are included.
	// The common levels are added after these in New(), which replaces them all with their instances and fills in the lists below.
	var/list/datum/map_level/levels = list()

	var/list/station_levels = list()	// Defines which Z-levels the station exists on.
	var/list/admin_levels = list()		// Defines which Z-levels which are for admin functionality (IE Central Command and the Syndicate Shuttle).
	var/list/contact_levels = list()	// Defines which Z-levels which, for example, a Code Red announcement may affect.
	var/list/player_levels = list()		// Defines all Z-levels a character can typically reach.
	var/list/mining_levels = list()		// Defines which Z-levels have the mining and research outposts.
	var/list/telecoms_levels = list()	// Defines which Z-levels have the telecommunications satellite.
	var/list/deep_space_levels = list()	// Defines which Z-levels failed teleports end up on.
	var/list/empty_levels = list()		// Defines which Z-levels things that fall out of a shuttle in transit end up on.
	var/list/ruin_levels = list()		// Defines which Z-levels random space ruins can be placed on.
	var/list/away_levels = list()		// Defines which Z-levels have an away mission.

	// The types of the space ruins that are placed each round, see maps/~templates/ruins/_ruins.dm.
	// Bigger ones should come first, as they're harder to find room for.
	var/list/ruins = list()

	var/list/base_turf_by_z = list()	// Defines the base turf for each Z-level. Unlisted Z-levels default to world.turf.

	// This list contains the z-level numbers which can be accessed via space travel and the percentile chances to get there.
	// (Exceptions: extended, sandbox and nuke) -Errorage
	var/list/accessible_z_levels = list()

	var/adding_level = FALSE // Whether add_level() is making a new level's turfs.

/datum/map/New()
	. = ..()
	levels.Add(common_levels)
	for(var/i in 1 to length(levels))
		var/level_path = levels[i]
		var/datum/map_level/level = new level_path()
		level.z = i
		levels[i] = level
		register_level(level)

// Adds a new empty level to the world after all of the others, returning its datum.
/datum/map/proc/add_level(level_path)
	RETURN_TYPE(/datum/map_level)

	adding_level = TRUE
	world.maxz++
	adding_level = FALSE
	var/datum/map_level/level = new level_path()
	level.z = world.maxz
	levels.Add(level)
	register_level(level)
	return level

// Adds a level to each of the lists that it belongs in.
/datum/map/proc/register_level(datum/map_level/level)
	if(level.flags & MAP_LEVEL_FLAG_STATION)
		station_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_ADMIN)
		admin_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_CONTACT)
		contact_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_PLAYER)
		player_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_MINING)
		mining_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_TELECOMS)
		telecoms_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_DEEP_SPACE)
		deep_space_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_EMPTY)
		empty_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_RUINS)
		ruin_levels.Add(level.z)
	if(level.flags & MAP_LEVEL_FLAG_AWAY)
		away_levels.Add(level.z)

	if(level.space_travel_weight)
		accessible_z_levels["[level.z]"] = level.space_travel_weight
	if(isnotnull(level.base_turf))
		base_turf_by_z["[level.z]"] = level.base_turf

// Warns if a .dmm file was added, removed or moved without updating the list of levels.
/hook/startup/proc/check_map_levels()
	. = TRUE
	var/area/centcom/centcom = locate()
	if(!length(centcom?.turf_list) || isnotadminlevel(centcom.turf_list[1].z))
		TO_WORLD_LOG("WARNING: CentCom isn't on the level that [GLOBL.current_map.name] expects, are the levels listed in the wrong order?")
	if(length(GLOBL.current_map.levels) != world.maxz)
		TO_WORLD_LOG("WARNING: [GLOBL.current_map.name] lists [length(GLOBL.current_map.levels)] levels, but [world.maxz] were compiled in.")