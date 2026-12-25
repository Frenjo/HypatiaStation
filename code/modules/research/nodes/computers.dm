// Computers
/decl/tech_node/security_consoles
	name = "Security Consoles"
	desc = "Cameras, records and prisoners."
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/arcade_machines)
	designs = list(
		/datum/design/circuit/seccamera,
		/datum/design/circuit/secdata,
		/datum/design/circuit/prisonmanage
	)

/decl/tech_node/command_consoles
	name = "Command Consoles"
	desc = "Run the station."
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/arcade_machines)
	designs = list(
		/datum/design/circuit/comconsole,
		/datum/design/circuit/idcardconsole,
		/datum/design/circuit/employment_records
	)

/decl/tech_node/supply_consoles
	name = "Supply Consoles"
	desc = "Order supplies and call the shuttle."
	category = /decl/tech_category/computers
	icon_type = /datum/design/circuit/supplycomp::build_path
	parents = list(/decl/tech_node/arcade_machines)
	designs = list(
		/datum/design/circuit/ordercomp,
		/datum/design/circuit/supplycomp
	)

/decl/tech_node/shuttle_consoles
	name = "Shuttle Consoles"
	desc = "Fly the station's shuttles."
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/supply_consoles)
	designs = list(
		/datum/design/circuit/mining_shuttle,
		/datum/design/circuit/engineering_shuttle,
		/datum/design/circuit/research_shuttle,
		/datum/design/circuit/prison_shuttle
	)

/decl/tech_node/pdas
	name = "PDAs"
	desc = "Personal computers and blank cartridges."
	category = /decl/tech_category/computers
	designs = list(
		/datum/design/pda,
		/datum/design/pda_cartridge/basic
	)

/decl/tech_node/telecoms_monitors
	name = "Telecoms Monitors"
	desc = "Watch over the station's radio network."
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/command_consoles)
	designs = list(
		/datum/design/circuit/comm_monitor,
		/datum/design/circuit/comm_server,
		/datum/design/circuit/comm_traffic
	)

/decl/tech_node/department_cartridges
	name = "Department Cartridges"
	desc = "PDA software for each department."
	category = /decl/tech_category/computers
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
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/pdas)
	designs = list(
		/datum/design/paicard
	)

/decl/tech_node/message_monitors
	name = "Message Monitors"
	desc = "Read the station's messages."
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/telecoms_monitors)
	designs = list(
		/datum/design/circuit/message_monitor
	)

/decl/tech_node/command_cartridges
	name = "Command Cartridges"
	desc = "PDA software for heads of staff."
	category = /decl/tech_category/computers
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
	category = /decl/tech_category/computers
	parents = list(/decl/tech_node/department_cartridges)
	designs = list(
		/datum/design/pda_cartridge/clown,
		/datum/design/pda_cartridge/mime
	)

/decl/tech_node/arcade_machines
	name = "Arcade Machines"
	desc = "For morale."
	category = /decl/tech_category/computers
	starts_unlocked = TRUE
	designs = list(
		/datum/design/circuit/arcademachine
	)