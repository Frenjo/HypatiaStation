// Science
/decl/tech_node/research_machines
	name = "Research Machines"
	desc = "The machines that make a research lab."
	category = /decl/hierarchy/tech_category/science
	icon_type = /datum/design/circuit/protolathe::build_path
	parents = list(/decl/tech_node/data_disks)
	designs = list(
		/datum/design/circuit/destructive_analyser,
		/datum/design/circuit/protolathe,
		/datum/design/circuit/circuit_imprinter,
		/datum/design/circuit/autolathe
	)

/decl/tech_node/robotics_fabricators
	name = "Robotics Fabricators"
	desc = "Fabricators for exosuits and robots."
	category = /decl/hierarchy/tech_category/science
	parents = list(/decl/tech_node/data_disks)
	designs = list(
		/datum/design/circuit/mechfab,
		/datum/design/circuit/robofab
	)

/decl/tech_node/research_network
	name = "Research Network"
	desc = "Share research between consoles."
	category = /decl/hierarchy/tech_category/science
	icon_type = /datum/design/circuit/rdserver::build_path
	parents = list(/decl/tech_node/research_machines)
	designs = list(
		/datum/design/circuit/rdservercontrol,
		/datum/design/circuit/rdserver,
		/datum/design/circuit/rdconsole
	)

/decl/tech_node/exosuit_consoles
	name = "Exosuit Consoles"
	desc = "Track and recharge exosuits."
	category = /decl/hierarchy/tech_category/science
	parents = list(/decl/tech_node/robotics_fabricators)
	designs = list(
		/datum/design/circuit/mechacontrol,
		/datum/design/circuit/mechapower,
		/datum/design/circuit/mech_bay_recharge_port,
		/datum/design/circuit/mech_bay_recharge_floor
	)

/decl/tech_node/data_disks
	name = "Data Disks"
	desc = "Carry designs and research between consoles."
	category = /decl/hierarchy/tech_category/science
	starts_unlocked = TRUE
	designs = list(
		/datum/design/design_disk,
		/datum/design/tech_disk
	)

/decl/tech_node/excavation_machines
	name = "Excavation Machines"
	desc = "Date and hold what gets dug up."
	category = /decl/hierarchy/tech_category/science
	parents = list(/decl/tech_node/research_machines)
	designs = list(
		/datum/design/circuit/radiocarbon_spectrometer,
		/datum/design/circuit/suspension_generator
	)

/decl/tech_node/anomaly_machines
	name = "Anomaly Machines"
	desc = "Find out what alien artifacts do."
	category = /decl/hierarchy/tech_category/science
	parents = list(/decl/tech_node/excavation_machines)
	designs = list(
		/datum/design/circuit/anomaly_analyser,
		/datum/design/circuit/anomaly_scanner_pad,
		/datum/design/circuit/particle_harvester
	)