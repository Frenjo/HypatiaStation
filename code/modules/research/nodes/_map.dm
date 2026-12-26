/*
 * Tech Maps
 *
 * Arranges the nodes of a category into a map, so that nodes don't need to have their positions set by hand.
 *	Nodes are placed in rows, always below every node that they require.
 *	The top row is only for nodes which are already unlocked at the start of the round.
 *	Groups of linked nodes are arranged separately, then packed together with any single nodes in the gaps.
 *	Several arrangements are tried for each group. The one with the fewest crossed lines is kept, then the one with the straightest.
 * The same nodes always result in the same map.
 */
#define MAP_COLUMNS 9				// The number of nodes that fit across the map.
#define MAP_COLUMN_WIDTH 88			// The distance in pixels between nodes in the same row. This is also the width of .rdNode in research.css.
#define MAP_ROW_HEIGHT 92			// The distance in pixels between rows.
#define MAP_MAX_ROW_HEIGHT 280		// The furthest apart that rows can be moved to keep lines away from nodes.
#define MAP_MIN_WIDTH 798			// The size in pixels of the area that the map is shown in.
#define MAP_MIN_HEIGHT 600
#define MAP_NODE_CENTRE_X (MAP_COLUMN_WIDTH / 2) // The centre of a node's icon in pixels, from its top left corner.
#define MAP_NODE_CENTRE_Y 27
#define MAP_NODE_CLEARANCE 29		// The closest in pixels that a line can get to the centre of a node that it isn't linked to.
#define MAP_PADDING 8				// The gap in pixels above the top row.
#define MAP_ATTEMPTS 5				// The number of arrangements to try for each group.
#define MAP_SEED 1604				// Where the shuffling starts from. Any number from 1 to 30268 works.

// A finished line on the map, in pixels.
/datum/tech_node_line
	var/x1
	var/y1
	var/x2
	var/y2
	var/parent_path	// The typepath of the node that the line comes from.
	var/child_path	// The typepath of the node that the line leads to.

/datum/tech_node_line/New(new_x1, new_y1, new_x2, new_y2, new_parent_path, new_child_path)
	. = ..()
	x1 = new_x1
	y1 = new_y1
	x2 = new_x2
	y2 = new_y2
	parent_path = new_parent_path
	child_path = new_child_path

/*
 * A space in a row of a group. This is either a node or a bend, which is where a line passes through a row on its way to a lower one.
 */
/datum/tech_map_item
	var/decl/tech_node/node					// The node in this space, null for bends.
	var/row									// The index of the row that this is in.
	var/index								// The position in the row, used for checking which lines cross.
	var/x = 0								// The distance from the left of the group, in columns.
	var/wanted = 0							// Where this would like to be, used while sorting.
	var/offset = 0							// The closest that this can be to the left of its row.
	var/list/datum/tech_map_item/up = list()	// The linked items in the row above.
	var/list/datum/tech_map_item/down = list()	// The linked items in the row below.

// Returns the average position of the linked items, or the fallback if there aren't any.
/datum/tech_map_item/proc/average_index(list/datum/tech_map_item/links)
	if(!length(links))
		return index
	. = 0
	for_no_type_check(var/datum/tech_map_item/link, links)
		. += link.index
	return . / length(links)

/datum/tech_map_item/proc/average_x(list/datum/tech_map_item/links)
	if(!length(links))
		return x
	. = 0
	for_no_type_check(var/datum/tech_map_item/link, links)
		. += link.x
	return . / length(links)

/*
 * A group of linked nodes.
 */
/datum/tech_map_group
	var/list/decl/tech_node/nodes
	var/list/rows = list()		// A list of lists of /datum/tech_map_item.
	var/list/paths = list()		// A list containing every /datum/tech_map_item that each link passes through, in order.
	var/width = 1				// The size of the group, in columns and rows.
	var/height = 0
	var/on_top = FALSE			// If TRUE, this has nodes which belong on the top row of the map.
	var/random_state = MAP_SEED

/datum/tech_map_group/New(list/decl/tech_node/new_nodes)
	. = ..()
	nodes = new_nodes
	build_rows()
	choose_arrangement()
	height = length(rows)
	for_no_type_check(var/datum/tech_map_item/item, rows[1])
		if(item.node?.starts_unlocked)
			on_top = TRUE

