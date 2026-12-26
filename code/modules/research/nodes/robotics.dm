// Robotics
/decl/tech_node/robot_parts
	name = "Robot Parts"
	desc = "Everything needed to build a robot."
	category = /decl/tech_category/robotics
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

/decl/tech_node/brain_interfaces
	name = "Brain Interfaces"
	desc = "Connects a brain to a machine."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robot_parts)
	designs = list(
		/datum/design/medical/mmi
	)

/decl/tech_node/robot_maintenance
	name = "Robot Maintenance"
	desc = "Spare parts, and modules to rename, reset or restart a robot."
	category = /decl/tech_category/robotics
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
		/datum/design/robofab/robot_component/radio
	)

/decl/tech_node/cyborg_rechargers
	name = "Cyborg Rechargers"
	desc = "Keep robots running."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robot_maintenance)
	designs = list(
		/datum/design/circuit/recharge_station
	)

/decl/tech_node/machine_organs
	name = "Machine Organs"
	desc = "Spare organs for crew who were built instead of born."
	category = /decl/tech_category/robotics
	starts_unlocked = TRUE
	designs = list(
		/datum/design/robofab/machine_organ/battery,
		/datum/design/robofab/machine_organ/cooling_unit,
		/datum/design/robofab/machine_organ/optical_sensors
	)

/decl/tech_node/performance_modules
	name = "Performance Modules"
	desc = "Faster robots, and bigger ones."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robot_parts)
	designs = list(
		/datum/design/robofab/robot_upgrade/vtec,
		/datum/design/robofab/robot_upgrade/expander
	)

/decl/tech_node/advanced_robot_parts
	name = "Advanced Robot Parts"
	desc = "Swaps one of a robot's strengths for another, or its legs for a hover unit."
	category = /decl/tech_category/robotics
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
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robot_parts)
	designs = list(
		/datum/design/robofab/synthetic_flash
	)

/decl/tech_node/radio_interfaces
	name = "Radio Interfaces"
	desc = "Adds a radio to a brain interface."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/brain_interfaces)
	designs = list(
		/datum/design/medical/mmi_radio
	)

/decl/tech_node/robotic_brains
	name = "Robotic Brains"
	desc = "Minds that never needed a body."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/brain_interfaces, /decl/tech_node/machine_organs)
	designs = list(
		/datum/design/robobrain
	)

/decl/tech_node/mining_modules
	name = "Mining Modules"
	desc = "Upgrades for mining robots."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/jetpack,
		/datum/design/robofab/robot_upgrade/holding_satchel
	)

/decl/tech_node/security_modules
	name = "Security Modules"
	desc = "Upgrades for security robots."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/taser_cooler,
		/datum/design/robofab/robot_upgrade/disabler_cooler
	)

/decl/tech_node/botany_modules
	name = "Botany Modules"
	desc = "A floral somatoray for service robots."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/floral_somatoray
	)

/decl/tech_node/engineering_modules
	name = "Engineering Modules"
	desc = "An experimental welder for robots."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/performance_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/experimental_welder
	)

/decl/tech_node/positronic_brains
	name = "Positronic Brains"
	desc = "Complete artificial minds."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robotic_brains)
	designs = list(
		/datum/design/posibrain
	)

/decl/tech_node/exosuit_consoles
	name = "Exosuit Consoles"
	desc = "Track and recharge exosuits."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robot_parts)
	designs = list(
		/datum/design/circuit/mechacontrol,
		/datum/design/circuit/mechapower,
		/datum/design/circuit/mech_bay_recharge_port,
		/datum/design/circuit/mech_bay_recharge_floor
	)

/decl/tech_node/cyborg_control
	name = "Cyborg Control"
	desc = "Watch over robots, and change their laws."
	category = /decl/tech_category/robotics
	icon_type = /datum/design/circuit/robocontrol::build_path
	parents = list(/decl/tech_node/robot_maintenance, /decl/tech_node/exosuit_consoles)
	designs = list(
		/datum/design/circuit/robot_upload,
		/datum/design/circuit/robocontrol
	)

/decl/tech_node/peacekeeper_modules
	name = "Peacekeeper Modules"
	desc = "A shield module for peacekeeper robots."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/security_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/shield_projector
	)

/decl/tech_node/illegal_modules
	name = "Illegal Modules"
	desc = "Modules that robots aren't meant to have."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/security_modules)
	designs = list(
		/datum/design/robofab/robot_upgrade/scrambled,
		/datum/design/robofab/robot_upgrade/flashproof
	)

/decl/tech_node/ai_cores
	name = "AI Cores"
	desc = "House and control an artificial intelligence."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/robotic_brains, /decl/tech_node/radio_interfaces)
	designs = list(
		/datum/design/circuit/aicore,
		/datum/design/circuit/ai_upload
	)

/decl/tech_node/ai_maintenance
	name = "AI Maintenance"
	desc = "Repair an AI, or carry one around."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/ai_cores)
	designs = list(
		/datum/design/intellicard,
		/datum/design/circuit/aifixer
	)

/decl/tech_node/remote_shells
	name = "Remote Shells"
	desc = "Lets an AI control a robot from its core."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/ai_maintenance)
	designs = list(
		/datum/design/robofab/shell_interface
	)

/decl/tech_node/ai_law_modules
	name = "AI Law Modules"
	desc = "Adds laws to an AI."
	category = /decl/tech_category/robotics
	icon_type = /datum/design/circuit/ai_module/freeform::build_path
	parents = list(/decl/tech_node/ai_cores)
	designs = list(
		/datum/design/circuit/ai_module/safeguard,
		/datum/design/circuit/ai_module/protectstation,
		/datum/design/circuit/ai_module/notele,
		/datum/design/circuit/ai_module/quarantine,
		/datum/design/circuit/ai_module/oxygen,
		/datum/design/circuit/ai_module/freeform,
		/datum/design/circuit/ai_module/reset
	)

/decl/tech_node/ai_core_laws
	name = "AI Core Laws"
	desc = "Replaces an AI's core laws."
	category = /decl/tech_category/robotics
	icon_type = /datum/design/circuit/core_ai_module/asimov::build_path
	parents = list(/decl/tech_node/ai_law_modules)
	designs = list(
		/datum/design/circuit/ai_module/onehuman,
		/datum/design/circuit/ai_module/purge,
		/datum/design/circuit/core_ai_module/freeform,
		/datum/design/circuit/core_ai_module/asimov,
		/datum/design/circuit/core_ai_module/paladin
	)

/decl/tech_node/tyrant_laws
	name = "T.Y.R.A.N.T. Laws"
	desc = "Core laws for a less friendly AI."
	category = /decl/tech_category/robotics
	parents = list(/decl/tech_node/ai_law_modules)
	designs = list(
		/datum/design/circuit/core_ai_module/tyrant
	)