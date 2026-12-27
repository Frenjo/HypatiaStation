/*
 * Map Templates
 *
 * A piece of map in its own .dmm file which can be put anywhere, instead of being compiled in at a fixed place.
 * Every template's file should also be listed in maps/~templates/_compile_check.dm.
 *
 * Anything loaded while the world is starting is set up by the normal startup along with the rest of the map.
 * After that, load() does it instead.
 */
/datum/map_template
	var/name
	// The template's .dmm file, starting from the main folder.
	var/path
	// The type of level that this gets if it's loaded onto a new one.
	var/level_path = /datum/map_level/template

	var/datum/parsed_map/parsed_map

// The type of level that most templates get if they're loaded onto a new one.
// Nobody can get to or from these without a shuttle or a teleporter.
/datum/map_level/template
	flags = MAP_LEVEL_FLAG_ADMIN

// Returns the template's map, which is only read from the file the first time.
/datum/map_template/proc/get_map()
	RETURN_TYPE(/datum/parsed_map)

	if(isnull(parsed_map))
		parsed_map = new /datum/parsed_map(path)
	return parsed_map

/*
 * load()
 * Puts the template into the world with its bottom left tile on the provided one, returning whether it was able to.
 * Tiles that are only space in the template are skipped, so whatever is already there is left alone.
 * Everywhere else has its turf and area replaced, but any objects or mobs which are already there stay.
 */
/datum/map_template/proc/load(turf/corner)
	. = FALSE
	if(isnull(corner))
		CRASH("Attempted to load the map template [name] without anywhere to put it.")

	var/datum/parsed_map/map = get_map()
	if(!map.width || !map.height)
		return
	if(corner.x + map.width - 1 > world.maxx || corner.y + map.height - 1 > world.maxy)
		CRASH("The map template [name] doesn't fit at [corner.x], [corner.y], [corner.z].")

	// Works out which turfs are going to be used.
	var/list/used_turfs = list()
	for(var/y in 1 to map.height)
		for(var/x in 1 to map.width)
			var/datum/parsed_tile/tile = map.get_tile(x, y)
			if(isnull(tile) || tile.is_blank())
				continue
			var/turf/T = locate(corner.x + x - 1, corner.y + y - 1, corner.z)
			if(can_replace(T))
				used_turfs[T] = tile

	// This has to go by the exact type, as locate() would also find its subtypes.
	var/alist/areas_by_type = alist()
	for_no_type_check(var/area/A, GLOBL.area_list)
		areas_by_type[A.type] = A

	// Each step is finished everywhere before the next one, because things can look at the tiles around them in New().
	var/list/turfs_by_area = list()
	for(var/turf/T as anything in used_turfs)
		var/datum/parsed_tile/tile = used_turfs[T]
		if(isnotnull(tile.area_path) && T.loc.type != tile.area_path)
			LAZYADD(turfs_by_area[tile.area_path], T)
	for(var/area_path in turfs_by_area)
		var/area/new_area = areas_by_type[area_path] || new area_path()
		new_area.take_turfs(turfs_by_area[area_path])
	// Compiled in maps make their turfs in reverse, and the order can change how air zones are split up around things like windoors.
	for(var/i in length(used_turfs) to 1 step -1)
		var/turf/T = used_turfs[i]
		load_turf(T, used_turfs[T])
	for(var/turf/T as anything in used_turfs)
		var/datum/parsed_tile/tile = used_turfs[T]
		for(var/i in 1 to length(tile.movable_paths))
			create_with_attributes(tile.movable_paths[i], T, tile.movable_attributes[i])

	// The lighting is taken care of by change_turf().
	if(global.PCinitialisation?.initialisation_started)
		// Zones clear the overlays of any turfs that are added to them, so this has to come before floor decals are initialised.
		global.PCair.setup_turfs(used_turfs)
		global.PCinitialisation.initialise_map()
		global.PCmachinery.make_missing_powernets()
		// Areas tell their machines whether there's any power when they're initialised, but these ones might have already existed.
		var/list/area/areas = list()
		for_no_type_check(var/turf/T, used_turfs)
			areas |= T.loc
		for_no_type_check(var/area/A, areas)
			A.power_change()
	return TRUE

/*
 * load_on_new_level()
 * Puts the template in the middle of a new level of its own.
 * Returns the bottom left turf of where it went, or null if it couldn't be loaded.
 */
/datum/map_template/proc/load_on_new_level()
	RETURN_TYPE(/turf)

	var/datum/parsed_map/map = get_map()
	if(!map.width || !map.height)
		return null

	var/datum/map_level/level = GLOBL.current_map.add_level(level_path)
	level.name = name
	var/turf/corner = locate(floor((world.maxx - map.width) / 2) + 1, floor((world.maxy - map.height) / 2) + 1, level.z)
	if(!load(corner))
		return null
	TO_WORLD_LOG("Loaded the [name] onto level [level.z].")
	return corner

// Whether the template is already in the world and can't have a second copy.
/datum/map_template/proc/is_loaded()
	return FALSE

// Whether the template is allowed to use the provided turf, any that it can't are left alone.
/datum/map_template/proc/can_replace(turf/T)
	return TRUE

/datum/map_template/proc/load_turf(turf/T, datum/parsed_tile/tile)
	if(isnull(tile.turf_path) || (T.type == tile.turf_path && !length(tile.turf_attributes)))
		return

	create_with_attributes(tile.turf_path, T, tile.turf_attributes)

/*
 * Attributes
 *
 * Map files can edit the variables of anything in them, and with compiled in maps those are set before New() is called.
 * To get as close as possible to that, /atom/New() sets them before doing anything else.
 */
// The type of the atom that's being created, so that anything else which it makes in New() doesn't get its variables instead.
GLOBAL_BYOND(map_attributes_type)
GLOBAL_BYOND_ALIST(map_attributes)

/proc/create_with_attributes(path, turf/T, list/attributes)
	RETURN_TYPE(/atom)

	if(length(attributes))
		global.map_attributes_type = path
		global.map_attributes = attributes
	var/atom/A = ispath(path, /turf) ? T.change_turf(path) : new path(T)
	// Some things don't call the parent New(), so theirs have to be set afterwards.
	if(length(attributes) && global.map_attributes_type == path)
		A?.apply_map_attributes()
	return A

/atom/proc/apply_map_attributes()
	var/list/attributes = global.map_attributes
	global.map_attributes_type = null
	global.map_attributes = null
	for(var/name in attributes)
		if(!(name in vars))
			TO_WORLD_LOG("WARNING: A map template tried to set [name] on [type], which doesn't have it.")
			continue
		var/value = attributes[name]
		// The attributes are shared by every copy of the tile, but lists shouldn't be.
		if(islist(value))
			var/list/original = value
			value = original.Copy()
		vars[name] = value