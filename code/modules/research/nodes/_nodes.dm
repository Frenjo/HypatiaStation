/*
 * Tech Categories
 *
 * Each of these is a tab on the research map, shown in the order that they're defined here.
 */
/decl/tech_category
	var/name

	// Everything below is filled in by initialise_tech_nodes().
	var/list/decl/tech_node/nodes = list()		// Every node in this category.
	var/list/datum/tech_node_line/lines = list()	// The lines to draw between nodes on the map.
	var/map_width = 0							// The size of the map in pixels.
	var/map_height = 0

/decl/tech_category/fabrication
	name = "Fabrication"

/decl/tech_category/power
	name = "Power"

/decl/tech_category/engineering
	name = "Engineering"

/decl/tech_category/exosuits
	name = "Exosuits"

/decl/tech_category/exosuit_gear
	name = "Exosuit Gear"

/decl/tech_category/robotics
	name = "Robotics"

/decl/tech_category/medical
	name = "Medical"

/decl/tech_category/weapons
	name = "Weapons"

/decl/tech_category/computers
	name = "Computers"

/decl/tech_category/bluespace
	name = "Bluespace"

/decl/tech_category/covert
	name = "Covert"

/*
 * Tech Nodes
 *
 * A group of related designs which are unlocked together.
 * A node can be unlocked once all of its parents have been, and every tech that its designs need is at a high enough level.
 * These are shared by the entire game, so they must never be modified after initialisation.
 */
/decl/tech_node
	var/name
	var/desc
	var/decl/tech_category/category		// The typepath of the category that this is shown in.
	var/atom/icon_type					// The typepath of the object to use the icon of. Defaults to whatever the first design builds.
	var/list/parents = list()			// The typepaths of the nodes which must be unlocked before this one. These must be in the same category.
	var/list/designs = list()			// The typepaths of the designs that this unlocks.

	// Everything below is filled in by initialise_tech_nodes().
	var/alist/req_tech = alist()		// The highest level of each tech that's needed by any of the designs. /decl/tech/* = level
	var/starts_unlocked = FALSE			// If TRUE, this is already unlocked when the round starts, as it only needs the levels that techs start at.
	var/map_x = 0						// The position of the top left corner on the category's map in pixels.
	var/map_y = 0

// Works out the node's required levels and icon from its designs.
/decl/tech_node/proc/read_designs()
	for(var/design_type in designs)
		var/datum/design/D = GLOBL.all_designs[design_type]
		if(isnull(icon_type))
			icon_type = D.build_path
		for(var/tech_type, tech_level in D.req_tech)
			req_tech[tech_type] = max(req_tech[tech_type], tech_level)

// Returns TRUE if the node's levels, and those of every node before it, are met at the start of the round.
/decl/tech_node/proc/check_starts_unlocked()
	for_no_type_check_assoc(var/decl/tech/tech_type, tech_level, req_tech)
		if(tech_type::starting_level < tech_level)
			return FALSE
	for(var/parent_path in parents)
		var/decl/tech_node/parent = GET_DECL_INSTANCE(parent_path)
		if(!parent.check_starts_unlocked())
			return FALSE
	return TRUE

// Returns TRUE if the provided node is this one, or has to be unlocked at any point before it.
/decl/tech_node/proc/requires_node(decl/tech_node/other, list/checked = list())
	if(src == other)
		return TRUE
	if(src in checked)
		return FALSE
	checked.Add(src)
	for(var/parent_path in parents)
		var/decl/tech_node/parent = GET_DECL_INSTANCE(parent_path)
		if(parent.requires_node(other, checked))
			return TRUE
	return FALSE

/*
 * initialise_tech_nodes()
 *
 * Fills in everything about the nodes which is worked out from their designs, then arranges each category's map.
 * This must be called after GLOBL.all_designs has been filled.
 */
/proc/initialise_tech_nodes()
	var/list/decl/tech_node/all_nodes = GET_DECL_SUBTYPE_INSTANCES(/decl/tech_node)
	check_tech_nodes(all_nodes)

	for_no_type_check(var/decl/tech_node/node, all_nodes)
		node.read_designs()
		var/decl/tech_category/category = GET_DECL_INSTANCE(node.category)
		category.nodes.Add(node)
	for_no_type_check(var/decl/tech_node/node, all_nodes)
		node.starts_unlocked = node.check_starts_unlocked()

	for_no_type_check(var/decl/tech_category/category, GET_DECL_SUBTYPE_INSTANCES(/decl/tech_category))
		if(!length(category.nodes))
			continue
		var/datum/tech_map/map = new /datum/tech_map(category)
		map.arrange()
		qdel(map)

/*
 * check_tech_nodes()
 *
 * Warns about any mistakes in the nodes, and removes any designs that don't exist or parents that would break the map.
 */
/proc/check_tech_nodes(list/decl/tech_node/all_nodes)
	var/alist/design_nodes = alist() // The node that each design is in.
	for_no_type_check(var/decl/tech_node/node, all_nodes)
		if(!length(node.designs))
			warning("Tech node [node.type] has no designs.")
		for(var/design_type in node.designs)
			var/datum/design/D = GLOBL.all_designs[design_type]
			if(isnull(D))
				warning("Tech node [node.type] has an invalid design: [design_type].")
				node.designs.Remove(design_type)
				continue
			if(D.hidden)
				warning("Tech node [node.type] has a hidden design, which would be unlocked without an emag: [design_type].")
			if(isnotnull(design_nodes[design_type]))
				warning("Design [design_type] is in two tech nodes: [design_nodes[design_type]] and [node.type].")
			else
				design_nodes[design_type] = node.type

		for(var/parent_path in node.parents.Copy())
			var/decl/tech_node/parent = GET_DECL_INSTANCE(parent_path)
			if(parent.category != node.category)
				warning("Tech node [node.type] has a parent in another category: [parent_path].")
				node.parents.Remove(parent_path)
			else if(parent.requires_node(node))
				warning("Tech node [node.type] and its parent [parent_path] require each other.")
				node.parents.Remove(parent_path)

	for(var/design_type in GLOBL.all_designs)
		var/datum/design/D = GLOBL.all_designs[design_type]
		if(D.hidden || D.is_autolathe_only()) // These are never unlocked by research.
			continue
		if(isnull(design_nodes[design_type]))
			warning("Design [design_type] isn't in any tech node.")