// Bluespace
/decl/tech_node/tracking_beacons
	name = "Tracking Beacons"
	desc = "Beacons that teleporters can lock on to."
	category = /decl/tech_category/bluespace
	starts_unlocked = TRUE
	designs = list(
		/datum/design/bluespace/beacon
	)

/decl/tech_node/teleporters
	name = "Teleporters"
	desc = "Build and control teleporters."
	category = /decl/tech_category/bluespace
	parents = list(/decl/tech_node/tracking_beacons)
	designs = list(
		/datum/design/circuit/teleconsole,
		/datum/design/circuit/teleporter_hub,
		/datum/design/circuit/teleporter_station
	)

/decl/tech_node/satchels_of_holding
	name = "Satchels of Holding"
	desc = "Bigger on the inside."
	category = /decl/tech_category/bluespace
	parents = list(/decl/tech_node/tracking_beacons)
	designs = list(
		/datum/design/bluespace/mining_satchel_holding
	)

/decl/tech_node/bags_of_holding
	name = "Bags of Holding"
	desc = "Do not put one inside another."
	category = /decl/tech_category/bluespace
	parents = list(/decl/tech_node/artificial_crystals, /decl/tech_node/satchels_of_holding)
	designs = list(
		/datum/design/bluespace/bag_holding
	)

/decl/tech_node/bluespace_beakers
	name = "Bluespace Beakers"
	desc = "Hold far more than they should."
	category = /decl/tech_category/bluespace
	parents = list(/decl/tech_node/satchels_of_holding)
	designs = list(
		/datum/design/medical/bluespacebeaker
	)

/decl/tech_node/artificial_crystals
	name = "Artificial Crystals"
	desc = "Crystals that bend space."
	category = /decl/tech_category/bluespace
	parents = list(/decl/tech_node/teleporters)
	designs = list(
		/datum/design/bluespace/bluespace_crystal
	)