/////////////////////////////
////////// Weapons //////////
/////////////////////////////
/datum/design/weapon
	build_type = DESIGN_TYPE_PROTOLATHE
	name_prefix = "Weapon Design"

/datum/design/weapon/nuclear_gun
	name = "Advanced Energy Gun"
	desc = "An energy gun with an experimental miniaturized reactor."
	req_tech = alist(/decl/tech/materials = 5, /decl/tech/combat = 3, /decl/tech/power_storage = 3)
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS, /decl/material/uranium = 0.25 MATERIAL_SHEETS)
	reliability_base = 76
	build_path = /obj/item/gun/energy/gun/nuclear
	locked = 1

/datum/design/weapon/stunrevolver
	name = "Stun Revolver"
	desc = "The prize of the Head of Security."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 3, /decl/tech/power_storage = 2)
	materials = alist(/decl/material/steel = 2 MATERIAL_SHEETS)
	build_path = /obj/item/gun/energy/stunrevolver
	locked = 1

/datum/design/weapon/disabler
	name = "Disabler"
	desc = "A non-lethal weapon that exhausts people until they collapse."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 3, /decl/tech/power_storage = 1)
	materials = alist(/decl/material/steel = 2 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/gun/energy/disabler
	locked = 1

/datum/design/weapon/ion_rifle
	name = "Ion Rifle"
	desc = "Disables robots, exosuits and anything else electronic."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/magnets = 4, /decl/tech/combat = 4, /decl/tech/power_storage = 4)
	materials = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS,
		/decl/material/silver = 1 MATERIAL_SHEET, /decl/material/uranium = 1 MATERIAL_SHEET
	)
	build_path = /obj/item/gun/energy/ion
	locked = 1

/datum/design/weapon/lasercannon
	name = "Laser Cannon"
	desc = "A heavy duty laser cannon."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 4, /decl/tech/power_storage = 3)
	materials = alist(
		/decl/material/steel = 5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS,
		/decl/material/diamond = 1 MATERIAL_SHEET, /decl/material/uranium = 1 MATERIAL_SHEET
	)
	build_path = /obj/item/gun/energy/lasercannon
	locked = 1

/datum/design/weapon/decloner
	name = "Decloner"
	desc = "Your opponent will bubble into a messy pile of goop."
	req_tech = alist(/decl/tech/materials = 7, /decl/tech/biotech = 5, /decl/tech/combat = 8, /decl/tech/power_storage = 6)
	materials = alist(
		/decl/material/steel = 1 MATERIAL_SHEET, /decl/material/gold = 2.5 MATERIAL_SHEETS,
		/decl/material/uranium = 5 MATERIAL_SHEETS, /datum/reagent/toxin/mutagen = 40
	)
	build_path = /obj/item/gun/energy/decloner
	locked = 1

/datum/design/weapon/chemsprayer
	name = "Chem Sprayer"
	desc = "An advanced chem spraying device."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/biotech = 2, /decl/tech/engineering = 3)
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	reliability_base = 100
	build_path = /obj/item/reagent_holder/spray/chemsprayer

/datum/design/weapon/rapidsyringe
	name = "Rapid Syringe Gun"
	desc = "A gun that fires many syringes."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/biotech = 2, /decl/tech/combat = 3, /decl/tech/engineering = 3)
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/gun/syringe/rapidsyringe

/*
/datum/design/weapon/largecrossbow
	name = "Energy Crossbow"
	desc = "A weapon favoured by Syndicate infiltration teams."
	req_tech = alist(/decl/tech/materials = 5, /decl/tech/biotech = 4, /decl/tech/combat = 4, /decl/tech/engineering = 3, /decl/tech/syndicate = 3)
	materials = alist(/decl/material/steel = 5000, /decl/material/glass = 1000, /decl/material/silver = 1000, /decl/material/uranium = 1000)
	build_path = /obj/item/gun/energy/crossbow/largecrossbow
*/

/datum/design/weapon/temp_gun
	name = "Temperature Gun"
	desc = "A gun that shoots temperature bullet energythings to change temperature."//Change it if you want
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/magnets = 2, /decl/tech/combat = 3, /decl/tech/power_storage = 3)
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS, /decl/material/glass = 0.25 MATERIAL_SHEETS, /decl/material/silver = 1.5 MATERIAL_SHEETS)
	build_path = /obj/item/gun/energy/temperature
	locked = 1

/datum/design/weapon/flora_gun
	name = "Floral Somatoray"
	desc = "A tool that discharges controlled radiation which induces mutation in plant cells. Harmless to other organic life."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 3, /decl/tech/power_storage = 3)
	materials = alist(/decl/material/steel = 1 MATERIAL_SHEET, /decl/material/glass = 0.25 MATERIAL_SHEETS, /decl/material/uranium = 0.25 MATERIAL_SHEETS)
	build_path = /obj/item/gun/energy/floragun

/datum/design/weapon/large_grenade
	name = "Large Grenade"
	desc = "A grenade that affects a larger area and use larger containers."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 3)
	materials = alist(/decl/material/steel = 1.5 MATERIAL_SHEETS)
	reliability_base = 79
	build_path = /obj/item/grenade/chemical/large

/datum/design/weapon/smg
	name = "Submachine Gun"
	desc = "A lightweight, fast firing gun."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 4)
	materials = alist(/decl/material/steel = 8000, /decl/material/silver = 2000, /decl/material/diamond = 1000)
	build_path = /obj/item/gun/projectile/automatic
	locked = 1

/datum/design/weapon/ammo_9mm
	name = "Ammunition Box (9mm)"
	desc = "A box of prototype 9mm ammunition."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 4)
	materials = alist(/decl/material/steel = 1 MATERIAL_SHEET, /decl/material/silver = 100)
	build_path = /obj/item/ammo_magazine/c9mm

/datum/design/weapon/stunshell
	name = "Stun Shell"
	desc = "A stunning shell for a shotgun."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 3)
	materials = alist(/decl/material/steel = 4000)
	build_path = /obj/item/ammo_casing/shotgun/stunshell

/datum/design/weapon/plasmapistol
	name = "Plasma Pistol"
	desc = "A specialized firearm designed to fire lethal bolts of toxins."
	req_tech = alist(/decl/tech/combat = 5, /decl/tech/plasma = 4)
	materials = alist(/decl/material/steel = 5000, /decl/material/glass = 1000, /decl/material/plasma = 3000)
	build_path = /obj/item/gun/energy/toxgun