// Works out the depth of a node, which is one more than that of its deepest parent.
/datum/tech_map_group/proc/get_depth(decl/tech_node/node, alist/depths)
	if(isnull(depths[node.type]))
		depths[node.type] = 1
		for(var/parent_path in node.parents)
			depths[node.type] = max(depths[node.type], get_depth(GET_DECL_INSTANCE(parent_path), depths) + 1)
	return depths[node.type]

// Returns TRUE if there are too many nodes and lines at the provided depth to fit in a single row.
/datum/tech_map_group/proc/is_row_full(depth, alist/depths)
	var/used = 0
	var/list/passing = list()
	for_no_type_check(var/decl/tech_node/node, nodes)
		if(depths[node.type] == depth)
			used++
		else if(depths[node.type] > depth)
			for(var/parent_path in node.parents)
				if(depths[parent_path] < depth)
					passing |= parent_path
	return used + length(passing) * 0.5 > MAP_COLUMNS

// Places every node into a row, then links them all together.
/datum/tech_map_group/proc/build_rows()
	var/alist/depths = alist()
	var/has_starting_nodes = FALSE
	for_no_type_check(var/decl/tech_node/node, nodes)
		if(node.starts_unlocked)
			has_starting_nodes = TRUE
			break
	if(has_starting_nodes)
		for_no_type_check(var/decl/tech_node/node, nodes)
			if(!node.starts_unlocked && !length(node.parents))
				depths[node.type] = 2

	var/alist/children = alist()
	var/list/parents_in_order = list() // Alists aren't kept in the order that things are added, which would change which siblings get moved.
	for_no_type_check(var/decl/tech_node/node, nodes)
		get_depth(node, depths)
		for(var/parent_path in node.parents)
			if(isnull(children[parent_path]))
				children[parent_path] = list()
				parents_in_order.Add(parent_path)
			children[parent_path] += node

	// When a row is too full, the biggest set of siblings that don't lead anywhere is moved down together.
	for(var/depth = 2, depth <= length(nodes), depth++)
		while(is_row_full(depth, depths))
			var/list/decl/tech_node/largest = list()
			for(var/parent_path in parents_in_order)
				var/list/decl/tech_node/movable = list()
				for_no_type_check(var/decl/tech_node/node, children[parent_path])
					if(depths[node.type] == depth && isnull(children[node.type]) && length(node.parents) == 1)
						movable.Add(node)
				if(length(movable) > length(largest))
					largest = movable
			if(!length(largest))
				break
			for(var/i in 1 to min(length(largest), MAP_COLUMNS - 1))
				var/decl/tech_node/node = largest[i]
				depths[node.type]++

	var/alist/items = alist()
	for_no_type_check(var/decl/tech_node/node, nodes)
		var/depth = depths[node.type]
		while(length(rows) < depth)
			rows.Add(list(list()))
		var/datum/tech_map_item/item = new /datum/tech_map_item()
		item.node = node
		item.row = depth
		items[node.type] = item
		rows[depth] += item

	// Links that skip rows get a bend in each one, so that their lines don't run through any nodes.
	// All of the links from the same node share their bends.
	var/alist/bends = alist()
	for_no_type_check(var/decl/tech_node/node, nodes)
		var/datum/tech_map_item/child = items[node.type]
		for(var/parent_path in node.parents)
			var/datum/tech_map_item/current = items[parent_path]
			var/list/datum/tech_map_item/path = list(current)
			for(var/row = current.row + 1, row < child.row, row++)
				var/datum/tech_map_item/bend = bends["[parent_path][row]"]
				if(isnull(bend))
					bend = new /datum/tech_map_item()
					bend.row = row
					bend.up.Add(current)
					current.down.Add(bend)
					bends["[parent_path][row]"] = bend
					rows[row] += bend
				path.Add(bend)
				current = bend
			current.down.Add(child)
			child.up.Add(current)
			path.Add(child)
			paths.Add(list(path))

// Returns a copy of the rows, as their order is changed constantly while arranging them.
/datum/tech_map_group/proc/copy_rows()
	RETURN_TYPE(/list)
	. = list()
	for(var/list/row in rows)
		. += list(row.Copy())

