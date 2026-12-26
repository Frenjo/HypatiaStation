// Exosuit Gear
/decl/tech_node/exosuit_basic_weapons
	name = "Basic Weapons"
	desc = "Tasers and disablers."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_basic_gear)
	designs = list(
		/datum/design/mechfab/equipment/weapon/taser,
		/datum/design/mechfab/equipment/weapon/disabler
	)

/decl/tech_node/exosuit_basic_gear
	name = "Basic Gear"
	desc = "Clamps, drills and other everyday equipment."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	icon_type = /datum/design/mechfab/equipment/working/hydraulic_clamp::build_path
	starts_unlocked = TRUE
	designs = list(
		/datum/design/mechfab/equipment/general/tracking,
		/datum/design/mechfab/equipment/general/passenger_compartment,
		/datum/design/mechfab/equipment/working/hydraulic_clamp,
		/datum/design/mechfab/equipment/working/drill,
		/datum/design/mechfab/equipment/working/extinguisher,
		/datum/design/mechfab/equipment/working/cable_layer
	)

/decl/tech_node/exosuit_comedy_weapons
	name = "Comedy Weapons"
	desc = "Banana mortars and worse."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	icon_type = /datum/design/mechfab/equipment/weapon/banana_mortar::build_path
	parents = list(/decl/tech_node/exosuit_projectile_weapons, /decl/tech_node/exosuit_launchers)
	designs = list(
		/datum/design/mechfab/equipment/weapon/quietus,
		/datum/design/mechfab/equipment/weapon/honker,
		/datum/design/mechfab/equipment/weapon/banana_mortar,
		/datum/design/mechfab/equipment/weapon/mousetrap_mortar
	)

/decl/tech_node/exosuit_projectile_weapons
	name = "Projectile Weapons"
	desc = "Machine guns and scatterguns."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_basic_weapons)
	designs = list(
		/datum/design/mechfab/equipment/weapon/lmg,
		/datum/design/mechfab/equipment/weapon/scattershot
	)

/decl/tech_node/exosuit_launchers
	name = "Launchers"
	desc = "Launchers for explosive and cleaning grenades."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_basic_weapons)
	designs = list(
		/datum/design/mechfab/equipment/weapon/grenade_launcher,
		/datum/design/mechfab/equipment/working/cleaner_grenade_launcher
	)

/decl/tech_node/exosuit_rigged_weapons
	name = "Rigged Weapons"
	desc = "Tools that really shouldn't be weapons."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	icon_type = /datum/design/mechfab/equipment/weapon/rigged_laser::build_path
	parents = list(/decl/tech_node/exosuit_basic_weapons)
	designs = list(
		/datum/design/mechfab/equipment/weapon/rigged_disabler,
		/datum/design/mechfab/equipment/weapon/rigged_laser
	)

/decl/tech_node/exosuit_repair_droids
	name = "Repair Droids"
	desc = "Repair an exosuit in the field."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_basic_gear)
	designs = list(
		/datum/design/mechfab/equipment/general/repair_droid
	)

/decl/tech_node/exosuit_diamond_drills
	name = "Diamond Drills"
	desc = "Drill through almost anything."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_basic_gear)
	designs = list(
		/datum/design/mechfab/equipment/working/diamond_drill
	)

/decl/tech_node/exosuit_medical_gear
	name = "Medical Gear"
	desc = "Equipment for rescue exosuits."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	icon_type = /datum/design/mechfab/equipment/sleeper::build_path
	parents = list(/decl/tech_node/exosuit_basic_gear)
	designs = list(
		/datum/design/mechfab/equipment/syringe_gun,
		/datum/design/mechfab/equipment/sleeper,
		/datum/design/mechfab/equipment/rescue_jaw
	)

/decl/tech_node/exosuit_gravity_catapults
	name = "Gravity Catapults"
	desc = "Throw things. Including people."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_basic_gear)
	designs = list(
		/datum/design/mechfab/equipment/general/gravcatapult
	)

/decl/tech_node/exosuit_lasers
	name = "Exosuit Lasers"
	desc = "Laser and X-ray weapons."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_rigged_weapons)
	designs = list(
		/datum/design/mechfab/equipment/weapon/laser,
		/datum/design/mechfab/equipment/weapon/xray,
		/datum/design/mechfab/equipment/weapon/rigged_xray
	)

/decl/tech_node/exosuit_generators
	name = "Exosuit Generators"
	desc = "Lets an exosuit charge itself."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	icon_type = /datum/design/mechfab/equipment/general/nuclear_generator::build_path
	parents = list(/decl/tech_node/exosuit_basic_gear)
	designs = list(
		/datum/design/mechfab/equipment/general/plasma_generator,
		/datum/design/mechfab/equipment/general/nuclear_generator
	)

/decl/tech_node/exosuit_rcds
	name = "Exosuit RCDs"
	desc = "Build and remove walls at range."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_diamond_drills)
	designs = list(
		/datum/design/mechfab/equipment/working/rcd,
		/datum/design/mechfab/equipment/working/mrcd
	)

/decl/tech_node/exosuit_wormhole_generators
	name = "Wormhole Generators"
	desc = "Open a short-lived wormhole."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_gravity_catapults)
	designs = list(
		/datum/design/mechfab/equipment/general/wormhole_gen
	)

/decl/tech_node/exosuit_laser_cannons
	name = "Laser Cannons"
	desc = "Heavier exosuit lasers."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_lasers)
	designs = list(
		/datum/design/mechfab/equipment/weapon/heavy_laser
	)

/decl/tech_node/exosuit_armour_boosters
	name = "Armour Boosters"
	desc = "Extra protection for combat exosuits."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_repair_droids)
	designs = list(
		/datum/design/mechfab/equipment/melee_armour_booster,
		/datum/design/mechfab/equipment/melee_defence_shocker,
		/datum/design/mechfab/equipment/ranged_armour_booster,
		/datum/design/mechfab/equipment/emp_insulation
	)

/decl/tech_node/exosuit_ion_cannons
	name = "Ion Cannons"
	desc = "Disables machines and robots."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_lasers)
	designs = list(
		/datum/design/mechfab/equipment/weapon/ion,
		/datum/design/mechfab/equipment/weapon/rigged_ion
	)

/decl/tech_node/exosuit_energy_relays
	name = "Energy Relays"
	desc = "Draw power from the area around them."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_generators)
	designs = list(
		/datum/design/mechfab/equipment/general/energy_relay
	)

/decl/tech_node/exosuit_teleporters
	name = "Exosuit Teleporters"
	desc = "Move an exosuit anywhere in sight."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_wormhole_generators)
	designs = list(
		/datum/design/mechfab/equipment/general/teleporter
	)

/decl/tech_node/exosuit_clusterbang_launchers
	name = "Clusterbang Launchers"
	desc = "Exosuit launchers for many flashbangs."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_launchers)
	designs = list(
		/datum/design/mechfab/equipment/weapon/clusterbang_launcher
	)

/decl/tech_node/exosuit_linear_shield_droids
	name = "Linear Shield Droids"
	desc = "Shield an exosuit from the front."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_repair_droids)
	designs = list(
		/datum/design/mechfab/equipment/general/linear_shield_droid
	)

/decl/tech_node/exosuit_full_shield_droids
	name = "Full Shield Droids"
	desc = "Shield an exosuit from every side."
	category = /decl/hierarchy/tech_category/science/exosuit_gear
	parents = list(/decl/tech_node/exosuit_linear_shield_droids)
	designs = list(
		/datum/design/mechfab/equipment/general/omnidirectional_shield_droid
	)