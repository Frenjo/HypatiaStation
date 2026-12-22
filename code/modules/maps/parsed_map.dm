/*
 * Parsed Maps
 *
 * Reads a .dmm file and holds what's in it, without making anything. See map_template.dm for what puts it into the world.
 *
 * Both the normal .dmm format and the TGM one are supported, but only the first level of a file is used.
 * Anything that can't be understood is skipped and leaves a warning in the server log.
 */
/datum/parsed_map
	// The file that this was read from.
	var/path

	var/width = 0
	var/height = 0

	// Every different tile in the map as a /datum/parsed_tile, by its key.
	var/list/tiles = list()
	// The key of the tile at each position, starting from the bottom left and going along each row.
	var/list/cells = list()

// What a single key in a map file stands for.
/datum/parsed_tile
	var/area_path
	var/turf_path
	var/list/turf_attributes

	// These two are in the same order as each other.
	var/list/movable_paths = list()
	var/list/movable_attributes = list()

// Whether this is just space with nothing in it.
/datum/parsed_tile/proc/is_blank()
	return turf_path == world.turf && area_path == world.area && !length(turf_attributes) && !length(movable_paths)

/datum/parsed_map/New(path)
	. = ..()
	src.path = path
	if(!fexists(path))
		warn("the file doesn't exist.")
		return

	var/text = replacetext(file2text(path), ascii2text(13), "")
	parse_tiles(text)
	parse_cells(text)

// Returns the tile at the provided position, where 1, 1 is the bottom left.
/datum/parsed_map/proc/get_tile(x, y)
	RETURN_TYPE(/datum/parsed_tile)

	return tiles[cells[(y - 1) * width + x]]

/datum/parsed_map/proc/warn(message)
	TO_WORLD_LOG("WARNING: [path]: [message]")

/datum/parsed_map/proc/parse_tiles(text)
	// Matches either the start of a tile, or a path in it along with whatever is between its curly brackets.
	var/static/regex/tile_regex = new(@'"(\w+)" = \(|(/[\w/]+)\s*(?:\{((?:"(?:\\.|[^"\\]+)*"|[^"}]+)*)\})?\s*[,)]', "g")

	var/datum/parsed_tile/tile = null
	var/key = null
	tile_regex.next = 1
	while(tile_regex.Find(text))
		if(length(tile_regex.group[1]))
			key = tile_regex.group[1]
			tile = new /datum/parsed_tile()
			tiles[key] = tile
			continue

		var/member_path = text2path(tile_regex.group[2])
		if(isnull(member_path))
			warn("[tile_regex.group[2]] in \"[key]\" doesn't exist.")
			continue

		var/list/attributes = parse_attributes(tile_regex.group[3])
		if(ispath(member_path, /area))
			tile.area_path = member_path
			if(length(attributes))
				warn("[member_path] in \"[key]\" has edited variables, which aren't supported for areas.")
		else if(ispath(member_path, /turf))
			if(isnotnull(tile.turf_path))
				warn("\"[key]\" has more than one turf, only the last one is used.")
			tile.turf_path = member_path
			tile.turf_attributes = attributes
		else if(ispath(member_path, /atom/movable))
			tile.movable_paths.Add(member_path)
			tile.movable_attributes.Add(list(attributes))
		else
			warn("[member_path] in \"[key]\" can't be put on a map.")