/datum/tech_map_group/proc/update_indexes()
	for(var/list/row in rows)
		for(var/i in 1 to length(row))
			var/datum/tech_map_item/item = row[i]
			item.index = i

/datum/tech_map_group/proc/swap_items(list/row, i)
	row.Swap(i - 1, i)
	var/datum/tech_map_item/item = row[i - 1]
	item.index = i - 1
	item = row[i]
	item.index = i

// Returns the number of lines that cross between two rows, starting from the provided one.
/datum/tech_map_group/proc/count_row_crossings(row_index)
	. = 0
	if(row_index < 1 || row_index >= length(rows))
		return
	var/list/starts = list()
	var/list/ends = list()
	for_no_type_check(var/datum/tech_map_item/item, rows[row_index])
		for_no_type_check(var/datum/tech_map_item/link, item.down)
			for(var/i in 1 to length(starts))
				if((item.index - starts[i]) * (link.index - ends[i]) < 0)
					.++
			starts += item.index
			ends += link.index

/datum/tech_map_group/proc/count_crossings()
	. = 0
	for(var/i in 1 to length(rows) - 1)
		. += count_row_crossings(i)

// Returns how far sideways every line goes. This is squared, as one long slanted line looks worse than several short ones.
/datum/tech_map_group/proc/get_slant()
	. = 0
	for(var/list/row in rows)
		for_no_type_check(var/datum/tech_map_item/item, row)
			for_no_type_check(var/datum/tech_map_item/link, item.down)
				. += (item.x - link.x) ** 2

// Shuffles a row. This doesn't use rand() as the map has to be the same every time.
/datum/tech_map_group/proc/shuffle_row(list/row)
	for(var/i = length(row), i > 1, i--)
		random_state = (random_state * 171) % 30269
		row.Swap(i, (random_state % i) + 1)

// Sorts a row by the average position of the items that each one links to in the row above or below.
/datum/tech_map_group/proc/sort_row(list/row, upwards)
	for_no_type_check(var/datum/tech_map_item/item, row)
		item.wanted = item.average_index(upwards ? item.up : item.down)
	for(var/i in 2 to length(row))
		var/datum/tech_map_item/item = row[i]
		var/position = i
		while(position > 1)
			var/datum/tech_map_item/previous = row[position - 1]
			if(previous.wanted <= item.wanted)
				break
			row[position] = previous
			position--
		row[position] = item
	for(var/i in 1 to length(row))
		var/datum/tech_map_item/item = row[i]
		item.index = i

// Moves a row as close as possible to the items that it links to, without overlapping or changing its order.
/datum/tech_map_group/proc/settle_row(list/row, upwards)
	// Items which want to be in the same place are merged into a block, which then moves to the average of where they all want to be.
	var/list/totals = list()
	var/list/counts = list()
	for_no_type_check(var/datum/tech_map_item/item, row)
		var/wanted
		if(upwards && length(item.up))
			wanted = item.average_x(item.up)
		else
			wanted = item.average_x(item.up + item.down)
		totals += wanted - item.offset
		counts += 1
		for(var/last = length(totals), last > 1 && (totals[last - 1] / counts[last - 1]) > (totals[last] / counts[last]), last--)
			totals[last - 1] += totals[last]
			counts[last - 1] += counts[last]
			totals.len--
			counts.len--

	var/datum/tech_map_item/last_item = row[length(row)]
	var/furthest = width - 1 - last_item.offset
	var/i = 1
	for(var/block in 1 to length(totals))
		var/block_x = clamp(totals[block] / counts[block], 0, furthest)
		for(var/j in 1 to counts[block])
			var/datum/tech_map_item/item = row[i++]
			item.x = block_x + item.offset

// Works out the horizontal position of every item, using the current order of the rows.
/datum/tech_map_group/proc/spread_rows()
	width = 1
	for(var/list/row in rows)
		var/datum/tech_map_item/previous = null
		for_no_type_check(var/datum/tech_map_item/item, row)
			item.offset = 0
			if(isnotnull(previous)) // Bends are only half as wide as nodes.
				item.offset = previous.offset + ((isnull(item.node) || isnull(previous.node)) ? 0.5 : 1)
			item.x = item.offset
			previous = item
		width = max(width, previous.offset + 1)

	var/row_count = length(rows)
	for(var/pass in 1 to 24)
		var/downwards = pass % 2
		for(var/i in 1 to row_count)
			settle_row(rows[downwards ? i : (row_count + 1 - i)], downwards && pass < 23)

