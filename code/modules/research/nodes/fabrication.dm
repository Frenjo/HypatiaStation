// Fabrication
/decl/tech_node/basic_parts
	name = "Basic Parts"
	desc = "Simple components for building and repairing machinery."
	category = /decl/tech_category/fabrication
	icon_type = /datum/design/stock_part/micro_mani::build_path
	starts_unlocked = TRUE
	designs = list(
		/datum/design/design_disk,
		/datum/design/tech_disk,
		/datum/design/stock_part/basic_capacitor,
		/datum/design/stock_part/basic_scanning_module,
		/datum/design/stock_part/micro_mani,
		/datum/design/stock_part/basic_micro_laser,
		/datum/design/stock_part/basic_matter_bin,
		/datum/design/stock_part/console_screen,
		/datum/design/power_cell/basic
	)

/decl/tech_node/research_machines
	name = "Research Machines"
	desc = "The machines that make a research lab."
	category = /decl/tech_category/fabrication
	icon_type = /datum/design/circuit/protolathe::build_path
	parents = list(/decl/tech_node/basic_parts)
	designs = list(
		/datum/design/circuit/destructive_analyser,
		/datum/design/circuit/protolathe,
		/datum/design/circuit/circuit_imprinter,
		/datum/design/circuit/autolathe
	)

/decl/tech_node/advanced_parts
	name = "Advanced Parts"
	desc = "Second generation machine components."
	category = /decl/tech_category/fabrication
	icon_type = /datum/design/stock_part/nano_mani::build_path
	parents = list(/decl/tech_node/basic_parts)
	designs = list(
		/datum/design/stock_part/adv_capacitor,
		/datum/design/stock_part/adv_scanning_module,
		/datum/design/stock_part/nano_mani,
		/datum/design/stock_part/high_micro_laser,
		/datum/design/stock_part/adv_matter_bin
	)

/decl/tech_node/robotics_fabricators
	name = "Robotics Fabricators"
	desc = "Fabricators for exosuits and robots."
	category = /decl/tech_category/fabrication
	parents = list(/decl/tech_node/basic_parts)
	designs = list(
		/datum/design/circuit/mechfab,
		/datum/design/circuit/robofab
	)

/decl/tech_node/research_network
	name = "Research Network"
	desc = "Share research between consoles."
	category = /decl/tech_category/fabrication
	icon_type = /datum/design/circuit/rdserver::build_path
	parents = list(/decl/tech_node/basic_parts)
	designs = list(
		/datum/design/circuit/rdservercontrol,
		/datum/design/circuit/rdserver,
		/datum/design/circuit/rdconsole
	)

/decl/tech_node/super_parts
	name = "Super Parts"
	desc = "Third generation machine components."
	category = /decl/tech_category/fabrication
	icon_type = /datum/design/stock_part/pico_mani::build_path
	parents = list(/decl/tech_node/advanced_parts)
	designs = list(
		/datum/design/stock_part/super_capacitor,
		/datum/design/stock_part/phasic_scanning_module,
		/datum/design/stock_part/pico_mani,
		/datum/design/stock_part/ultra_micro_laser,
		/datum/design/stock_part/super_matter_bin
	)

/decl/tech_node/hyper_parts
	name = "Hyper Parts"
	desc = "The best machine components known to science."
	category = /decl/tech_category/fabrication
	icon_type = /datum/design/stock_part/femto_mani::build_path
	parents = list(/decl/tech_node/super_parts)
	designs = list(
		/datum/design/stock_part/hyper_capacitor,
		/datum/design/stock_part/hyperphasic_scanning_module,
		/datum/design/stock_part/femto_mani,
		/datum/design/stock_part/hyper_ultra_micro_laser,
		/datum/design/stock_part/hyper_matter_bin
	)

/decl/tech_node/subspace_parts
	name = "Subspace Parts"
	desc = "Components for telecommunications machines."
	category = /decl/tech_category/fabrication
	parents = list(/decl/tech_node/basic_parts)
	designs = list(
		/datum/design/stock_part/subspace_ansible,
		/datum/design/stock_part/hyperwave_filter,
		/datum/design/stock_part/subspace_amplifier,
		/datum/design/stock_part/subspace_treatment,
		/datum/design/stock_part/subspace_analyser,
		/datum/design/stock_part/ansible_crystal,
		/datum/design/stock_part/subspace_transmitter
	)