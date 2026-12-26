// Power
/decl/tech_node/power_consoles
	name = "Power Consoles"
	desc = "Monitor and control the station's power."
	category = /decl/hierarchy/tech_category/engineering/power
	designs = list(
		/datum/design/circuit/powermonitor,
		/datum/design/circuit/solarcontrol,
		/datum/design/circuit/turbine_control
	)

/decl/tech_node/cell_racks
	name = "Cell Racks"
	desc = "Store power in racks of cells."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/super_capacity_cells, /decl/tech_node/chargers)
	designs = list(
		/datum/design/circuit/cell_rack
	)

/decl/tech_node/pacman
	name = "PACMAN"
	desc = "A portable plasma generator."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/power_consoles)
	designs = list(
		/datum/design/circuit/pacman
	)

/decl/tech_node/superpacman
	name = "SUPERPACMAN"
	desc = "A portable uranium generator."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/pacman)
	designs = list(
		/datum/design/circuit/superpacman
	)

/decl/tech_node/mrspacman
	name = "MRSPACMAN"
	desc = "A portable diamond generator."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/pacman)
	designs = list(
		/datum/design/circuit/mrspacman
	)

/decl/tech_node/chargers
	name = "Chargers"
	desc = "Recharge weapons and power cells."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/high_capacity_cells)
	designs = list(
		/datum/design/circuit/recharger,
		/datum/design/circuit/cell_charger
	)

/decl/tech_node/high_capacity_cells
	name = "High-Capacity Cells"
	desc = "Power cells that last longer."
	category = /decl/hierarchy/tech_category/engineering/power
	designs = list(
		/datum/design/power_cell/high
	)

/decl/tech_node/super_capacity_cells
	name = "Super-Capacity Cells"
	desc = "Power cells that last longer still."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/high_capacity_cells)
	designs = list(
		/datum/design/power_cell/super
	)

/decl/tech_node/hyper_cells
	name = "Hyper Cells"
	desc = "Power cells that last much longer."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/super_capacity_cells)
	designs = list(
		/datum/design/power_cell/hyper
	)

/decl/tech_node/rust_controls
	name = "RUST Controls"
	desc = "Control consoles for a fusion engine."
	category = /decl/hierarchy/tech_category/engineering/power
	designs = list(
		/datum/design/circuit/rust_core_control,
		/datum/design/circuit/rust_fuel_control
	)

/decl/tech_node/rust_fuel_systems
	name = "RUST Fuel Systems"
	desc = "Make and inject fuel for a fusion engine."
	category = /decl/hierarchy/tech_category/engineering/power
	icon_type = /datum/design/circuit/rust_fuel_compressor::build_path
	parents = list(/decl/tech_node/rust_controls)
	designs = list(
		/datum/design/circuit/rust_fuel_port,
		/datum/design/circuit/rust_fuel_compressor,
		/datum/design/circuit/rust_injector
	)

/decl/tech_node/rust_tokamaks
	name = "RUST Tokamaks"
	desc = "The heart of a fusion engine."
	category = /decl/hierarchy/tech_category/engineering/power
	parents = list(/decl/tech_node/rust_fuel_systems)
	designs = list(
		/datum/design/circuit/rust_core
	)

/decl/tech_node/containment_machines
	name = "Containment Machines"
	desc = "Keep a singularity where it belongs."
	category = /decl/hierarchy/tech_category/engineering/power
	designs = list(
		/datum/design/circuit/emitter,
		/datum/design/circuit/field_generator
	)