// Swaps neighbouring items wherever that results in fewer crossed lines.
/datum/tech_map_group/proc/remove_crossings()
	for(var/row_index in 1 to length(rows))
		var/list/row = rows[row_index]
		for(var/i in 2 to length(row))
			var/before = count_row_crossings(row_index - 1) + count_row_crossings(row_index)
			swap_items(row, i)
			if(count_row_crossings(row_index - 1) + count_row_crossings(row_index) >= before)
				swap_items(row, i)

// Returns the horizontal position of every item, so that they can be put back without spreading the rows again.
/datum/tech_map_group/proc/get_positions()
	RETURN_TYPE(/list)
	. = list()
	for(var/list/row in rows)
		for_no_type_check(var/datum/tech_map_item/item, row)
			. += item.x

// Puts every item back where it was. The rows must be in the same order as they were for get_positions().
/datum/tech_map_group/proc/restore_positions(list/positions)
	var/i = 1
	for(var/list/row in rows)
		for_no_type_check(var/datum/tech_map_item/item, row)
			item.x = positions[i++]

// Swaps neighbouring items wherever that straightens the lines without crossing any more of them.
// Returns the number of crossed lines.
/datum/tech_map_group/proc/straighten_rows(crossings)
	var/changed = TRUE
	for(var/attempt = 0, changed && attempt < 6, attempt++)
		changed = FALSE
		for(var/list/row in rows)
			for(var/i in 2 to length(row))
				swap_items(row, i)
				var/new_crossings = count_crossings()
				if(new_crossings > crossings)
					swap_items(row, i)
					continue

				var/before = get_slant() // Nothing moves until the rows are spread again.
				var/old_width = width
				var/list/old_positions = get_positions()
				spread_rows()
				if(get_slant() < before - 0.01)
					changed = TRUE
					crossings = new_crossings
					continue
				restore_positions(old_positions)
				width = old_width
				swap_items(row, i)
	return crossings

// Tries several arrangements of the group and keeps the best one.
/datum/tech_map_group/proc/choose_arrangement()
	var/list/starting_rows = copy_rows()
	var/list/best_rows = null
	var/best_crossings = INFINITY
	var/best_slant = INFINITY

	for(var/attempt in 1 to MAP_ATTEMPTS)
		rows = starting_rows
		rows = copy_rows()
		if(attempt > 1)
			for(var/list/row in rows)
				shuffle_row(row)
		update_indexes()

		var/crossings = count_crossings()
		var/list/current_rows = copy_rows()
		for(var/pass in 1 to 4)
			for(var/step in 1 to 3)
				switch(step)
					if(1)
						for(var/i in 2 to length(rows))
							sort_row(rows[i], TRUE)
					if(2)
						for(var/i = length(rows) - 1, i >= 1, i--)
							sort_row(rows[i], FALSE)
					if(3)
						if(!crossings)
							break
						remove_crossings()
				var/new_crossings = count_crossings()
				if(new_crossings <= crossings)
					crossings = new_crossings
					current_rows = copy_rows()

		if(crossings > best_crossings)
			continue
		rows = current_rows
		update_indexes()
		spread_rows()
		crossings = straighten_rows(crossings)
		var/slant = get_slant()
		if(crossings < best_crossings || slant < best_slant - 0.01)
			best_crossings = crossings
			best_slant = slant
			best_rows = copy_rows()

	rows = best_rows
	update_indexes()
	spread_rows()

/*
 * The map of an entire category.
 */
/datum/tech_map
	var/decl/hierarchy/tech_category/category
	var/list/datum/tech_map_group/groups = list()
	var/list/decl/tech_node/single_nodes = list()

	var/alist/node_x = alist()	// The position of every node that's been placed, in columns and rows.
	var/alist/node_y = alist()
	var/list/datum/tech_node_line/lines = list() // Every line that's been placed, also in columns and rows until finish() is called.

/datum/tech_map/New(decl/hierarchy/tech_category/new_category)
	. = ..()
	category = new_category

/datum/tech_map/proc/arrange()
	split_groups()
	place_groups()
	place_single_nodes()
	finish()

