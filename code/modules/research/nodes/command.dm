// Command
/decl/tech_node/command_consoles
	name = "Command Consoles"
	desc = "Run the station."
	category = /decl/hierarchy/tech_category/command
	designs = list(
		/datum/design/circuit/comconsole,
		/datum/design/circuit/idcardconsole,
		/datum/design/circuit/employment_records
	)

/decl/tech_node/pdas
	name = "PDAs"
	desc = "Personal computers and blank cartridges."
	category = /decl/hierarchy/tech_category/command
	designs = list(
		/datum/design/pda,
		/datum/design/pda_cartridge/basic
	)

/decl/tech_node/department_cartridges
	name = "Department Cartridges"
	desc = "PDA software for each department."
	category = /decl/hierarchy/tech_category/command
	icon_type = /datum/design/pda_cartridge/medical::build_path
	parents = list(/decl/tech_node/pdas)
	designs = list(
		/datum/design/pda_cartridge/engineering,
		/datum/design/pda_cartridge/atmos,
		/datum/design/pda_cartridge/medical,
		/datum/design/pda_cartridge/chemistry,
		/datum/design/pda_cartridge/security,
		/datum/design/pda_cartridge/janitor,
		/datum/design/pda_cartridge/toxins,
		/datum/design/pda_cartridge/quartermaster
	)

/decl/tech_node/personal_ais
	name = "Personal AIs"
	desc = "Pocket-sized assistants."
	category = /decl/hierarchy/tech_category/command
	parents = list(/decl/tech_node/pdas)
	designs = list(
		/datum/design/paicard
	)

/decl/tech_node/command_cartridges
	name = "Command Cartridges"
	desc = "PDA software for heads of staff."
	category = /decl/hierarchy/tech_category/command
	icon_type = /datum/design/pda_cartridge/captain::build_path
	parents = list(/decl/tech_node/department_cartridges)
	designs = list(
		/datum/design/pda_cartridge/hop,
		/datum/design/pda_cartridge/hos,
		/datum/design/pda_cartridge/ce,
		/datum/design/pda_cartridge/cmo,
		/datum/design/pda_cartridge/rd,
		/datum/design/pda_cartridge/captain
	)

/decl/tech_node/comedy_cartridges
	name = "Comedy Cartridges"
	desc = "PDA software for the clown and mime."
	category = /decl/hierarchy/tech_category/command
	parents = list(/decl/tech_node/department_cartridges)
	designs = list(
		/datum/design/pda_cartridge/clown,
		/datum/design/pda_cartridge/mime
	)

/decl/tech_node/office_machines
	name = "Office Machines"
	desc = "Copies in triplicate."
	category = /decl/hierarchy/tech_category/command
	parents = list(/decl/tech_node/command_consoles)
	designs = list(
		/datum/design/circuit/photocopier,
		/datum/design/circuit/fax_machine
	)