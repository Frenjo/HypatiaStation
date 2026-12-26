// Medical
/decl/tech_node/patient_scanners
	name = "Patient Scanners"
	desc = "Find out what's wrong with someone."
	category = /decl/hierarchy/tech_category/medical
	designs = list(
		/datum/design/medical/health_analyser
	)

/decl/tech_node/field_medicine
	name = "Field Medicine"
	desc = "Treat patients without a medical bay."
	category = /decl/hierarchy/tech_category/medical
	icon_type = /datum/design/medical/hypospray::build_path
	parents = list(/decl/tech_node/patient_pods)
	designs = list(
		/datum/design/medical/nanopaste,
		/datum/design/medical/hypospray,
		/datum/design/medical/stasis_bag
	)

/decl/tech_node/medical_consoles
	name = "Medical Consoles"
	desc = "Consoles for running a medical bay."
	category = /decl/hierarchy/tech_category/medical
	designs = list(
		/datum/design/circuit/med_data,
		/datum/design/circuit/operating
	)

/decl/tech_node/patient_pods
	name = "Patient Pods"
	desc = "Sleepers and body scanners."
	category = /decl/hierarchy/tech_category/medical
	parents = list(/decl/tech_node/patient_scanners, /decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/sleeper,
		/datum/design/circuit/sleep_console,
		/datum/design/circuit/body_scanner,
		/datum/design/circuit/body_scanconsole
	)

/decl/tech_node/virology
	name = "Virology"
	desc = "Study and cure diseases."
	category = /decl/hierarchy/tech_category/medical
	parents = list(/decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/pandemic,
		/datum/design/circuit/disease_splicer,
		/datum/design/medical/antibody_scanner
	)

/decl/tech_node/patient_monitoring
	name = "Patient Monitoring"
	desc = "Keep an eye on the crew's health."
	category = /decl/hierarchy/tech_category/medical
	parents = list(/decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/crewconsole
	)

/decl/tech_node/genetics
	name = "Genetics"
	desc = "Read and change DNA."
	category = /decl/hierarchy/tech_category/medical
	icon_type = /datum/design/circuit/clonescanner::build_path
	parents = list(/decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/scan_console,
		/datum/design/circuit/clonescanner
	)

/decl/tech_node/health_huds
	name = "Health HUDs"
	desc = "See the crew's health at a glance."
	category = /decl/hierarchy/tech_category/medical
	parents = list(/decl/tech_node/patient_monitoring)
	designs = list(
		/datum/design/medical/health_hud
	)

/decl/tech_node/cloning
	name = "Cloning"
	desc = "Death is a temporary setback."
	category = /decl/hierarchy/tech_category/medical
	icon_type = /datum/design/circuit/clonepod::build_path
	parents = list(/decl/tech_node/genetics)
	designs = list(
		/datum/design/circuit/clonecontrol,
		/datum/design/circuit/clonepod
	)

/decl/tech_node/cryo_cells
	name = "Cryo Cells"
	desc = "Heal patients by freezing them."
	category = /decl/hierarchy/tech_category/medical
	parents = list(/decl/tech_node/patient_pods)
	designs = list(
		/datum/design/circuit/cryo_cell
	)

/decl/tech_node/disease_machines
	name = "Disease Machines"
	desc = "Grow and catalogue diseases."
	category = /decl/hierarchy/tech_category/medical
	parents = list(/decl/tech_node/virology)
	designs = list(
		/datum/design/circuit/disease_incubator,
		/datum/design/circuit/disease_analyser
	)