// Splits the category into groups of nodes which are linked together.
/datum/tech_map/proc/split_groups()
	var/alist/neighbours = alist()
	for_no_type_check(var/decl/tech_node/node, category.nodes)
		neighbours[node] = list()
	for_no_type_check(var/decl/tech_node/node, category.nodes)
		for(var/parent_path in node.parents)
			var/decl/tech_node/parent = GET_DECL_INSTANCE(parent_path)
			neighbours[node] += parent
			neighbours[parent] += node

	var/list/seen = list()
	for_no_type_check(var/decl/tech_node/node, category.nodes)
		if(node in seen)
			continue
		seen.Add(node)
		var/list/decl/tech_node/members = list(node)
		for(var/i = 1, i <= length(members), i++)
			for_no_type_check(var/decl/tech_node/neighbour, neighbours[members[i]])
				if(!(neighbour in seen))
					seen.Add(neighbour)
					members.Add(neighbour)
		if(length(members) > 1)
			insert_group(new /datum/tech_map_group(members))
		else
			single_nodes.Add(node)

// Keeps the groups sorted by whether they belong on the top row, then by how large they are.
/datum/tech_map/proc/insert_group(datum/tech_map_group/group)
	var/position = 1
	for_no_type_check(var/datum/tech_map_group/other, groups)
		if(other.on_top == group.on_top)
			if(group.width * group.height > other.width * other.height)
				break
		else if(group.on_top)
			break
		position++
	groups.Insert(position, group)

/datum/tech_map/proc/has_starting_nodes()
	for_no_type_check(var/decl/tech_node/node, category.nodes)
		if(node.starts_unlocked)
			return TRUE
	return FALSE

// Places each group into the first space that it fits in.
/datum/tech_map/proc/place_groups()
	var/list/boxes = list()
	var/first_row = has_starting_nodes() ? 1 : 0
	for_no_type_check(var/datum/tech_map_group/group, groups)
		var/furthest_x = group.on_top ? 99 : max(0, MAP_COLUMNS - group.width)
		var/x = 0
		var/y = group.on_top ? 0 : first_row
		while(!is_box_clear(boxes, x, y, group.width, group.height))
			x += 0.5
			if(x > furthest_x + 0.01)
				x = 0
				y += 0.5
		boxes.Add(list(list(x, y, group.width, group.height)))
		place_group(group, x, y)

/datum/tech_map/proc/is_box_clear(list/boxes, x, y, width, height)
	for(var/list/box in boxes)
		if(x < box[1] + box[3] && box[1] < x + width && y < box[2] + box[4] + 0.5 && box[2] < y + height + 0.5)
			return FALSE
	return TRUE

/datum/tech_map/proc/place_group(datum/tech_map_group/group, x, y)
	for(var/list/row in group.rows)
		for_no_type_check(var/datum/tech_map_item/item, row)
			if(isnotnull(item.node))
				node_x[item.node.type] = x + item.x
				node_y[item.node.type] = y + item.row - 1

	for(var/list/path in group.paths)
		var/datum/tech_map_item/parent = path[1]
		var/datum/tech_map_item/child = path[length(path)]
		var/last_x = x + parent.x
		var/last_y = y + parent.row - 1
		for(var/i in 2 to length(path))
			var/datum/tech_map_item/item = path[i]
			// Lines go straight down between the nodes when they pass through a row, until they're below the names.
			for(var/offset in (isnull(item.node) ? list(-0.12, 0.55) : list(0)))
				var/new_x = x + item.x
				var/new_y = y + item.row - 1 + offset
				lines.Add(new /datum/tech_node_line(last_x, last_y, new_x, new_y, parent.node.type, child.node.type))
				last_x = new_x
				last_y = new_y

// Places each node that isn't linked to anything into the first gap that it fits in.
/datum/tech_map/proc/place_single_nodes()
	var/first_row = has_starting_nodes() ? 1 : 0
	for(var/starting in list(TRUE, FALSE))
		for_no_type_check(var/decl/tech_node/node, single_nodes)
			if(node.starts_unlocked != starting)
				continue
			var/x = 0
			var/y = starting ? 0 : first_row
			while(!is_space_clear(x, y))
				x++
				if(!starting && x >= MAP_COLUMNS)
					x = 0
					y++
			node_x[node.type] = x
			node_y[node.type] = y

