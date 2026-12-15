// Engineering
/decl/tech_node/atmospherics_consoles
	name = "Atmospherics Consoles"
	desc = "Monitor the station's air."
	category = /decl/tech_category/engineering
	icon_type = /datum/design/circuit/air_management::build_path
	designs = list(
		/datum/design/circuit/atmosalerts,
		/datum/design/circuit/air_management
	)

/decl/tech_node/light_replacers
	name = "Light Replacers"
	desc = "For the janitor who has everything."
	category = /decl/tech_category/engineering
	designs = list(
		/datum/design/light_replacer
	)

/decl/tech_node/telecoms
	name = "Telecoms"
	desc = "Machines for the station's radio network."
	category = /decl/tech_category/engineering
	icon_type = /datum/design/circuit/telecoms_hub::build_path
	parents = list(/decl/tech_node/subspace_parts)
	designs = list(
		/datum/design/circuit/telecoms_bus,
		/datum/design/circuit/telecoms_hub,
		/datum/design/circuit/telecoms_processor,
		/datum/design/circuit/telecoms_server
	)

/decl/tech_node/subspace_machines
	name = "Subspace Machines"
	desc = "Sends and receives radio through subspace."
	category = /decl/tech_category/engineering
	parents = list(/decl/tech_node/subspace_parts)
	designs = list(
		/datum/design/circuit/subspace_receiver,
		/datum/design/circuit/telecoms_relay,
		/datum/design/circuit/subspace_broadcaster
	)

/decl/tech_node/subspace_parts
	name = "Subspace Parts"
	desc = "Components for telecommunications machines."
	category = /decl/tech_category/engineering
	designs = list(
		/datum/design/stock_part/subspace_ansible,
		/datum/design/stock_part/hyperwave_filter,
		/datum/design/stock_part/subspace_amplifier,
		/datum/design/stock_part/subspace_treatment,
		/datum/design/stock_part/subspace_analyser,
		/datum/design/stock_part/ansible_crystal,
		/datum/design/stock_part/subspace_transmitter
	)

/decl/tech_node/mining_tools
	name = "Mining Tools"
	desc = "Faster ways to dig."
	category = /decl/tech_category/engineering
	icon_type = /datum/design/mining/drill::build_path
	designs = list(
		/datum/design/mining/jackhammer,
		/datum/design/mining/drill
	)

/decl/tech_node/meson_scanners
	name = "Meson Scanners"
	desc = "See terrain through walls."
	category = /decl/tech_category/engineering
	designs = list(
		/datum/design/mining/mesons
	)

/decl/tech_node/plasma_cutters
	name = "Plasma Cutters"
	desc = "Cut rock with plasma."
	category = /decl/tech_category/engineering
	parents = list(/decl/tech_node/mining_tools)
	designs = list(
		/datum/design/mining/plasmacutter
	)

/decl/tech_node/experimental_tools
	name = "Experimental Tools"
	desc = "A welding torch that makes its own fuel."
	category = /decl/tech_category/engineering
	parents = list(/decl/tech_node/plasma_cutters)
	designs = list(
		/datum/design/experimental_welder
	)

/decl/tech_node/diamond_tools
	name = "Diamond Tools"
	desc = "Cuts through anything on the asteroid."
	category = /decl/tech_category/engineering
	icon_type = /datum/design/mining/drill_diamond::build_path
	parents = list(/decl/tech_node/mining_tools)
	designs = list(
		/datum/design/mining/pick_diamond,
		/datum/design/mining/drill_diamond
	)