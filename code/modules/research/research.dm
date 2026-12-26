/*
 * Research Datum
 *
 * Holds everything that a single console, server or fabricator has researched.
 * Each holder has its own copy, data is only shared between them by syncing or with disks.
 *
 * Techs and designs themselves are shared by the entire game, so they must never be modified.
 * Anything that changes during a round is stored here instead, indexed by the typepath of the tech or design.
 */
/datum/research
	var/alist/tech_levels = alist()					// The level of every tech. /decl/tech/* = level
	var/list/unlocked_nodes = list()				// The typepath of every node that has been unlocked.
	var/list/known_designs = list()					// Every available design, these come from unlocked nodes and design disks. /datum/design/* = design
	var/alist/reliability_mods = alist()			// Reliability improvements made to designs. /datum/design/* = modifier

	var/show_hidden_designs = FALSE // If true, displays designs marked as hidden.

/datum/research/New()
	. = ..()
	for_no_type_check(var/decl/tech/T, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
		tech_levels[T.type] = T.starting_level
	for_no_type_check(var/decl/tech_node/node, GET_DECL_SUBTYPE_INSTANCES(/decl/tech_node))
		if(node.starts_unlocked)
			unlocked_nodes.Add(node.type)
	refresh_research()

// Returns TRUE if every tech is at or above the provided level. /decl/tech/* = level
/datum/research/proc/has_levels(alist/required_levels)
	for(var/tech_type, tech_level in required_levels)
		if(tech_levels[tech_type] < tech_level)
			return FALSE
	return TRUE

// Adds the designs from every unlocked node to the known designs, along with any hidden ones.
/datum/research/proc/refresh_research()
	for(var/node_type in unlocked_nodes)
		add_node_designs(GET_DECL_INSTANCE(node_type))
	add_hidden_designs()

/datum/research/proc/add_node_designs(decl/tech_node/node)
	for(var/design_type in node.designs)
		known_designs[design_type] = GLOBL.all_designs[design_type]

// Adds any hidden designs that are available. These aren't in a node, so they only need their levels.
// This has to be called whenever a tech level is raised.
/datum/research/proc/add_hidden_designs()
	if(!show_hidden_designs)
		return
	for(var/design_type in GLOBL.all_designs)
		var/datum/design/D = GLOBL.all_designs[design_type]
		if(D.hidden && !D.is_autolathe_only() && has_levels(D.req_tech))
			known_designs[design_type] = D

// Returns TRUE if the node should be shown. Nodes which need a secret tech are left out until it's been researched.
/datum/research/proc/can_see_node(decl/tech_node/node)
	if(node.type in unlocked_nodes)
		return TRUE
	for(var/tech_type in node.req_tech)
		if(!tech_levels[tech_type])
			return FALSE
	return TRUE

// Returns TRUE if the node is still locked, and everything that it needs has been researched.
/datum/research/proc/can_unlock_node(decl/tech_node/node)
	if((node.type in unlocked_nodes) || !has_levels(node.req_tech))
		return FALSE
	for(var/parent_type in node.parents)
		if(!(parent_type in unlocked_nodes))
			return FALSE
	return TRUE

// Unlocks a node and all of its designs.
// Returns FALSE if it can't be unlocked yet.
/datum/research/proc/unlock_node(decl/tech_node/node)
	if(!can_unlock_node(node))
		return FALSE
	unlocked_nodes.Add(node.type)
	add_node_designs(node)
	return TRUE

// Locks a node and forgets all of its designs. This also locks every node that needs it.
// Nodes which start the round unlocked always stay that way.
/datum/research/proc/lock_node(decl/tech_node/node)
	if(node.starts_unlocked || !(node.type in unlocked_nodes))
		return
	unlocked_nodes.Remove(node.type)
	known_designs.Remove(node.designs)
	var/decl/hierarchy/tech_category/category = GET_DECL_INSTANCE(node.category)
	for_no_type_check(var/decl/tech_node/child, category.nodes)
		if(node.type in child.parents)
			lock_node(child)

// Returns the number of nodes which can be unlocked right now.
/datum/research/proc/count_ready_nodes()
	. = 0
	for_no_type_check(var/decl/tech_node/node, GET_DECL_SUBTYPE_INSTANCES(/decl/tech_node))
		if(can_unlock_node(node))
			.++

// Raises a tech to the provided level, does nothing if it's already that high.
/datum/research/proc/add_tech(tech_type, level)
	tech_levels[tech_type] = max(tech_levels[tech_type], level)

// Adds a design, keeping whichever reliability modifier is better.
/datum/research/proc/add_design(datum/design/D, reliability_mod = 0)
	known_designs[D.type] = D
	if(reliability_mod > reliability_mods[D.type])
		reliability_mods[D.type] = reliability_mod

// Returns a known design from its typepath, or null if it isn't known.
// If a DESIGN_TYPE_* flag is provided, then this also returns null for designs which can't be built that way.
/datum/research/proc/get_design(design_type, build_type = null)
	RETURN_TYPE(/datum/design)

	var/datum/design/D = known_designs[design_type]
	if(isnotnull(build_type) && !(D?.build_type & build_type))
		return null
	return D

// Returns the known designs as an associative list of category names to lists of designs.
// If a DESIGN_TYPE_* flag is provided, then this only includes designs which can be built that way.
/datum/research/proc/get_designs_by_category(build_type = null)
	RETURN_TYPE(/list)

	. = list()
	for(var/design_type in known_designs)
		var/datum/design/D = get_design(design_type, build_type)
		for(var/category in D?.categories)
			if(isnull(.[category]))
				.[category] = list()
			.[category] += D

// Forgets a design and any improvements made to it. It's added back without them if its node is still unlocked.
/datum/research/proc/reset_design(design_type)
	known_designs.Remove(design_type)
	reliability_mods.Remove(design_type)
	refresh_research()

// Forgets every design which didn't come from a node.
/datum/research/proc/reset_all_designs()
	known_designs.Cut()
	refresh_research()

// Adds everything that the other holder knows to this one.
/datum/research/proc/copy_from(datum/research/other)
	for(var/tech_type, tech_level in other.tech_levels)
		add_tech(tech_type, tech_level)
	unlocked_nodes |= other.unlocked_nodes
	for(var/design_type, design in other.known_designs)
		add_design(design, other.reliability_mods[design_type]) // This includes the designs from their nodes.
	add_hidden_designs()

// Returns the level that a tech would have after analysing an item which has the provided level in it.
/datum/research/proc/get_improved_level(tech_type, level)
	var/current_level = tech_levels[tech_type]
	if(current_level > level)
		return current_level
	return max(current_level + 1, level - 1)

// Improves a tech by analysing an item which has the provided level in it.
// Returns TRUE if its level was raised.
/datum/research/proc/update_tech(tech_type, level)
	var/new_level = get_improved_level(tech_type, level)
	if(new_level == tech_levels[tech_type])
		return FALSE
	tech_levels[tech_type] = new_level
	return TRUE

// Improves the reliability of the design which builds the provided path.
/datum/research/proc/update_design(path)
	for(var/design_type in known_designs)
		var/datum/design/D = known_designs[design_type]
		if(D.build_path == path)
			reliability_mods[design_type] += rand(1, 2)
			break

// Returns the reliability of a design, based on its improvements and the levels of the techs it needs.
/datum/research/proc/get_design_reliability(datum/design/D)
	. = D.reliability_base + reliability_mods[D.type]
	for(var/tech_type in D.req_tech)
		. += tech_levels[tech_type]
	return clamp(., D.reliability_base, 100)

// Autolathes don't use tech nodes, so they know all of their designs from the start.
/datum/research/autolathe/refresh_research()
	known_designs.Cut() // The hidden ones are forgotten if they're no longer shown.
	for(var/design_type in GLOBL.all_designs)
		var/datum/design/D = GLOBL.all_designs[design_type]
		if((D.build_type & DESIGN_TYPE_AUTOLATHE) && (!D.hidden || show_hidden_designs))
			known_designs[design_type] = D

/*
 * Technology Declarations
 *
 * Includes all the various technologies and what they make.
 */
// Base technology decl.
/decl/tech
	var/name = "name"			// Name of the technology.
	var/short_name = "name"		// Shorter version of the name, used in lists of levels.
	var/desc = "description"	// General description of what it does and what it makes.
	var/starting_level = 1		// The level that this starts the round at. Level 0 = Secret tech.

// Standard Techs
/decl/tech/materials
	name = "Materials Research"
	short_name = "Materials"
	desc = "Development of new and improved materials."

/decl/tech/magnets
	name = "Electromagnetic Spectrum Research"
	short_name = "Magnets"
	desc = "Research into the electromagnetic spectrum. No clue how they actually work, though."

/decl/tech/biotech
	name = "Biological Technology"
	short_name = "Biotech"
	desc = "Research into the deeper mysteries of life and organic substances."

/decl/tech/combat
	name = "Combat Systems Research"
	short_name = "Combat"
	desc = "The development of offensive and defensive systems."

/decl/tech/engineering
	name = "Engineering Research"
	short_name = "Engineering"
	desc = "Development of new and improved engineering parts and technologies."

/decl/tech/power_storage
	name = "Power Manipulation Technology"
	short_name = "Power"
	desc = "The various technologies behind the storage and generation of electicity."

/decl/tech/programming
	name = "Data Theory Research"
	short_name = "Programming"
	desc = "The development of new computer, artificial intelligence and data storage systems."

/decl/tech/plasma
	name = "Plasma Research"
	short_name = "Plasma"
	desc = "Research into the mysterious substance colloqually known as 'plasma'."

/decl/tech/bluespace
	name = "'Bluespace' Research"
	short_name = "Bluespace"
	desc = "Research into the sub-reality known as 'bluespace'."

// Secret Techs
/decl/tech/syndicate
	name = "Illegal Technologies Research"
	short_name = "Illegal"
	desc = "The study of technologies that violate standard NanoTrasen regulations."
	starting_level = 0

// Added this, hopefully it's fixed. -Frenjo
/decl/tech/arcane
	name = "Arcane Research"
	short_name = "Arcane"
	desc = "Research into the occult and arcane fields for use in practical science."
	starting_level = 0

// Debug item for easily maxing out all tech levels.
/obj/item/disk/research_debug
	name = "debug research disk"
	icon = 'icons/obj/cloning.dmi'
	icon_state = "datadisk0"

/obj/item/disk/research_debug/initialise()
	. = ..()
	origin_tech = alist()
	for(var/tech_type in subtypesof(/decl/tech))
		origin_tech[tech_type] = 21