/datum/tech_map/proc/is_space_clear(x, y)
	for(var/node_type in node_x)
		if(abs(node_x[node_type] - x) < 0.99 && abs(node_y[node_type] - y) < 0.95)
			return FALSE
	for_no_type_check(var/datum/tech_node_line/line, lines)
		for(var/i in 0 to 20)
			if(abs(line.x1 + (i / 20) * (line.x2 - line.x1) - x) < 0.5 && abs(line.y1 + (i / 20) * (line.y2 - line.y1) - y - 0.1) < 0.5)
				return FALSE
	return TRUE

// Returns TRUE if a line ends at its child, instead of at a bend.
/datum/tech_map/proc/ends_at_child(datum/tech_node_line/line)
	return line.x2 == node_x[line.child_path] && line.y2 == node_y[line.child_path]

// Returns TRUE if any line gets too close to a node that it isn't linked to.
/datum/tech_map/proc/has_touching_lines(row_height)
	for_no_type_check(var/datum/tech_node_line/line, lines)
		var/end_offset = ends_at_child(line) ? MAP_NODE_CENTRE_Y : 0
		for(var/node_type in node_x)
			var/x = node_x[node_type]
			var/y = node_y[node_type]
			if((x == line.x1 && y == line.y1) || (x == line.x2 && y == line.y2))
				continue
			if(y < line.y1 - 1 || y > line.y2 + 1) // Nodes in other rows can't be touched.
				continue
			for(var/i in 0 to 50)
				var/progress = i / 50
				if(abs(line.x1 + progress * (line.x2 - line.x1) - x) * MAP_COLUMN_WIDTH >= MAP_NODE_CLEARANCE)
					continue
				if(abs((line.y1 + progress * (line.y2 - line.y1) - y) * row_height - progress * end_offset) < MAP_NODE_CLEARANCE)
					return TRUE
	return FALSE

// Converts everything into pixels and stores it on the category and its nodes.
/datum/tech_map/proc/finish()
	var/row_height = MAP_ROW_HEIGHT
	while(row_height < MAP_MAX_ROW_HEIGHT && has_touching_lines(row_height))
		row_height += 4

	var/right = 0
	var/bottom = 0
	for(var/node_type in node_x)
		right = max(right, node_x[node_type])
		bottom = max(bottom, node_y[node_type])
	var/margin = max(0, (MAP_COLUMNS - 1 - right) / 2) * MAP_COLUMN_WIDTH // Centres narrow maps.

	for_no_type_check(var/decl/tech_node/node, category.nodes)
		node.map_x = round(node_x[node.type] * MAP_COLUMN_WIDTH + margin, 1)
		node.map_y = round(node_y[node.type] * row_height + MAP_PADDING, 1)

	for_no_type_check(var/datum/tech_node_line/line, lines)
		var/end_offset = ends_at_child(line) ? MAP_NODE_CENTRE_Y : 0 // Lines end at the top edge of a node.
		line.x1 = round(line.x1 * MAP_COLUMN_WIDTH + margin + MAP_NODE_CENTRE_X, 1)
		line.y1 = round(line.y1 * row_height + MAP_PADDING + MAP_NODE_CENTRE_Y, 1)
		line.x2 = round(line.x2 * MAP_COLUMN_WIDTH + margin + MAP_NODE_CENTRE_X, 1)
		line.y2 = round(line.y2 * row_height + MAP_PADDING + MAP_NODE_CENTRE_Y - end_offset, 1)

	category.lines = lines
	category.map_width = max(MAP_MIN_WIDTH, round((right + 1) * MAP_COLUMN_WIDTH, 1))
	category.map_height = max(MAP_MIN_HEIGHT, round(bottom * row_height + 100, 1))

#undef MAP_COLUMNS
#undef MAP_COLUMN_WIDTH
#undef MAP_ROW_HEIGHT
#undef MAP_MAX_ROW_HEIGHT
#undef MAP_MIN_WIDTH
#undef MAP_MIN_HEIGHT
#undef MAP_NODE_CENTRE_X
#undef MAP_NODE_CENTRE_Y
#undef MAP_NODE_CLEARANCE
#undef MAP_PADDING
#undef MAP_ATTEMPTS
#undef MAP_SEED