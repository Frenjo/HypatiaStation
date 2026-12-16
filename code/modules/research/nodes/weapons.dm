// Weapons
/decl/tech_node/stun_weapons
	name = "Stun Weapons"
	desc = "Stopping power without the funeral."
	category = /decl/tech_category/weapons
	designs = list(
		/datum/design/weapon/stunrevolver,
		/datum/design/weapon/stunshell
	)

/decl/tech_node/security_huds
	name = "Security HUDs"
	desc = "See someone's criminal record at a glance."
	category = /decl/tech_category/weapons
	designs = list(
		/datum/design/security_hud
	)

/decl/tech_node/chemical_sprayers
	name = "Chemical Sprayers"
	desc = "Spray a lot of chemicals at once."
	category = /decl/tech_category/weapons
	designs = list(
		/datum/design/weapon/chemsprayer
	)

/decl/tech_node/large_grenades
	name = "Large Grenades"
	desc = "Holds larger beakers."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/large_grenade
	)

/decl/tech_node/ballistics
	name = "Ballistics"
	desc = "Submachine guns and ammunition."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/smg,
		/datum/design/weapon/ammo_9mm
	)

/decl/tech_node/laser_cannons
	name = "Laser Cannons"
	desc = "Heavy laser weapons."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/stun_weapons)
	designs = list(
		/datum/design/weapon/lasercannon
	)

/decl/tech_node/rapid_syringe_guns
	name = "Rapid Syringe Guns"
	desc = "Fire several syringes quickly."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/chemical_sprayers)
	designs = list(
		/datum/design/weapon/rapidsyringe
	)

/decl/tech_node/plasma_pistols
	name = "Plasma Pistols"
	desc = "Sidearms that fire superheated plasma."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/plasmapistol
	)

/decl/tech_node/advanced_e_guns
	name = "Advanced E-Guns"
	desc = "Energy guns that recharge themselves."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/nuclear_gun
	)

/decl/tech_node/temperature_guns
	name = "Temperature Guns"
	desc = "Freeze or cook a target."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/laser_cannons)
	designs = list(
		/datum/design/weapon/temp_gun
	)

/decl/tech_node/decloners
	name = "Decloners"
	desc = "Take someone apart at a genetic level."
	category = /decl/tech_category/weapons
	parents = list(/decl/tech_node/advanced_e_guns)
	designs = list(
		/datum/design/weapon/decloner
	)

/decl/tech_node/floral_somatorays
	name = "Floral Somatorays"
	desc = "Harmless to anyone who isn't a plant."
	category = /decl/tech_category/weapons
	designs = list(
		/datum/design/weapon/flora_gun
	)