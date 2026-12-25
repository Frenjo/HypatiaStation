/datum/design/robofab
	build_type = DESIGN_TYPE_ROBOFAB

// Robot
/datum/design/robofab/robot
	name_prefix = "Robot Part Design"

/datum/design/robofab/robot/chassis
	name = "Endoskeleton"
	materials = alist(/decl/material/steel = 25 MATERIAL_SHEETS)
	build_time = 50 SECONDS
	build_path = /obj/item/robot_part/chassis
	categories = list("Robot")

/datum/design/robofab/robot/flying_chassis
	name = "Flying Endoskeleton"
	desc = "Allows for the construction of endoskeletons with a hover unit instead of legs."
	req_tech = alist(/decl/tech/magnets = 3, /decl/tech/engineering = 4, /decl/tech/power_storage = 3)
	materials = alist(/decl/material/steel = 25 MATERIAL_SHEETS)
	build_time = 50 SECONDS
	build_path = /obj/item/robot_part/chassis/flying
	categories = list("Robot")

/datum/design/robofab/robot/torso
	name = "Torso"
	materials = alist(/decl/material/steel = 20 MATERIAL_SHEETS)
	build_time = 35 SECONDS
	build_path = /obj/item/robot_part/torso
	categories = list("Robot")

/datum/design/robofab/robot/head
	name = "Head"
	materials = alist(/decl/material/steel = 12.5 MATERIAL_SHEETS)
	build_time = 35 SECONDS
	build_path = /obj/item/robot_part/head
	categories = list("Robot")

/datum/design/robofab/robot/left_arm
	name = "Left Arm"
	materials = alist(/decl/material/steel = 9 MATERIAL_SHEETS)
	build_time = 20 SECONDS
	build_path = /obj/item/robot_part/l_arm
	categories = list("Robot")

/datum/design/robofab/robot/right_arm
	name = "Right Arm"
	materials = alist(/decl/material/steel = 9 MATERIAL_SHEETS)
	build_time = 20 SECONDS
	build_path = /obj/item/robot_part/r_arm
	categories = list("Robot")

/datum/design/robofab/robot/left_leg
	name = "Left Leg"
	materials = alist(/decl/material/steel = 7.5 MATERIAL_SHEETS)
	build_time = 20 SECONDS
	build_path = /obj/item/robot_part/l_leg
	categories = list("Robot")

/datum/design/robofab/robot/right_leg
	name = "Right Leg"
	materials = alist(/decl/material/steel = 7.5 MATERIAL_SHEETS)
	build_time = 20 SECONDS
	build_path = /obj/item/robot_part/r_leg
	categories = list("Robot")

// Robot Internal Components
/datum/design/robofab/robot_component
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS)
	build_time = 20 SECONDS
	categories = list("Robot Internal Components")
	name_prefix = "Robot Component Design"

/datum/design/robofab/robot_component/binary_comm_device
	name = "Binary Communication Device"
	build_path = /obj/item/robot_part/component/binary_communication_device

/datum/design/robofab/robot_component/actuator
	name = "Actuator"
	build_path = /obj/item/robot_part/component/actuator

/datum/design/robofab/robot_component/armour
	name = "Armour"
	build_path = /obj/item/robot_part/component/armour

/datum/design/robofab/robot_component/camera
	name = "Camera"
	build_path = /obj/item/robot_part/component/camera

/datum/design/robofab/robot_component/diagnosis_unit
	name = "Diagnosis Unit"
	build_path = /obj/item/robot_part/component/diagnosis_unit

/datum/design/robofab/robot_component/radio
	name = "Radio"
	build_path = /obj/item/robot_part/component/radio

// These are all unlocked together, so their node needs the highest of these levels.
/datum/design/robofab/robot_component/light_armour
	name = "Light Armour"
	desc = "Allows for the construction of thinner armour plating, which makes a robot faster."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/engineering = 3)
	materials = alist(/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/plastic = 2 MATERIAL_SHEETS)
	build_path = /obj/item/robot_part/component/armour/light

/datum/design/robofab/robot_component/heavy_armour
	name = "Heavy Armour"
	desc = "Allows for the construction of thicker armour plating, which slows a robot down."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/combat = 2)
	materials = alist(/decl/material/steel = 10 MATERIAL_SHEETS, /decl/material/uranium = 2 MATERIAL_SHEETS)
	build_path = /obj/item/robot_part/component/armour/heavy

