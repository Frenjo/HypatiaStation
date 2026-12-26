// Medical
/decl/tech_node/patient_scanners
	name = "Patient Scanners"
	desc = "Find out what's wrong with someone."
	category = /decl/tech_category/medical
	designs = list(
		/datum/design/medical/health_analyser,
		/datum/design/medical/robot_analyser
	)

/decl/tech_node/chemical_scanners
	name = "Chemical Scanners"
	desc = "Identify what's in a beaker, or a person."
	category = /decl/tech_category/medical
	icon_type = /datum/design/medical/reagent_scanner::build_path
	designs = list(
		/datum/design/medical/mass_spectrometer,
		/datum/design/medical/reagent_scanner
	)

/decl/tech_node/advanced_scanners
	name = "Advanced Scanners"
	desc = "Scanners that also show quantities."
	category = /decl/tech_category/medical
	icon_type = /datum/design/medical/adv_reagent_scanner::build_path
	parents = list(/decl/tech_node/chemical_scanners)
	designs = list(
		/datum/design/medical/adv_mass_spectrometer,
		/datum/design/medical/adv_reagent_scanner
	)

/decl/tech_node/cryostasis_beakers
	name = "Cryostasis Beakers"
	desc = "Stop chemicals from reacting."
	category = /decl/tech_category/medical
	designs = list(
		/datum/design/medical/noreactbeaker
	)

/decl/tech_node/laser_scalpels
	name = "Laser Scalpels"
	desc = "Cleaner cuts, less bleeding."
	category = /decl/tech_category/medical
	designs = list(
		/datum/design/medical/scalpel_laser1
	)

/decl/tech_node/vein_repair
	name = "Vein Repair"
	desc = "Stop internal bleeding."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/medical/fixovein
	)

/decl/tech_node/advanced_scalpels
	name = "Advanced Scalpels"
	desc = "Precise laser scalpels."
	category = /decl/tech_category/medical
	icon_type = /datum/design/medical/scalpel_laser3::build_path
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/medical/scalpel_laser2,
		/datum/design/medical/scalpel_laser3
	)

/decl/tech_node/incision_managers
	name = "Incision Managers"
	desc = "Open a patient in a single step."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/advanced_scalpels)
	designs = list(
		/datum/design/medical/scalpel_manager
	)

/decl/tech_node/mechanical_organs
	name = "Mechanical Organs"
	desc = "Spare organs that nobody had to donate."
	category = /decl/tech_category/medical
	icon_type = /datum/design/robofab/organ/eyes::build_path
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/robofab/organ/heart,
		/datum/design/robofab/organ/lungs,
		/datum/design/robofab/organ/liver,
		/datum/design/robofab/organ/kidneys,
		/datum/design/robofab/organ/eyes
	)

/decl/tech_node/implants
	name = "Implants"
	desc = "Implants for crew safety and loyalty."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/implant/mindshield,
		/datum/design/implant/loyal,
		/datum/design/implant/chem,
		/datum/design/implant/tracking,
		/datum/design/implant/death_alarm,
		/datum/design/implant/implanter
	)

/decl/tech_node/field_medicine
	name = "Field Medicine"
	desc = "Treat patients without a medical bay."
	category = /decl/tech_category/medical
	icon_type = /datum/design/medical/hypospray::build_path
	parents = list(/decl/tech_node/implants)
	designs = list(
		/datum/design/medical/nanopaste,
		/datum/design/medical/hypospray,
		/datum/design/medical/stasis_bag
	)

/decl/tech_node/sad_trombones
	name = "Sad Trombones"
	desc = "Play a sound when someone dies."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/implants)
	designs = list(
		/datum/design/implant/sad_trombone
	)

/decl/tech_node/medical_consoles
	name = "Medical Consoles"
	desc = "Consoles for running a medical bay."
	category = /decl/tech_category/medical
	designs = list(
		/datum/design/circuit/med_data,
		/datum/design/circuit/operating
	)

/decl/tech_node/patient_pods
	name = "Patient Pods"
	desc = "Sleepers and body scanners."
	category = /decl/tech_category/medical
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
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/pandemic,
		/datum/design/circuit/disease_splicer,
		/datum/design/medical/antibody_scanner
	)

/decl/tech_node/patient_monitoring
	name = "Patient Monitoring"
	desc = "Keep an eye on the crew's health."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/crewconsole
	)

/decl/tech_node/genetics
	name = "Genetics"
	desc = "Read and change DNA."
	category = /decl/tech_category/medical
	icon_type = /datum/design/circuit/clonescanner::build_path
	parents = list(/decl/tech_node/medical_consoles)
	designs = list(
		/datum/design/circuit/scan_console,
		/datum/design/circuit/clonescanner
	)

/decl/tech_node/health_huds
	name = "Health HUDs"
	desc = "See the crew's health at a glance."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/patient_monitoring)
	designs = list(
		/datum/design/medical/health_hud
	)

/decl/tech_node/cloning
	name = "Cloning"
	desc = "Death is a temporary setback."
	category = /decl/tech_category/medical
	icon_type = /datum/design/circuit/clonepod::build_path
	parents = list(/decl/tech_node/genetics)
	designs = list(
		/datum/design/circuit/clonecontrol,
		/datum/design/circuit/clonepod
	)

/decl/tech_node/freedom_implants
	name = "Freedom Implants"
	desc = "Break out of handcuffs."
	category = /decl/tech_category/medical
	parents = list(/decl/tech_node/implants)
	designs = list(
		/datum/design/implant/free
	)