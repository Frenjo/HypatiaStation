// AI
/decl/tech_node/brain_interfaces
	name = "Brain Interfaces"
	desc = "Connects a brain to a machine."
	category = /decl/hierarchy/tech_category/science/ai
	designs = list(
		/datum/design/medical/mmi
	)

/decl/tech_node/radio_interfaces
	name = "Radio Interfaces"
	desc = "Adds a radio to a brain interface."
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/brain_interfaces)
	designs = list(
		/datum/design/medical/mmi_radio
	)

/decl/tech_node/robotic_brains
	name = "Robotic Brains"
	desc = "Minds that never needed a body."
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/brain_interfaces)
	designs = list(
		/datum/design/robobrain
	)

/decl/tech_node/positronic_brains
	name = "Positronic Brains"
	desc = "Complete artificial minds."
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/robotic_brains)
	designs = list(
		/datum/design/posibrain
	)

/decl/tech_node/ai_cores
	name = "AI Cores"
	desc = "House and control an artificial intelligence."
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/robotic_brains, /decl/tech_node/radio_interfaces)
	designs = list(
		/datum/design/circuit/aicore,
		/datum/design/circuit/ai_upload
	)

/decl/tech_node/ai_maintenance
	name = "AI Maintenance"
	desc = "Repair an AI, or carry one around."
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/ai_cores)
	designs = list(
		/datum/design/intellicard,
		/datum/design/circuit/aifixer
	)

/decl/tech_node/remote_shells
	name = "Remote Shells"
	desc = "Lets an AI control a robot from its core."
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/ai_maintenance)
	designs = list(
		/datum/design/robofab/shell_interface
	)

/decl/tech_node/ai_law_modules
	name = "AI Law Modules"
	desc = "Adds laws to an AI."
	category = /decl/hierarchy/tech_category/science/ai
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
	category = /decl/hierarchy/tech_category/science/ai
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
	category = /decl/hierarchy/tech_category/science/ai
	parents = list(/decl/tech_node/ai_law_modules)
	designs = list(
		/datum/design/circuit/core_ai_module/tyrant
	)