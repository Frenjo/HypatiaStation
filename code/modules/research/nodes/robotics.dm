// Robotics
/decl/tech_node/robot_parts
	name = "Robot Parts"
	desc = "Everything needed to build a robot."
	category = /decl/hierarchy/tech_category/science/robotics
	starts_unlocked = TRUE
	designs = list(
		/datum/design/robofab/robot/chassis,
		/datum/design/robofab/robot/torso,
		/datum/design/robofab/robot/head,
		/datum/design/robofab/robot/left_arm,
		/datum/design/robofab/robot/right_arm,
		/datum/design/robofab/robot/left_leg,
		/datum/design/robofab/robot/right_leg
	)

/decl/tech_node/robot_maintenance
	name = "Robot Maintenance"
	desc = "Spare parts, and modules to rename, reset or restart a robot."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/robot_parts)
	starts_unlocked = TRUE
	designs = list(
		/datum/design/robofab/robot_upgrade/reset,
		/datum/design/robofab/robot_upgrade/rename,
		/datum/design/robofab/robot_upgrade/restart,
		/datum/design/robofab/robot_component/binary_comm_device,
		/datum/design/robofab/robot_component/actuator,
		/datum/design/robofab/robot_component/armour,
		/datum/design/robofab/robot_component/camera,
		/datum/design/robofab/robot_component/diagnosis_unit,
		/datum/design/robofab/robot_component/radio,
		/datum/design/medical/robot_analyser
	)

/decl/tech_node/cyborg_rechargers
	name = "Cyborg Rechargers"
	desc = "Keep robots running."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/robot_maintenance)
	designs = list(
		/datum/design/circuit/recharge_station
	)

/decl/tech_node/machine_organs
	name = "Machine Organs"
	desc = "Spare organs for crew who were built instead of born."
	category = /decl/hierarchy/tech_category/science/robotics
	starts_unlocked = TRUE
	designs = list(
		/datum/design/robofab/machine_organ/battery,
		/datum/design/robofab/machine_organ/cooling_unit,
		/datum/design/robofab/machine_organ/optical_sensors
	)

/decl/tech_node/performance_modules
	name = "Performance Modules"
	desc = "Faster robots, and bigger ones."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/robot_parts)
	designs = list(
		/datum/design/robofab/robot_upgrade/vtec,
		/datum/design/robofab/robot_upgrade/expander
	)

/decl/tech_node/advanced_robot_parts
	name = "Advanced Robot Parts"
	desc = "Swaps one of a robot's strengths for another, or its legs for a hover unit."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/robot_maintenance, /decl/tech_node/synthetic_flashes)
	designs = list(
		/datum/design/robofab/robot_component/light_armour,
		/datum/design/robofab/robot_component/heavy_armour,
		/datum/design/robofab/robot_component/high_speed_actuator,
		/datum/design/robofab/robot_component/reinforced_actuator,
		/datum/design/robofab/robot_component/night_vision_camera,
		/datum/design/robofab/robot/flying_chassis
	)

/decl/tech_node/synthetic_flashes
	name = "Synthetic Flashes"
	desc = "Flashes built for robots."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/robot_parts)
	designs = list(
		/datum/design/robofab/synthetic_flash
	)

/decl/tech_node/mining_modules
	name = "Mining Modules"
	desc = "Upgrades for mining robots."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/jetpack,
		/datum/design/robofab/robot_upgrade/holding_satchel
	)

/decl/tech_node/security_modules
	name = "Security Modules"
	desc = "Upgrades for security robots."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/taser_cooler,
		/datum/design/robofab/robot_upgrade/disabler_cooler
	)

/decl/tech_node/botany_modules
	name = "Botany Modules"
	desc = "A floral somatoray for service robots."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/floral_somatoray
	)

/decl/tech_node/engineering_modules
	name = "Engineering Modules"
	desc = "An experimental welder for robots."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/experimental_welder
	)

/decl/tech_node/cyborg_control
	name = "Cyborg Control"
	desc = "Watch over robots, and change their laws."
	category = /decl/hierarchy/tech_category/science/robotics
	icon_type = /datum/design/circuit/robocontrol::build_path
	parents = list(/decl/tech_node/robot_maintenance)
	designs = list(
		/datum/design/circuit/robot_upload,
		/datum/design/circuit/robocontrol
	)

/decl/tech_node/peacekeeper_modules
	name = "Peacekeeper Modules"
	desc = "A shield module for peacekeeper robots."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/security_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/shield_projector
	)

/decl/tech_node/illegal_modules
	name = "Illegal Modules"
	desc = "Modules that robots aren't meant to have."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/security_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/scrambled,
		/datum/design/robofab/robot_upgrade/flashproof
	)

/decl/tech_node/suit_cooling_units
	name = "Suit Cooling Units"
	desc = "Keep Machines cool in space."
	category = /decl/hierarchy/tech_category/science/robotics
	parents = list(/decl/tech_node/machine_organs)
	designs = list(
		/datum/design/suit_cooling_unit
	)