/obj/item/gun/energy/taser
	name = "taser gun"
	desc = "A small, low capacity gun used for non-lethal takedowns."
	icon_state = "taser"
	item_state = null	//so the human update icon uses the icon_state instead.

	cell_type = /obj/item/cell/crap

	fire_modes = list(/decl/fire_mode/energy/stun)

/obj/item/gun/energy/taser/robot
	cell_type = /obj/item/cell/secborg
	self_charging = TRUE

/obj/item/gun/energy/stunrevolver
	name = "stun revolver"
	desc = "A high-tech revolver that fires stun cartridges. The stun cartridges can be recharged using a conventional energy weapon recharger."
	icon_state = "stunrevolver"

	matter_amounts = /datum/design/weapon/stunrevolver::materials
	origin_tech = /datum/design/weapon/stunrevolver::req_tech

	fire_modes = list(/decl/fire_mode/energy/stun/revolver)

/obj/item/gun/energy/disabler
	name = "disabler"
	desc = "A non-lethal self-defence weapon that exhausts organic targets, weakening them until they collapse."
	icon_state = "disabler"

	matter_amounts = /datum/design/weapon/disabler::materials
	origin_tech = /datum/design/weapon/disabler::req_tech

	fire_modes = list(/decl/fire_mode/energy/disable)

/obj/item/gun/energy/disabler/robot
	cell_type = /obj/item/cell/secborg
	self_charging = TRUE

/obj/item/gun/energy/crossbow
	name = "mini energy-crossbow"
	desc = "A weapon favored by many of the syndicates stealth specialists."
	icon_state = "crossbow"
	item_state = "crossbow"

	w_class = WEIGHT_CLASS_SMALL
	origin_tech = alist(/decl/tech/magnets = 2, /decl/tech/combat = 2, /decl/tech/syndicate = 5)

	silenced = TRUE

	cell_type = /obj/item/cell/crap

	fire_modes = list(/decl/fire_mode/energy/bolt)

	self_charging = TRUE
	recharge_time = 0.4 SECONDS

/obj/item/gun/energy/crossbow/update_icon()
	return

/obj/item/gun/energy/crossbow/largecrossbow
	name = "Energy Crossbow"
	desc = "A weapon favored by Syndicate infiltration teams."

	w_class = WEIGHT_CLASS_BULKY
	//matter_amounts = /datum/design/weapon/largecrossbow::materials
	//origin_tech = /datum/design/weapon/largecrossbow::req_tech

	force = 10

	fire_modes = list(/decl/fire_mode/energy/bolt/large)