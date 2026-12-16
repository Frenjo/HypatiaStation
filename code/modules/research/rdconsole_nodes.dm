/*
 * R&D Console Research Screen
 *
 * Shows a map of the tech nodes, and unlocks them.
 */
// The state of a node. These are also used by the template.
#define NODE_DONE "done"
#define NODE_READY "ready"
#define NODE_LOCKED "locked"

/obj/machinery/computer/rdconsole
	var/research_category = null			// The name of the category of nodes that's currently showing.
	var/decl/tech_node/selected_node = null	// The node that's currently showing next to the map.

// Adds the data for the research screen.
/obj/machinery/computer/rdconsole/proc/add_research_data(alist/data)
	var/decl/tech_category/category = select_node_category(data)
	data["map_width"] = category.map_width
	data["map_height"] = category.map_height

	// Hidden nodes keep their space on the map, so nothing moves when they appear.
	var/list/nodes = list()
	var/list/visible_types = list()
	for_no_type_check(var/decl/tech_node/node, category.nodes)
		if(!files.can_see_node(node))
			continue
		visible_types.Add(node.type)
		nodes += list(alist(
			"id" = "[node.type]",
			"name" = node.name,
			"icon" = get_type_icon_css(node.icon_type),
			"state" = get_node_state(node),
			"selected" = (node == selected_node),
			"x" = node.map_x,
			"y" = node.map_y
		))
	data["nodes"] = nodes

	var/list/lines = list()
	for_no_type_check(var/datum/tech_node_line/line, category.lines)
		if(!(line.parent_path in visible_types) || !(line.child_path in visible_types))
			continue
		lines += list(alist(
			"x1" = line.x1,
			"y1" = line.y1,
			"x2" = line.x2,
			"y2" = line.y2,
			"done" = (line.parent_path in files.unlocked_nodes)
		))
	data["lines"] = lines

	if(selected_node?.type in visible_types)
		data["selected"] = get_node_details(selected_node)

// Adds a tab to the data for every category with any visible nodes in it, and returns the one that's selected.
/obj/machinery/computer/rdconsole/proc/select_node_category(alist/data)
	RETURN_TYPE(/decl/tech_category)

	var/decl/tech_category/first_category = null
	var/list/tabs = list()
	for_no_type_check(var/decl/tech_category/category, GET_DECL_SUBTYPE_INSTANCES(/decl/tech_category))
		var/is_visible = FALSE
		var/ready_count = 0
		for_no_type_check(var/decl/tech_node/node, category.nodes)
			if(files.can_see_node(node))
				is_visible = TRUE
			if(files.can_unlock_node(node))
				ready_count++
		if(!is_visible)
			continue
		tabs += list(alist("name" = category.name, "ready" = ready_count))
		if(isnull(first_category))
			first_category = category
		if(category.name == research_category)
			. = category

	if(isnull(.)) // Either nothing has been selected yet, or it's become hidden.
		. = first_category
		research_category = first_category.name
	data["categories"] = tabs
	data["selected_category"] = research_category

/obj/machinery/computer/rdconsole/proc/get_node_state(decl/tech_node/node)
	if(node.type in files.unlocked_nodes)
		return NODE_DONE
	return files.can_unlock_node(node) ? NODE_READY : NODE_LOCKED

// Returns everything that a node needs and unlocks.
/obj/machinery/computer/rdconsole/proc/get_node_details(decl/tech_node/node)
	var/list/levels = list()
	for_no_type_check(var/decl/tech/tech, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
		var/required_level = node.req_tech[tech.type]
		if(!required_level)
			continue
		levels += list(alist(
			"name" = tech.short_name,
			"current" = files.tech_levels[tech.type],
			"required" = required_level
		))

	var/list/parents = list()
	for_no_type_check(var/decl/tech_node/parent_type, node.parents)
		parents += list(alist("name" = parent_type::name, "met" = (parent_type in files.unlocked_nodes)))

	var/list/designs = list()
	for(var/design_type in node.designs)
		designs += list(get_design_data(GLOBL.all_designs[design_type]))

	return alist(
		"id" = "[node.type]",
		"name" = node.name,
		"desc" = node.desc,
		"icon" = get_type_icon_css(node.icon_type),
		"state" = get_node_state(node),
		"levels" = levels,
		"parents" = parents,
		"designs" = designs
	)

// Returns the node that an action is for, or null if it isn't one that can be seen.
/obj/machinery/computer/rdconsole/proc/get_topic_node(datum/topic_input/topic, key)
	RETURN_TYPE(/decl/tech_node)

	var/node_type = topic.get_path(key)
	for_no_type_check(var/decl/tech_node/node, GET_DECL_SUBTYPE_INSTANCES(/decl/tech_node))
		if(node.type == node_type)
			return files.can_see_node(node) ? node : null
	return null

// Handles the actions on the research screen which anyone can use.
// Returns TRUE if the action was one of them, even if it couldn't be done.
/obj/machinery/computer/rdconsole/proc/handle_research_topic(datum/topic_input/topic)
	if(topic.has("category"))
		research_category = topic.get_str("category") // This is checked by select_node_category().
		return TRUE

	if(topic.has("node"))
		var/decl/tech_node/node = get_topic_node(topic, "node")
		if(isnotnull(node))
			selected_node = node
		return TRUE

	return FALSE

// Unlocks a node, if everything that it needs has been researched.
/obj/machinery/computer/rdconsole/proc/research_node(decl/tech_node/node)
	if(isnull(node) || !files.unlock_node(node))
		return
	notice = "<b>[node.name]</b> researched. [length(node.designs)] design\s unlocked."

#undef NODE_DONE
#undef NODE_READY
#undef NODE_LOCKED