/datum/parsed_map/proc/parse_cells(text)
	// The normal format has a single block with every row in it, and the TGM one has a block for every column.
	var/static/regex/block_regex = new(@'\((\d+),(\d+),(\d+)\) = \{"\n([\w\n]+)"\}', "g")

	var/key_length = length(tiles) ? length(tiles[1]) : 0
	if(!key_length)
		warn("there are no tiles in it.")
		return

	var/list/blocks = list()
	block_regex.next = 1
	while(block_regex.Find(text))
		if(text2num(block_regex.group[3]) != 1)
			warn("only the first level is used.")
			break
		var/x = text2num(block_regex.group[1])
		var/y = text2num(block_regex.group[2])
		var/list/rows = splittext(trim(block_regex.group[4]), "\n")
		blocks.Add(list(list(x, y, rows)))
		width = max(width, x + length(rows[1]) / key_length - 1)
		height = max(height, y + length(rows) - 1)

	cells.len = width * height
	for(var/list/block in blocks)
		var/x = block[1]
		var/list/rows = block[3]
		// The first row is the top one.
		var/y = block[2] + length(rows)
		for(var/row in rows)
			y--
			for(var/i in 1 to length(row) / key_length)
				var/key = copytext(row, (i - 1) * key_length + 1, i * key_length + 1)
				if(isnull(tiles[key]))
					warn("the tile \"[key]\" is used but doesn't exist.")
				cells[(y - 1) * width + x + i - 1] = key

// Turns the variables from between the curly brackets into an associative list, or returns null if there aren't any.
/datum/parsed_map/proc/parse_attributes(text)
	RETURN_TYPE(/list)

	if(!length(text))
		return null

	var/static/regex/attribute_regex = new(@'(\w+) = ((?:"(?:\\.|[^"\\]+)*"|[^";]+)+)', "g")
	. = list()
	attribute_regex.next = 1
	while(attribute_regex.Find(text))
		var/name = attribute_regex.group[1]
		.[name] = parse_value(trim(attribute_regex.group[2]))

/datum/parsed_map/proc/parse_value(text)
	switch(text)
		if("null")
			return null
		if("TRUE")
			return TRUE
		if("FALSE")
			return FALSE

	switch(copytext(text, 1, 2))
		if("\"")
			return parse_string(copytext(text, 2, -1))
		if("'")
			// This is the same as what the compiler uses, unlike file().
			var/file_path = copytext(text, 2, -1)
			if(!fexists(file_path))
				warn("the file [file_path] doesn't exist.")
				return null
			return fcopy_rsc(file_path)
		if("/")
			. = text2path(text)
			if(isnull(.))
				warn("[text] is used as a value but doesn't exist.")
			return

	if(copytext(text, 1, 6) == "list(")
		return parse_list(copytext(text, 6, -1))

	. = text2num(text)
	if(isnull(.))
		warn("[text] is used as a value but isn't understood.")

/datum/parsed_map/proc/parse_string(text)
	if(!findtext(text, "\\"))
		return text

	// These have to be real text macros, not just the letters.
	if(copytext(text, 1, 11) == "\\improper ")
		return "\improper [parse_string(copytext(text, 11))]"
	if(copytext(text, 1, 9) == "\\proper ")
		return "\proper [parse_string(copytext(text, 9))]"

	var/static/regex/escape_regex = new(@'\\(.)', "g")
	text = replacetextEx(text, "\\n", "\n")
	text = replacetextEx(text, "\\t", "\t")
	return escape_regex.Replace(text, "$1")

// The text is everything between the list's brackets.
/datum/parsed_map/proc/parse_list(text)
	RETURN_TYPE(/list)

	// Everything is split up first, as lists can have other lists in them which use the same regex.
	var/static/regex/part_regex = new(@'"(?:\\.|[^"\\]+)*"|[(),=]|[^"(),=]+', "g")
	var/list/parts = list()
	part_regex.next = 1
	while(part_regex.Find(text))
		parts.Add(part_regex.match)

	. = list()
	if(!length(parts))
		return

	parts.Add(",") // Finishes the last entry.
	var/depth = 0
	var/current = ""
	var/key = null
	for(var/part in parts)
		if(!depth && part == "=")
			key = parse_value(trim(current))
			current = ""
			continue
		if(!depth && part == ",")
			var/value = parse_value(trim(current))
			if(isnotnull(key))
				.[key] = value
			else
				. += list(value)
			key = null
			current = ""
			continue
		if(part == "(")
			depth++
		else if(part == ")")
			depth--
		current += part