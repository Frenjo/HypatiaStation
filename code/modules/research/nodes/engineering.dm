// Engineering
/decl/tech_node/atmospherics_consoles
	name = "Atmospherics Consoles"
	desc = "Monitor the station's air."
	category = /decl/hierarchy/tech_category/engineering
	icon_type = /datum/design/circuit/air_management::build_path
	designs = list(
		/datum/design/circuit/atmosalerts,
		/datum/design/circuit/air_management,
		/datum/design/circuit/station_alert
	)

/decl/tech_node/atmospherics_control
	name = "Atmospherics Control"
	desc = "Control the station's air from afar."
	category = /decl/hierarchy/tech_category/engineering
	parents = list(/decl/tech_node/atmospherics_consoles)
	designs = list(
		/datum/design/circuit/atmoscontrol,
		/datum/design/circuit/area_atmos
	)

/decl/tech_node/meson_scanners
	name = "Meson Scanners"
	desc = "See terrain through walls."
	category = /decl/hierarchy/tech_category/engineering
	designs = list(
		/datum/design/mining/mesons
	)

/decl/tech_node/experimental_tools
	name = "Experimental Tools"
	desc = "A welding torch that makes its own fuel."
	category = /decl/hierarchy/tech_category/engineering
	parents = list(/decl/tech_node/meson_scanners)
	designs = list(
		/datum/design/experimental_welder
	)

/decl/tech_node/basic_parts
	name = "Basic Parts"
	desc = "Simple components for building and repairing machinery."
	category = /decl/hierarchy/tech_category/engineering
	icon_type = /datum/design/stock_part/micro_mani::build_path
	starts_unlocked = TRUE
	designs = list(
		/datum/design/stock_part/basic_capacitor,
		/datum/design/stock_part/basic_scanning_module,
		/datum/design/stock_part/micro_mani,
		/datum/design/stock_part/basic_micro_laser,
		/datum/design/stock_part/basic_matter_bin,
		/datum/design/stock_part/console_screen,
		/datum/design/power_cell/basic
	)

/decl/tech_node/advanced_parts
	name = "Advanced Parts"
	desc = "Second generation machine components."
	category = /decl/hierarchy/tech_category/engineering
	icon_type = /datum/design/stock_part/nano_mani::build_path
	parents = list(/decl/tech_node/basic_parts)
	designs = list(
		/datum/design/stock_part/adv_capacitor,
		/datum/design/stock_part/adv_scanning_module,
		/datum/design/stock_part/nano_mani,
		/datum/design/stock_part/high_micro_laser,
		/datum/design/stock_part/adv_matter_bin
	)

/decl/tech_node/super_parts
	name = "Super Parts"
	desc = "Third generation machine components."
	category = /decl/hierarchy/tech_category/engineering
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
	category = /decl/hierarchy/tech_category/engineering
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
	category = /decl/hierarchy/tech_category/engineering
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

/decl/tech_node/shield_capacitors
	name = "Shield Capacitors"
	desc = "Stores power for a shield generator."
	category = /decl/hierarchy/tech_category/engineering
	designs = list(
		/datum/design/circuit/shield_cap
	)

/decl/tech_node/shield_generators
	name = "Shield Generators"
	desc = "Projects a shield around the station."
	category = /decl/hierarchy/tech_category/engineering
	icon_type = /datum/design/circuit/shield_gen::build_path
	parents = list(/decl/tech_node/shield_capacitors)
	designs = list(
		/datum/design/circuit/shield_gen_ex,
		/datum/design/circuit/shield_gen
	)

/decl/tech_node/night_vision
	name = "Night Vision"
	desc = "See in the dark."
	category = /decl/hierarchy/tech_category/engineering
	parents = list(/decl/tech_node/meson_scanners)
	designs = list(
		/datum/design/night_vision_goggles
	)

/decl/tech_node/material_scanners
	name = "Material Scanners"
	desc = "See objects through walls."
	category = /decl/hierarchy/tech_category/engineering
	parents = list(/decl/tech_node/meson_scanners)
	designs = list(
		/datum/design/material_scanners
	)

/decl/tech_node/temperature_control
	name = "Temperature Control"
	desc = "Heat and cool gas, or a room."
	category = /decl/hierarchy/tech_category/engineering
	parents = list(/decl/tech_node/atmospherics_consoles)
	designs = list(
		/datum/design/circuit/gas_cooler,
		/datum/design/circuit/gas_heater,
		/datum/design/circuit/space_heater
	)

/decl/tech_node/rapid_piping
	name = "Rapid Piping"
	desc = "Build pipes without a pipe dispenser machine."
	category = /decl/hierarchy/tech_category/engineering
	parents = list(/decl/tech_node/atmospherics_consoles)
	designs = list(
		/datum/design/rpd
	)

/decl/tech_node/suit_storage
	name = "Suit Storage"
	desc = "Store, clean and refit space suits."
	category = /decl/hierarchy/tech_category/engineering
	designs = list(
		/datum/design/circuit/suit_storage_unit,
		/datum/design/circuit/suit_cycler
	)