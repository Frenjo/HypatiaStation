// Service
/decl/tech_node/arcade_machines
	name = "Arcade Machines"
	desc = "For morale."
	category = /decl/hierarchy/tech_category/service
	starts_unlocked = TRUE
	designs = list(
		/datum/design/circuit/arcademachine
	)

/decl/tech_node/light_replacers
	name = "Light Replacers"
	desc = "For the janitor who has everything."
	category = /decl/hierarchy/tech_category/service
	designs = list(
		/datum/design/light_replacer
	)

/decl/tech_node/floral_somatorays
	name = "Floral Somatorays"
	desc = "Harmless to anyone who isn't a plant."
	category = /decl/hierarchy/tech_category/service
	parents = list(/decl/tech_node/hydroponics)
	designs = list(
		/datum/design/weapon/flora_gun
	)

/decl/tech_node/kitchen_appliances
	name = "Kitchen Appliances"
	desc = "Everything a chef needs."
	category = /decl/hierarchy/tech_category/service
	designs = list(
		/datum/design/circuit/microwave,
		/datum/design/circuit/processor,
		/datum/design/circuit/juicer,
		/datum/design/circuit/condimaster
	)

/decl/tech_node/smart_fridges
	name = "Smart Fridges"
	desc = "Keep all kinds of things cold."
	category = /decl/hierarchy/tech_category/service
	parents = list(/decl/tech_node/kitchen_appliances)
	designs = list(
		/datum/design/circuit/smartfridge
	)

/decl/tech_node/gibbers
	name = "Gibbers"
	desc = "Turn animals into meat."
	category = /decl/hierarchy/tech_category/service
	parents = list(/decl/tech_node/kitchen_appliances)
	designs = list(
		/datum/design/circuit/gibber
	)

/decl/tech_node/drink_dispensers
	name = "Drink Dispensers"
	desc = "Drinks at the touch of a button."
	category = /decl/hierarchy/tech_category/service
	parents = list(/decl/tech_node/kitchen_appliances)
	designs = list(
		/datum/design/circuit/soda_dispenser,
		/datum/design/circuit/booze_dispenser
	)

/decl/tech_node/hydroponics
	name = "Hydroponics"
	desc = "Grow plants without any soil."
	category = /decl/hierarchy/tech_category/service
	designs = list(
		/datum/design/circuit/hydroponics,
		/datum/design/circuit/seed_extractor
	)

/decl/tech_node/biogenerators
	name = "Biogenerators"
	desc = "Turn plants into useful things."
	category = /decl/hierarchy/tech_category/service
	parents = list(/decl/tech_node/hydroponics)
	designs = list(
		/datum/design/circuit/biogenerator
	)

/decl/tech_node/washing_machines
	name = "Washing Machines"
	desc = "Get the blood out."
	category = /decl/hierarchy/tech_category/service
	designs = list(
		/datum/design/circuit/washing_machine
	)