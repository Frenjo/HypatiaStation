// Supply
/decl/tech_node/supply_consoles
	name = "Supply Consoles"
	desc = "Order supplies and call the shuttle."
	category = /decl/hierarchy/tech_category/supply
	icon_type = /datum/design/circuit/supplycomp::build_path
	designs = list(
		/datum/design/circuit/ordercomp,
		/datum/design/circuit/supplycomp
	)

/decl/tech_node/shuttle_consoles
	name = "Shuttle Consoles"
	desc = "Fly the station's shuttles."
	category = /decl/hierarchy/tech_category/supply
	parents = list(/decl/tech_node/supply_consoles)
	designs = list(
		/datum/design/circuit/mining_shuttle,
		/datum/design/circuit/engineering_shuttle,
		/datum/design/circuit/research_shuttle,
		/datum/design/circuit/prison_shuttle
	)

/decl/tech_node/mining_tools
	name = "Mining Tools"
	desc = "Faster ways to dig."
	category = /decl/hierarchy/tech_category/supply
	icon_type = /datum/design/mining/drill::build_path
	designs = list(
		/datum/design/mining/jackhammer,
		/datum/design/mining/drill
	)

/decl/tech_node/plasma_cutters
	name = "Plasma Cutters"
	desc = "Cut rock with plasma."
	category = /decl/hierarchy/tech_category/supply
	parents = list(/decl/tech_node/mining_tools)
	designs = list(
		/datum/design/mining/plasmacutter
	)

/decl/tech_node/diamond_tools
	name = "Diamond Tools"
	desc = "Cuts through anything on the asteroid."
	category = /decl/hierarchy/tech_category/supply
	icon_type = /datum/design/mining/drill_diamond::build_path
	parents = list(/decl/tech_node/mining_tools)
	designs = list(
		/datum/design/mining/pick_diamond,
		/datum/design/mining/drill_diamond
	)

/decl/tech_node/ore_processing
	name = "Ore Processing"
	desc = "Turn ore into something useful."
	category = /decl/hierarchy/tech_category/supply
	designs = list(
		/datum/design/circuit/unloading_machine,
		/datum/design/circuit/ore_furnace,
		/datum/design/circuit/ore_furnace_console,
		/datum/design/circuit/stacking_machine,
		/datum/design/circuit/stacking_machine_console,
		/datum/design/circuit/coin_press
	)