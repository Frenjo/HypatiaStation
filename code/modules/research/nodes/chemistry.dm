// Chemistry
/decl/tech_node/chemical_scanners
	name = "Chemical Scanners"
	desc = "Identify what's in a beaker, or a person."
	category = /decl/hierarchy/tech_category/medical/chemistry
	icon_type = /datum/design/medical/reagent_scanner::build_path
	designs = list(
		/datum/design/medical/mass_spectrometer,
		/datum/design/medical/reagent_scanner
	)

/decl/tech_node/advanced_scanners
	name = "Advanced Scanners"
	desc = "Scanners that also show quantities."
	category = /decl/hierarchy/tech_category/medical/chemistry
	icon_type = /datum/design/medical/adv_reagent_scanner::build_path
	parents = list(/decl/tech_node/chemical_scanners)
	designs = list(
		/datum/design/medical/adv_mass_spectrometer,
		/datum/design/medical/adv_reagent_scanner
	)

/decl/tech_node/cryostasis_beakers
	name = "Cryostasis Beakers"
	desc = "Stop chemicals from reacting."
	category = /decl/hierarchy/tech_category/medical/chemistry
	designs = list(
		/datum/design/medical/noreactbeaker
	)

/decl/tech_node/chemical_sprayers
	name = "Chemical Sprayers"
	desc = "Spray a lot of chemicals at once."
	category = /decl/hierarchy/tech_category/medical/chemistry
	designs = list(
		/datum/design/weapon/chemsprayer
	)

/decl/tech_node/rapid_syringe_guns
	name = "Rapid Syringe Guns"
	desc = "Fire several syringes quickly."
	category = /decl/hierarchy/tech_category/medical/chemistry
	parents = list(/decl/tech_node/chemical_sprayers)
	designs = list(
		/datum/design/weapon/rapidsyringe
	)

/decl/tech_node/chemistry_machines
	name = "Chemistry Machines"
	desc = "Mix chemicals, and make pills out of them."
	category = /decl/hierarchy/tech_category/medical/chemistry
	designs = list(
		/datum/design/circuit/chem_master,
		/datum/design/circuit/reagentgrinder
	)

/decl/tech_node/chemical_dispensers
	name = "Chemical Dispensers"
	desc = "Chemicals out of thin air."
	category = /decl/hierarchy/tech_category/medical/chemistry
	parents = list(/decl/tech_node/chemistry_machines)
	designs = list(
		/datum/design/circuit/chem_dispenser
	)