/datum/design/robofab/robot_component/high_speed_actuator
	name = "High-Speed Actuator"
	desc = "Allows for the construction of faster actuators, which use more power."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/engineering = 4, /decl/tech/power_storage = 3)
	materials = alist(/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/gold = 2 MATERIAL_SHEETS)
	build_path = /obj/item/robot_part/component/actuator/high_speed

/datum/design/robofab/robot_component/reinforced_actuator
	name = "Reinforced Actuator"
	desc = "Allows for the construction of tougher actuators, which are a little slower."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/engineering = 3)
	materials = alist(/decl/material/steel = 8 MATERIAL_SHEETS, /decl/material/silver = 1 MATERIAL_SHEET)
	build_path = /obj/item/robot_part/component/actuator/reinforced

/datum/design/robofab/robot_component/night_vision_camera
	name = "Night Vision Camera"
	desc = "Allows for the construction of cameras which let robots see in the dark."
	req_tech = alist(/decl/tech/magnets = 3, /decl/tech/engineering = 3)
	materials = alist(
		/decl/material/steel = 3 MATERIAL_SHEETS, /decl/material/glass = 3 MATERIAL_SHEETS,
		/decl/material/silver = 1 MATERIAL_SHEET
	)
	build_path = /obj/item/robot_part/component/camera/night_vision

/datum/design/robofab/synthetic_flash
	name = "Synthetic Flash"
	desc = "When a problem arises, SCIENCE is the solution."
	req_tech = alist(/decl/tech/magnets = 3, /decl/tech/combat = 2)
	reliability_base = 76
	materials = alist(/decl/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 0.75, /decl/material/glass = HALF_SHEET_MATERIAL_AMOUNT * 0.75)
	build_time = 10 SECONDS
	build_path = /obj/item/flash/synthetic
	categories = list("Robot Internal Components")
	name_prefix = "Robot Component Design"

// Robot Upgrade Modules
/datum/design/robofab/robot_upgrade
	build_time = 12 SECONDS
	categories = list("Robot Upgrade Modules")
	name_prefix = "Robot Upgrade Design"

/datum/design/robofab/robot_upgrade/reset
	name = "Model Reset Module"
	desc = "Allows for the construction of robot model reset modules."
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS)
	build_path = /obj/item/robot_upgrade/reset

/datum/design/robofab/robot_upgrade/rename
	name = "Reclassification Module"
	desc = "Allows for the construction of robot reclassification modules."
	materials = alist(/decl/material/steel = 6.5 MATERIAL_SHEETS)
	build_path = /obj/item/robot_upgrade/rename

/datum/design/robofab/robot_upgrade/restart
	name = "Emergency Restart Module"
	desc = "Allows for the construction of robot emergency restart modules."
	materials = alist(/decl/material/steel = 9 MATERIAL_SHEETS, /decl/material/glass = 3 MATERIAL_SHEETS)
	build_path = /obj/item/robot_upgrade/restart

/datum/design/robofab/robot_upgrade/vtec
	name = "VTEC Module"
	desc = "Allows for the construction of robot VTEC modules."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/engineering = 3)
	materials = alist(
		/decl/material/steel = 12 MATERIAL_SHEETS, /decl/material/glass = 3 MATERIAL_SHEETS,
		/decl/material/gold = 3 MATERIAL_SHEETS
	)
	build_path = /obj/item/robot_upgrade/vtec

/datum/design/robofab/robot_upgrade/expander
	name = "Expander Module"
	desc = "Allows for the construction of robot expander modules."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 3)
	// This is the total amount of steel it costs to build a whole other robot endoskeleton.
	materials = alist(/decl/material/steel = 90.5 MATERIAL_SHEETS)
	build_path = /obj/item/robot_upgrade/expander

/datum/design/robofab/robot_upgrade/taser_cooler
	name = "Security Rapid Taser Cooling Module"
	desc = "Allows for the construction of rapid taser cooling modules for security robots."
	req_tech = alist(/decl/tech/combat = 2, /decl/tech/engineering = 3)
	materials = alist(
		/decl/material/steel = 12 MATERIAL_SHEETS, /decl/material/glass = 3 MATERIAL_SHEETS,
		/decl/material/gold = 1 MATERIAL_SHEET, /decl/material/diamond = 1 MATERIAL_SHEET
	)
	build_path = /obj/item/robot_upgrade/taser_cooler

