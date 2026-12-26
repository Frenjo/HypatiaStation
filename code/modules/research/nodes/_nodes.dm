/*
 * Tech Categories
 *
 * The tabs on the R&D console, shown in the order that they're defined here.
 * Each direct child is a department, which is one of the main tabs. It's also the first of its own sub-tabs, followed by all of its children.
 */
/decl/hierarchy/tech_category
	name = "Tech Categories"
	sort_children = FALSE

	var/list/decl/tech_node/nodes = list()		// Every node in this category. This is filled in by initialise_tech_nodes().

	// Everything below is filled in by arrange_map().
	var/list/datum/tech_node_line/lines = list()	// The lines to draw between nodes on the map.
	var/map_width = 0							// The size of the map in pixels.
	var/map_height = 0

// Arranges the map if that hasn't been done yet. This is slow, so it waits until somebody opens the tab instead of being done during startup.
/decl/hierarchy/tech_category/proc/arrange_map()
	if(map_width) // It's already been arranged.
		return
	var/datum/tech_map/map = new /datum/tech_map(src)
	map.arrange()
	qdel(map)

// Returns the department that this is shown under, which is itself if it's one of them.
/decl/hierarchy/tech_category/proc/get_department()
	RETURN_TYPE(/decl/hierarchy/tech_category)

	return isnull(parent?.parent) ? src : parent

/decl/hierarchy/tech_category/command
	name = "Command"

/decl/hierarchy/tech_category/security
	name = "Security"

/decl/hierarchy/tech_category/security/weapons
	name = "Weapons"

/decl/hierarchy/tech_category/engineering
	name = "Engineering"

/decl/hierarchy/tech_category/engineering/power
	name = "Power"

/decl/hierarchy/tech_category/medical
	name = "Medical"

/decl/hierarchy/tech_category/medical/surgery
	name = "Surgery"

/decl/hierarchy/tech_category/medical/chemistry
	name = "Chemistry"

/decl/hierarchy/tech_category/science
	name = "Science"

/decl/hierarchy/tech_category/science/robotics
	name = "Robotics"

/decl/hierarchy/tech_category/science/ai
	name = "AI"

/decl/hierarchy/tech_category/science/exosuits
	name = "Exosuits"

/decl/hierarchy/tech_category/science/exosuit_gear
	name = "Exosuit Gear"

/decl/hierarchy/tech_category/supply
	name = "Supply"

/decl/hierarchy/tech_category/service
	name = "Service"

/decl/hierarchy/tech_category/bluespace
	name = "Bluespace"

/decl/hierarchy/tech_category/covert
	name = "Covert"

// Holds any known designs which aren't in a node, so this only appears if there are some.
/decl/hierarchy/tech_category/other
	name = "Other"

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
	var/decl/hierarchy/tech_category/category	// The typepath of the category that this is shown in.
	var/atom/icon_type					// The typepath of the object to use the icon of. Defaults to whatever the first design builds.
	var/list/parents = list()			// The typepaths of the nodes which must be unlocked before this one. These must be in the same category.
	var/list/designs = list()			// The typepaths of the designs that this unlocks.
	var/starts_unlocked = FALSE			// If TRUE, this is already unlocked when the round starts, no matter which levels it needs.

	var/alist/req_tech = alist()		// The highest level of each tech that's needed by any of the designs. /decl/tech/* = level. This is filled in by initialise_tech_nodes().
	var/map_x = 0						// The position of the top left corner on the category's map in pixels. This is filled in by the category's arrange_map().
	var/map_y = 0

// Works out the node's required levels and icon from its designs.
/decl/tech_node/proc/read_designs()
	for(var/design_type in designs)
		var/datum/design/D = GLOBL.all_designs[design_type]
		if(isnull(icon_type))
			icon_type = D.build_path
		for(var/tech_type, tech_level in D.req_tech)
			req_tech[tech_type] = max(req_tech[tech_type], tech_level)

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
 * Fills in everything about the nodes which is worked out from their designs, then adds them to their categories.
 * This must be called after GLOBL.all_designs has been filled.
 */
/proc/initialise_tech_nodes()
	GET_DECL_INSTANCE(/decl/hierarchy/tech_category) // The categories don't know their parents until this exists.

	var/list/decl/tech_node/all_nodes = GET_DECL_SUBTYPE_INSTANCES(/decl/tech_node)
	check_tech_nodes(all_nodes)

	for_no_type_check(var/decl/tech_node/node, all_nodes)
		node.read_designs()
		var/decl/hierarchy/tech_category/category = GET_DECL_INSTANCE(node.category)
		category.nodes.Add(node)

/*
 * check_tech_nodes()
 *
 * Warns about any mistakes in the nodes, and removes any designs that don't exist or parents that would break the map.
 * Also lets each design know which node it's in.
 */
/proc/check_tech_nodes(list/decl/tech_node/all_nodes)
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
			if(isnotnull(D.tech_node))
				warning("Design [design_type] is in two tech nodes: [D.tech_node.type] and [node.type].")
			else
				D.tech_node = node

		for(var/parent_path in node.parents.Copy())
			var/decl/tech_node/parent = GET_DECL_INSTANCE(parent_path)
			if(parent.category != node.category)
				warning("Tech node [node.type] has a parent in another category: [parent_path].")
				node.parents.Remove(parent_path)
			else if(parent.requires_node(node))
				warning("Tech node [node.type] and its parent [parent_path] require each other.")
				node.parents.Remove(parent_path)
			else if(node.starts_unlocked && !parent.starts_unlocked)
				warning("Tech node [node.type] starts unlocked, but its parent [parent_path] doesn't.")

	for(var/design_type in GLOBL.all_designs)
		var/datum/design/D = GLOBL.all_designs[design_type]
		if(D.hidden || D.is_autolathe_only()) // These are never unlocked by research.
			continue
		if(isnull(D.tech_node))
			warning("Design [design_type] isn't in any tech node.")