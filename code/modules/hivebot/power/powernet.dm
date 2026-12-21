/*
 * Hivebot Powernets
 *
 * Everything that's joined together by conduit, or by being next to each other. These share the station's powernet code, but aren't
 * connected to any of its cables. Anything with a /datum/component/hivebot_node can be part of one, and they're rebuilt whenever a node
 * is added or removed.
 */
/datum/powernet/hivebot
	made_of_cables = FALSE

	var/list/datum/component/hivebot_node/hivebot_nodes = list()
	var/missing_power = 0 // How many more watts we'd need to run everything, not including refilling power cells.
	var/cell_share = 0 // How much of the power that cells are asking for we can give them, from 0 to 1.
	var/generator_share = 0 // How much of what the generators can make is being used, from 0 to 1.

/datum/powernet/hivebot/Destroy()
	for_no_type_check(var/datum/component/hivebot_node/node, hivebot_nodes)
		node.powernet = null
	hivebot_nodes.Cut()
	return ..()

/datum/powernet/hivebot/reset()
	. = ..()
	update_power()

// Shares out our power. Structures come first, then recovering systems, and then refilling power cells.
/datum/powernet/hivebot/proc/update_power(force = FALSE)
	var/generator_supply = 0
	var/total_demand = 0
	var/cell_demand = 0
	avail = 0
	load = 0
	for_no_type_check(var/datum/component/hivebot_node/node, hivebot_nodes)
		avail += node.supply
		total_demand += node.demand
		cell_demand += node.cell_demand
		if(node.burns_fuel)
			generator_supply += node.supply

	missing_power = max(total_demand - avail, 0)

	var/list/datum/component/hivebot_node/powered_nodes = list()
	for(var/is_low_priority in list(FALSE, TRUE))
		for_no_type_check(var/datum/component/hivebot_node/node, hivebot_nodes)
			if(node.is_low_priority != is_low_priority)
				continue
			if(avail > 0 && node.demand <= avail - load)
				load += node.demand
				powered_nodes[node] = TRUE

	var/cell_power = min(cell_demand, avail - load)
	cell_share = cell_demand ? cell_power / cell_demand : 0
	load += cell_power
	generator_share = generator_supply ? clamp((load - (avail - generator_supply)) / generator_supply, 0, 1) : 0 // Anything free is used first.

	for_no_type_check(var/datum/component/hivebot_node/node, hivebot_nodes)
		node.set_power(!!powered_nodes[node], force)

/*
 * Hivebot Node
 *
 * Subtypes can override on_update() to change how their parent looks, or what it does without any power.
 */
/datum/component/hivebot_node
	var/turf/location = null // Kept separately as our parent has already moved by the time that it's deleted.
	var/datum/powernet/hivebot/powernet = null
	var/directions = 0 // Which sides of us have another node.
	var/drawn_directions = 0 // Which sides of our parent we've drawn conduit on.
	var/has_power = FALSE // Whether we're getting everything that we need to run.

	var/supply = 0 // How many watts our parent makes.
	var/demand = 0 // How many watts our parent needs to run.
	var/cell_demand = 0 // How many more it would use to refill its power cell.
	var/burns_fuel = FALSE
	var/is_low_priority = FALSE

/datum/component/hivebot_node/Destroy()
	disconnect()
	return ..()

// Joins us to everything around our parent.
/datum/component/hivebot_node/proc/connect()
	var/atom/movable/parent = parent_datum
	if(!isturf(parent.loc))
		return
	location = parent.loc
	rebuild_powernet()

/datum/component/hivebot_node/proc/disconnect()
	if(isnull(location))
		return
	var/list/datum/component/hivebot_node/neighbours = get_neighbours()
	var/datum/powernet/hivebot/old_powernet = powernet
	location = null
	leave_powernet()
	for_no_type_check(var/datum/component/hivebot_node/neighbour, neighbours)
		if(neighbour.powernet == old_powernet) // Otherwise it's still joined to one that we've already done.
			neighbour.rebuild_powernet()

// Returns every other node on our turf or next to it, and updates our directions to match.
/datum/component/hivebot_node/proc/get_neighbours()
	RETURN_TYPE(/list/datum/component/hivebot_node)

	var/static/list/search_directions = list(0, NORTH, SOUTH, EAST, WEST)
	. = list()
	directions = 0
	for(var/direction in search_directions)
		var/turf/place = direction ? get_step(location, direction) : location
		for_no_type_check(var/atom/movable/thing, place)
			var/datum/component/hivebot_node/node = thing.get_component(/datum/component/hivebot_node)
			if(isnotnull(node) && node != src && node.location == place)
				. += node
				directions |= direction

// Makes a new powernet out of everything that's connected to us.
/datum/component/hivebot_node/proc/rebuild_powernet()
	var/datum/powernet/hivebot/new_powernet = new /datum/powernet/hivebot()
	join_powernet(new_powernet)
	var/index = 1
	while(index <= length(new_powernet.hivebot_nodes)) // This gets longer as we go.
		var/datum/component/hivebot_node/node = new_powernet.hivebot_nodes[index++]
		for_no_type_check(var/datum/component/hivebot_node/neighbour, node.get_neighbours())
			if(neighbour.powernet != new_powernet)
				neighbour.join_powernet(new_powernet)
	new_powernet.update_power(TRUE)

/datum/component/hivebot_node/proc/join_powernet(datum/powernet/hivebot/new_powernet)
	leave_powernet()
	powernet = new_powernet
	new_powernet.hivebot_nodes.Add(src)

/datum/component/hivebot_node/proc/leave_powernet()
	var/datum/powernet/hivebot/old_powernet = powernet
	powernet = null
	old_powernet?.hivebot_nodes.Remove(src)
	if(isnotnull(old_powernet) && !length(old_powernet.hivebot_nodes))
		qdel(old_powernet)

// Returns TRUE if we're connected to something that's making power, even if there isn't enough for us.
/datum/component/hivebot_node/proc/is_connected()
	return powernet?.avail > 0

/datum/component/hivebot_node/proc/set_power(new_power, force)
	var/had_power = has_power
	has_power = new_power
	if(force || had_power != has_power)
		on_update(had_power)

// Changes how many watts our parent makes. This takes effect straight away.
/datum/component/hivebot_node/proc/set_supply(new_supply)
	if(supply == new_supply)
		return
	supply = new_supply
	powernet?.update_power()

// Called when we gain or lose power, or when what's next to us might have changed.
// By default this draws short pieces of conduit underneath our parent, so that there isn't a gap around it.
/datum/component/hivebot_node/proc/on_update(had_power)
	if(drawn_directions == directions)
		return
	drawn_directions = directions
	var/atom/movable/parent = parent_datum
	parent.underlays.Cut()
	for(var/direction in GLOBL.cardinal)
		if(directions & direction)
			parent.underlays.Add(image('icons/obj/power_cond_hivebot.dmi', "arm-[direction]"))