/datum/design/robofab/robot_upgrade/disabler_cooler
	name = "Security Rapid Disabler Cooling Module"
	desc = "Allows for the construction of rapid disabler cooling modules for security robots."
	req_tech = alist(/decl/tech/combat = 2, /decl/tech/engineering = 3)
	materials = alist(
		/decl/material/steel = 12 MATERIAL_SHEETS, /decl/material/glass = 3 MATERIAL_SHEETS,
		/decl/material/gold = 1 MATERIAL_SHEET, /decl/material/diamond = 1 MATERIAL_SHEET
	)
	build_path = /obj/item/robot_upgrade/disabler_cooler

/datum/design/robofab/robot_upgrade/shield_projector
	name = "Peacekeeper Shield Projector Module"
	desc = "Allows for the construction of shield projector modules for peacekeeper robots."
	req_tech = alist(/decl/tech/magnets = 6, /decl/tech/plasma = 6, /decl/tech/syndicate = 2)
	materials = alist(
		/decl/material/steel = 8 MATERIAL_SHEETS, /decl/material/glass = 4 MATERIAL_SHEETS,
		/decl/material/silver = 3 MATERIAL_SHEETS, /decl/material/gold = 2 MATERIAL_SHEETS,
		/decl/material/plasma = 4 MATERIAL_SHEETS
	)
	build_path = /obj/item/robot_upgrade/shield_projector

/datum/design/robofab/robot_upgrade/experimental_welder
	name = "Engineering Experimental Welding Torch Module"
	desc = "Allows for the construction of experimental welding torch modules for engineering robots."
	req_tech = /datum/design/experimental_welder::req_tech
	materials = alist(
		/decl/material/steel = 7 MATERIAL_SHEETS, /decl/material/glass = 1.2 MATERIAL_SHEETS,
		/decl/material/plasma = 1.5 MATERIAL_SHEETS, /decl/material/uranium = 1.5 MATERIAL_SHEETS
	)
	build_path = /obj/item/robot_upgrade/experimental_welder

/datum/design/robofab/robot_upgrade/jetpack
	name = "Miner Jetpack Module"
	desc = "Allows for the construction of jetpack modules for miner robots."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2)
	materials = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/uranium = 10 MATERIAL_SHEETS,
		/decl/material/plasma = 8 MATERIAL_SHEETS
	)
	build_path = /obj/item/robot_upgrade/jetpack

/datum/design/robofab/robot_upgrade/holding_satchel
	name = "Miner Holding Satchel Module"
	desc = "Allows for the construction of holding satchel modules for miner robots."
	req_tech = /datum/design/bluespace/mining_satchel_holding::req_tech
	materials = /datum/design/bluespace/mining_satchel_holding::materials
	reliability_base = /datum/design/bluespace/mining_satchel_holding::reliability_base
	build_path = /obj/item/robot_upgrade/holding_satchel

/datum/design/robofab/robot_upgrade/floral_somatoray
	name = "Service Floral Somatoray Module"
	desc = "Allows for the construction of floral somatoray modules for service robots."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 3, /decl/tech/power_storage = 3)
	materials = alist(/decl/material/steel = 1 MATERIAL_SHEET, /decl/material/glass = 0.25 MATERIAL_SHEETS, /decl/material/uranium = 0.25 MATERIAL_SHEETS)
	build_path = /obj/item/robot_upgrade/floral_somatoray

/datum/design/robofab/robot_upgrade/scrambled
	name = "Scrambled Equipment Module"
	desc = "Allows for the construction of illegal upgrades for robots."
	req_tech = alist(/decl/tech/combat = 4, /decl/tech/syndicate = 3)
	materials = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/glass = 8 MATERIAL_SHEETS,
		/decl/material/diamond = 5 MATERIAL_SHEETS
	)
	build_path = /obj/item/robot_upgrade/scrambled

/datum/design/robofab/robot_upgrade/flashproof
	name = "Flash Suppression Module"
	desc = "Allows for the construction of robot flash-suppression modules."
	req_tech = alist(/decl/tech/combat = 4, /decl/tech/syndicate = 3)
	materials = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/glass = 1 MATERIAL_SHEET,
		/decl/material/silver = 2 MATERIAL_SHEETS, /decl/material/gold = 1 MATERIAL_SHEET,
		/decl/material/diamond = 3 MATERIAL_SHEETS
	)
	build_path = /obj/item/robot_upgrade/flashproof

