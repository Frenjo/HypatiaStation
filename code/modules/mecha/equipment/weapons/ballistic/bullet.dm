// LMG
/obj/item/mecha_equipment/weapon/ballistic/lmg
	name = "\improper Ultra AC 2"
	desc = "A weapon for combat exosuits. Shoots a rapid, three shot burst."
	icon_state = "uac2"

	matter_amounts = /datum/design/mechfab/equipment/weapon/lmg::materials
	origin_tech = /datum/design/mechfab/equipment/weapon/lmg::req_tech

	equip_cooldown = 1 SECOND

	projectile = /obj/projectile/bullet/weak
	fire_sound = 'sound/weapons/gun/gunshot.ogg'
	projectiles = 300
	projectiles_per_shot = 3
	deviation = 0.3
	projectile_energy_cost = 20
	fire_cooldown = 2

// Quietus Carbine
/obj/item/mecha_equipment/weapon/ballistic/quietus
	name = "\improper S.H.H. \"Quietus\" Carbine"
	desc = "..." // Needs a proper description.
	icon_state = "quietus"

	matter_amounts = /datum/design/mechfab/equipment/weapon/quietus::materials
	origin_tech = /datum/design/mechfab/equipment/weapon/quietus::req_tech

	mecha_types = MECHA_TYPE_RETICENCE

	equip_cooldown = 1.5 SECONDS

	attaches_to_string = "the <em><i>Reticence</i></em> exosuit"

	projectile = /obj/projectile/bullet/mime
	fire_sound = 'sound/weapons/gun/gunshot_silenced.ogg'
	projectiles = 6
	projectile_energy_cost = 50

// Scattershot
/obj/item/mecha_equipment/weapon/ballistic/scattershot
	name = "\improper LBX AC 10 \"Scattershot\""
	desc = "A weapon for combat exosuits. Shoots a spread of pellets."
	icon_state = "scatter"

	matter_amounts = /datum/design/mechfab/equipment/weapon/scattershot::materials
	origin_tech = /datum/design/mechfab/equipment/weapon/scattershot::req_tech

	equip_cooldown = 2 SECONDS

	projectile = /obj/projectile/bullet/mid
	fire_sound = 'sound/weapons/gun/gunshot.ogg'
	fire_volume = 80
	projectiles = 40
	projectiles_per_shot = 4
	deviation = 0.7
	projectile_energy_cost = 25