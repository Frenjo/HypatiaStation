/*
 * Hive Power Grid
 *
 * Everything that's joined together by conduit, or by being next to each other. This is separate from the station's powernets.
 * Anything with a /datum/component/hive_node can be part of one, and grids are rebuilt whenever a node is added or removed.
 */
/datum/hive_grid
	var/list/datum/component/hive_node/nodes = list()
	var/charge_multiplier = 1 // How quickly structures recharge their power cells.

// Checks whether anything's supplying us, and tells our nodes if that's changed.
/datum/hive_grid/proc/update_power(force = FALSE)
	var/has_power = FALSE
	charge_multiplier = 1
	for_no_type_check(var/datum/component/hive_node/node, nodes)
		if(node.is_supplying)
			has_power = TRUE
			charge_multiplier = max(charge_multiplier, node.charge_multiplier)
	for_no_type_check(var/datum/component/hive_node/node, nodes)
		node.set_power(has_power, force)

/*
 * Hive Node
 *
 * Subtypes can override on_update() to change how their parent looks, or what it does without any power.
 */
/datum/component/hive_node
	var/turf/location = null // Kept separately as our parent has already moved by the time that it's deleted.
	var/datum/hive_grid/grid = null
	var/directions = 0 // Which sides of us have another node.
	var/drawn_directions = 0 // Which sides of our parent we've drawn conduit on.
	var/has_power = FALSE

	var/is_supplying = FALSE // Whether our parent is powering the grid.
	var/charge_multiplier = 1

/datum/component/hive_node/Destroy()
	disconnect()
	return ..()

// Joins us to everything around our parent.
/datum/component/hive_node/proc/connect()
	var/atom/movable/parent = parent_datum
	if(!isturf(parent.loc))
		return
	location = parent.loc
	rebuild_grid()

/datum/component/hive_node/proc/disconnect()
	if(isnull(location))
		return
	var/list/datum/component/hive_node/neighbours = get_neighbours()
	var/datum/hive_grid/old_grid = grid
	location = null
	grid = null
	old_grid.nodes.Remove(src)
	for_no_type_check(var/datum/component/hive_node/neighbour, neighbours)
		if(neighbour.grid == old_grid) // Otherwise it's still joined to one that we've already done.
			neighbour.rebuild_grid()

// Returns every other node on our turf or next to it, and updates our directions to match.
/datum/component/hive_node/proc/get_neighbours()
	RETURN_TYPE(/list/datum/component/hive_node)

	var/static/list/search_directions = list(0, NORTH, SOUTH, EAST, WEST)
	. = list()
	directions = 0
	for(var/direction in search_directions)
		var/turf/place = direction ? get_step(location, direction) : location
		for_no_type_check(var/atom/movable/thing, place)
			var/datum/component/hive_node/node = thing.get_component(/datum/component/hive_node)
			if(isnotnull(node) && node != src && node.location == place)
				. += node
				directions |= direction

// Makes a new grid out of everything that's connected to us.
/datum/component/hive_node/proc/rebuild_grid()
	var/datum/hive_grid/new_grid = new /datum/hive_grid()
	join_grid(new_grid)
	var/index = 1
	while(index <= length(new_grid.nodes)) // This gets longer as we go.
		var/datum/component/hive_node/node = new_grid.nodes[index++]
		for_no_type_check(var/datum/component/hive_node/neighbour, node.get_neighbours())
			if(neighbour.grid != new_grid)
				neighbour.join_grid(new_grid)
	new_grid.update_power(TRUE)

/datum/component/hive_node/proc/join_grid(datum/hive_grid/new_grid)
	grid?.nodes.Remove(src)
	grid = new_grid
	new_grid.nodes.Add(src)

/datum/component/hive_node/proc/set_power(new_power, force)
	var/had_power = has_power
	has_power = new_power
	if(force || had_power != has_power)
		on_update(had_power)

// Called when we gain or lose power, or when what's next to us might have changed.
// By default this draws short pieces of conduit underneath our parent, so that there isn't a gap around it.
/datum/component/hive_node/proc/on_update(had_power)
	if(drawn_directions == directions)
		return
	drawn_directions = directions
	var/atom/movable/parent = parent_datum
	parent.underlays.Cut()
	for(var/direction in GLOBL.cardinal)
		if(directions & direction)
			parent.underlays.Add(image('icons/obj/power_cond_hive.dmi', "arm-[direction]"))

// Changes whether our parent is powering the grid, and how quickly it recharges power cells.
/datum/component/hive_node/proc/set_supplying(new_supplying, new_multiplier = 1)
	if(is_supplying == new_supplying && charge_multiplier == new_multiplier)
		return
	is_supplying = new_supplying
	charge_multiplier = new_multiplier
	grid?.update_power()