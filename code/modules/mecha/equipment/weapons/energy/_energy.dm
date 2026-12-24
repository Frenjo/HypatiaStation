/obj/item/mecha_equipment/weapon/energy
	name = "general energy weapon"
	auto_rearm = 1

// Taser
/obj/item/mecha_equipment/weapon/energy/taser
	name = "PBT \"Pacifier\" mounted taser"
	desc = "A weapon for combat exosuits. Shoots non-lethal stunning electrodes."
	icon_state = "taser"

	matter_amounts = /datum/design/mechfab/equipment/weapon/taser::materials
	origin_tech = /datum/design/mechfab/equipment/weapon/taser::req_tech

	equip_cooldown = 0.8 SECONDS
	energy_drain = 20

	projectile = /obj/projectile/energy/electrode
	fire_sound = 'sound/weapons/gun/taser.ogg'

/obj/item/mecha_equipment/weapon/energy/taser/action(atom/target)
	var/datum/component/taser_wire/wires = get_component(/datum/component/taser_wire)
	if(isnotnull(wires))
		wires.try_let_go(chassis.occupant, target)
		return FALSE
	return ..()

/obj/item/mecha_equipment/weapon/energy/taser/keep_tasing(atom/movable/shooter, seconds)
	return isnotnull(chassis) && chassis.occupant == shooter && chassis.use_power(energy_drain * TASER_POWER_USE * seconds)

// Pulse
/obj/item/mecha_equipment/weapon/energy/pulse
	name = "eZ-13 mk2 heavy pulse rifle"
	desc = "A weapon for combat exosuits. Shoots powerful, destructive pulse beams."
	icon_state = "pulse"

	origin_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 6, /decl/tech/power_storage = 4)
	projectile = /obj/projectile/energy/beam/pulse/heavy
	fire_mode = GUN_MODE_BEAM

	equip_cooldown = 3 SECONDS
	energy_drain = 120

	fire_sound = 'sound/weapons/gun/marauder.ogg'

/obj/projectile/energy/beam/pulse/heavy
	name = "heavy pulse"
	icon_state = "pulse1_bl"

	damage = 100

	beam_name = "heavy pulse"

	penetrating = 1