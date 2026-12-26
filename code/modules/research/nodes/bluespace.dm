// Bluespace
/decl/tech_node/tracking_beacons
	name = "Tracking Beacons"
	desc = "Beacons that teleporters can lock on to."
	category = /decl/hierarchy/tech_category/bluespace
	starts_unlocked = TRUE
	designs = list(
		/datum/design/bluespace/beacon
	)

/decl/tech_node/teleporters
	name = "Teleporters"
	desc = "Build and control teleporters."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/tracking_beacons)
	designs = list(
		/datum/design/circuit/teleconsole,
		/datum/design/circuit/teleporter_hub,
		/datum/design/circuit/teleporter_station
	)

/decl/tech_node/satchels_of_holding
	name = "Satchels of Holding"
	desc = "Bigger on the inside."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/tracking_beacons)
	designs = list(
		/datum/design/bluespace/mining_satchel_holding
	)

/decl/tech_node/bags_of_holding
	name = "Bags of Holding"
	desc = "Do not put one inside another."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/artificial_crystals, /decl/tech_node/satchels_of_holding)
	designs = list(
		/datum/design/bluespace/bag_holding
	)

/decl/tech_node/bluespace_beakers
	name = "Bluespace Beakers"
	desc = "Hold far more than they should."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/satchels_of_holding)
	designs = list(
		/datum/design/medical/bluespacebeaker
	)

/decl/tech_node/artificial_crystals
	name = "Artificial Crystals"
	desc = "Crystals that bend space."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/teleporters)
	designs = list(
		/datum/design/bluespace/bluespace_crystal
	)

/decl/tech_node/telecoms_monitors
	name = "Telecoms Monitors"
	desc = "Watch over the station's radio network."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/telecoms)
	designs = list(
		/datum/design/circuit/comm_monitor,
		/datum/design/circuit/comm_server,
		/datum/design/circuit/comm_traffic
	)

/decl/tech_node/message_monitors
	name = "Message Monitors"
	desc = "Read the station's messages."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/telecoms_monitors)
	designs = list(
		/datum/design/circuit/message_monitor
	)

/decl/tech_node/gps
	name = "GPS"
	desc = "Always know where you are."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/tracking_beacons)
	designs = list(
		/datum/design/gps
	)

/decl/tech_node/telecoms
	name = "Telecoms"
	desc = "Machines for the station's radio network."
	category = /decl/hierarchy/tech_category/bluespace
	icon_type = /datum/design/circuit/telecoms_hub::build_path
	parents = list(/decl/tech_node/gps)
	designs = list(
		/datum/design/circuit/telecoms_bus,
		/datum/design/circuit/telecoms_hub,
		/datum/design/circuit/telecoms_processor,
		/datum/design/circuit/telecoms_server
	)

/decl/tech_node/subspace_machines
	name = "Subspace Machines"
	desc = "Sends and receives radio through subspace."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/telecoms)
	designs = list(
		/datum/design/circuit/subspace_receiver,
		/datum/design/circuit/telecoms_relay,
		/datum/design/circuit/subspace_broadcaster
	)

/decl/tech_node/telepads
	name = "Telepads"
	desc = "Send things to and from anywhere."
	category = /decl/hierarchy/tech_category/bluespace
	parents = list(/decl/tech_node/teleporters)
	designs = list(
		/datum/design/circuit/telepad,
		/datum/design/circuit/telescience_console
	)