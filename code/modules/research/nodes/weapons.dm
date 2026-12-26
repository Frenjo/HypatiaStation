// Weapons
/decl/tech_node/stun_weapons
	name = "Stun Weapons"
	desc = "Stopping power without the funeral."
	category = /decl/hierarchy/tech_category/security/weapons
	designs = list(
		/datum/design/weapon/stunrevolver,
		/datum/design/weapon/stunshell
	)

/decl/tech_node/large_grenades
	name = "Large Grenades"
	desc = "Holds larger beakers."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/large_grenade
	)

/decl/tech_node/ballistics
	name = "Ballistics"
	desc = "Submachine guns and ammunition."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/smg,
		/datum/design/weapon/ammo_9mm
	)

/decl/tech_node/laser_cannons
	name = "Laser Cannons"
	desc = "Heavy laser weapons."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/lasercannon
	)

/decl/tech_node/plasma_pistols
	name = "Plasma Pistols"
	desc = "Sidearms that fire superheated plasma."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/plasmapistol
	)

/decl/tech_node/advanced_e_guns
	name = "Advanced E-Guns"
	desc = "Energy guns that recharge themselves."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/nuclear_gun
	)

/decl/tech_node/temperature_guns
	name = "Temperature Guns"
	desc = "Freeze or cook a target."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/temp_gun
	)

/decl/tech_node/decloners
	name = "Decloners"
	desc = "Take someone apart at a genetic level."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/advanced_e_guns)
	designs = list(
		/datum/design/weapon/decloner
	)

/decl/tech_node/disablers
	name = "Disablers"
	desc = "Exhaust people instead of shocking them."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/disabler
	)

/decl/tech_node/ion_rifles
	name = "Ion Rifles"
	desc = "Disable robots and exosuits."
	category = /decl/hierarchy/tech_category/security/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/ion_rifle
	)