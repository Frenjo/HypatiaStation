/*
 * Map Templates
 *
 * A piece of map in its own .dmm file which can be put anywhere, instead of being compiled in at a fixed place.
 * Every template's file should also be listed in maps/~templates/_compile_check.dm.
 *
 * These can currently only be loaded while the world is starting, before the master controller is set up.
 * That way the normal startup takes care of initialising everything, along with its air, lighting and power.
 */
/datum/map_template
	var/name
	// The template's .dmm file, starting from the main folder.
	var/path

	var/datum/parsed_map/parsed_map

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
	if(isnotnull(global.CTmaster))
		CRASH("Attempted to load the map template [name] after startup.")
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
	return TRUE

/datum/map_template/proc/load_turf(turf/T, datum/parsed_tile/tile)
	if(isnull(tile.turf_path) || (T.type == tile.turf_path && !length(tile.turf_attributes)))
		return

	// This isn't qdel() because that would leave a new space turf behind, which then has to be destroyed as well.
	T.Destroy()
	T.gc_destroyed = world.time // Stops Del() from calling Destroy() again.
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

	if(!length(attributes))
		return new path(T)

	global.map_attributes_type = path
	global.map_attributes = attributes
	var/atom/A = new path(T)
	// Some things don't call the parent New(), so theirs have to be set afterwards.
	if(global.map_attributes_type == path)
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