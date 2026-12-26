// Surgery
/decl/tech_node/laser_scalpels
	name = "Laser Scalpels"
	desc = "Cleaner cuts, less bleeding."
	category = /decl/hierarchy/tech_category/medical/surgery
	designs = list(
		/datum/design/medical/scalpel_laser1
	)

/decl/tech_node/vein_repair
	name = "Vein Repair"
	desc = "Stop internal bleeding."
	category = /decl/hierarchy/tech_category/medical/surgery
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/medical/fixovein
	)

/decl/tech_node/advanced_scalpels
	name = "Advanced Scalpels"
	desc = "Precise laser scalpels."
	category = /decl/hierarchy/tech_category/medical/surgery
	icon_type = /datum/design/medical/scalpel_laser3::build_path
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/medical/scalpel_laser2,
		/datum/design/medical/scalpel_laser3
	)

/decl/tech_node/incision_managers
	name = "Incision Managers"
	desc = "Open a patient in a single step."
	category = /decl/hierarchy/tech_category/medical/surgery
	parents = list(/decl/tech_node/advanced_scalpels)
	designs = list(
		/datum/design/medical/scalpel_manager
	)

/decl/tech_node/mechanical_organs
	name = "Mechanical Organs"
	desc = "Spare organs that nobody had to donate."
	category = /decl/hierarchy/tech_category/medical/surgery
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
	category = /decl/hierarchy/tech_category/medical/surgery
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/implant/mindshield,
		/datum/design/implant/loyal,
		/datum/design/implant/chem,
		/datum/design/implant/tracking,
		/datum/design/implant/death_alarm,
		/datum/design/implant/implanter
	)

/decl/tech_node/sad_trombones
	name = "Sad Trombones"
	desc = "Play a sound when someone dies."
	category = /decl/hierarchy/tech_category/medical/surgery
	parents = list(/decl/tech_node/implants)
	designs = list(
		/datum/design/implant/sad_trombone
	)

/decl/tech_node/freedom_implants
	name = "Freedom Implants"
	desc = "Break out of handcuffs."
	category = /decl/hierarchy/tech_category/medical/surgery
	parents = list(/decl/tech_node/implants)
	designs = list(
		/datum/design/implant/free
	)

/decl/tech_node/autopsy_scanners
	name = "Autopsy Scanners"
	desc = "Find out how somebody died."
	category = /decl/hierarchy/tech_category/medical/surgery
	parents = list(/decl/tech_node/laser_scalpels)
	designs = list(
		/datum/design/medical/autopsy_scanner
	)