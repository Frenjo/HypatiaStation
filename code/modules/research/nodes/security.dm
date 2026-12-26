// Security
/decl/tech_node/security_consoles
	name = "Security Consoles"
	desc = "Cameras, records and prisoners."
	category = /decl/hierarchy/tech_category/security
	designs = list(
		/datum/design/circuit/seccamera,
		/datum/design/circuit/secdata,
		/datum/design/circuit/prisonmanage
	)

/decl/tech_node/security_huds
	name = "Security HUDs"
	desc = "See someone's criminal record at a glance."
	category = /decl/hierarchy/tech_category/security
	designs = list(
		/datum/design/security_hud
	)