/datum/design/robofab/shell_interface
	name = "Remote Shell Interface"
	desc = "Allows for the construction of circuit boards which let an AI remotely control a robot."
	req_tech = alist(
		/decl/tech/materials = 4, /decl/tech/engineering = 4,
		/decl/tech/programming = 4, /decl/tech/bluespace = 2
	)
	materials = alist(
		/decl/material/steel = 1 MATERIAL_SHEET, /decl/material/glass = 0.5 MATERIAL_SHEETS,
		/decl/material/gold = 0.25 MATERIAL_SHEETS
	)
	build_time = 7.5 SECONDS
	build_path = /obj/item/shell_interface
	categories = list("Robot Internal Components")

// Mechanical Organs
/datum/design/robofab/organ
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/biotech = 3, /decl/tech/engineering = 3)
	build_time = 35 SECONDS
	categories = list("Mechanical Organs")
	name_prefix = "Organ Design"

/datum/design/robofab/organ/heart
	name = "Mechanical Heart"
	desc = "Allows for the construction of a mechanical heart."
	materials = alist(/decl/material/steel = 4 MATERIAL_SHEETS, /decl/material/gold = 1 MATERIAL_SHEET)
	build_path = /obj/item/organ/internal/heart/mechanical

/datum/design/robofab/organ/lungs
	name = "Mechanical Lungs"
	desc = "Allows for the construction of mechanical lungs."
	materials = alist(/decl/material/steel = 4 MATERIAL_SHEETS, /decl/material/plastic = 4 MATERIAL_SHEETS)
	build_path = /obj/item/organ/internal/lungs/mechanical

/datum/design/robofab/organ/liver
	name = "Mechanical Liver"
	desc = "Allows for the construction of a mechanical liver."
	materials = alist(/decl/material/steel = 4 MATERIAL_SHEETS, /decl/material/silver = 1 MATERIAL_SHEET)
	build_path = /obj/item/organ/internal/liver/mechanical

/datum/design/robofab/organ/kidneys
	name = "Mechanical Kidneys"
	desc = "Allows for the construction of mechanical kidneys."
	materials = alist(/decl/material/steel = 3 MATERIAL_SHEETS, /decl/material/silver = 1 MATERIAL_SHEET)
	build_path = /obj/item/organ/internal/kidney/mechanical

/datum/design/robofab/organ/eyes
	name = "Mechanical Eyes"
	desc = "Allows for the construction of mechanical eyes."
	materials = alist(/decl/material/steel = 2 MATERIAL_SHEETS, /decl/material/glass = 2 MATERIAL_SHEETS)
	build_path = /obj/item/organ/internal/eyes/mechanical

// Machine Organs
// These are only ever replacements for what a Machine starts with, so they don't take any research.
/datum/design/robofab/machine_organ
	build_time = 25 SECONDS
	categories = list("Machine Organs")
	name_prefix = "Machine Organ Design"

/datum/design/robofab/machine_organ/battery
	name = "Microbattery"
	desc = "Allows for the construction of the batteries that Machines run on."
	req_tech = alist(/decl/tech/engineering = 1, /decl/tech/power_storage = 1)
	materials = alist(/decl/material/steel = 4 MATERIAL_SHEETS, /decl/material/glass = 1 MATERIAL_SHEET)
	build_path = /obj/item/organ/internal/battery

/datum/design/robofab/machine_organ/cooling_unit
	name = "Cooling Unit"
	desc = "Allows for the construction of the cooling units that stop Machines from overheating."
	req_tech = alist(/decl/tech/engineering = 1, /decl/tech/materials = 1)
	materials = alist(/decl/material/steel = 5 MATERIAL_SHEETS)
	build_path = /obj/item/organ/internal/cooling_unit

/datum/design/robofab/machine_organ/optical_sensors
	name = "Optical Sensors"
	desc = "Allows for the construction of the optical sensors that Machines see with."
	req_tech = alist(/decl/tech/engineering = 1, /decl/tech/magnets = 1)
	materials = alist(/decl/material/steel = 2 MATERIAL_SHEETS, /decl/material/glass = 2 MATERIAL_SHEETS)
	build_path = /obj/item/organ/internal/eyes/optical_sensors