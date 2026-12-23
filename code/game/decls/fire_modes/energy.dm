/*
 * Energy Gun Fire Modes
 */
/decl/fire_mode/energy
	var/projectile_type
	var/charge_cost = 100 // How much energy each shot uses.
	var/fire_sound = 'sound/weapons/gun/taser.ogg'
	var/icon_suffix // Added to the gun's mode_icon_prefix, for guns which look different in each mode.

// Non-lethal
/decl/fire_mode/energy/stun
	name = "stun"
	projectile_type = /obj/projectile/energy/electrode
	icon_suffix = "stun"

/decl/fire_mode/energy/stun/revolver
	charge_cost = 125
	fire_sound = 'sound/weapons/gun/gunshot.ogg'

/decl/fire_mode/energy/disable
	name = "disable"
	projectile_type = /obj/projectile/energy/beam/disabler
	fire_sound = 'sound/weapons/gun/taser2.ogg'

// Lasers
/decl/fire_mode/energy/kill
	name = "kill"
	projectile_type = /obj/projectile/energy/beam/laser
	fire_sound = 'sound/weapons/gun/laser.ogg'
	icon_suffix = "kill"

/decl/fire_mode/energy/practice
	name = "practice"
	projectile_type = /obj/projectile/energy/beam/laser/practice
	fire_sound = 'sound/weapons/gun/laser.ogg'

/decl/fire_mode/energy/laser_tag
	name = "laser tag"
	fire_sound = 'sound/weapons/gun/laser.ogg'

/decl/fire_mode/energy/laser_tag/blue
	projectile_type = /obj/projectile/energy/beam/laser/tag/blue

/decl/fire_mode/energy/laser_tag/red
	projectile_type = /obj/projectile/energy/beam/laser/tag/red

/decl/fire_mode/energy/heavy_laser
	name = "heavy laser"
	projectile_type = /obj/projectile/energy/beam/laser/heavy
	fire_sound = 'sound/weapons/gun/lasercannonfire.ogg'

/decl/fire_mode/energy/heavy_laser/robot
	charge_cost = 250

/decl/fire_mode/energy/xray
	name = "xray"
	projectile_type = /obj/projectile/energy/beam/laser/xray
	charge_cost = 50
	fire_sound = 'sound/weapons/gun/laser3.ogg'

/decl/fire_mode/energy/sniper
	name = "sniper"
	projectile_type = /obj/projectile/energy/beam/sniper
	charge_cost = 250
	fire_sound = 'sound/weapons/gun/marauder.ogg'

/decl/fire_mode/energy/destroy
	name = "DESTROY"
	projectile_type = /obj/projectile/energy/beam/pulse
	charge_cost = 200
	fire_sound = 'sound/weapons/gun/pulse.ogg'

// Floral somatoray
/decl/fire_mode/energy/mutate_plants
	name = "induce mutations"
	projectile_type = /obj/projectile/energy/floramut
	fire_sound = 'sound/effects/stealthoff.ogg'
	icon_suffix = "mut"

/decl/fire_mode/energy/increase_yield
	name = "increase yield"
	projectile_type = /obj/projectile/energy/florayield
	fire_sound = 'sound/effects/stealthoff.ogg'
	icon_suffix = "yield"

// Wizard staves
/decl/fire_mode/energy/change
	name = "change"
	projectile_type = /obj/projectile/change
	charge_cost = 200
	fire_sound = 'sound/weapons/gun/emitter.ogg'

/decl/fire_mode/energy/animate
	name = "animate"
	projectile_type = /obj/projectile/animate
	fire_sound = 'sound/weapons/gun/emitter.ogg'

/decl/fire_mode/energy/forcebolt
	name = "forcebolt"
	projectile_type = /obj/projectile/forcebolt
	charge_cost = 200
	fire_sound = 'sound/weapons/gun/emitter.ogg'

// Everything else
/decl/fire_mode/energy/ion
	name = "ion"
	projectile_type = /obj/projectile/ion
	fire_sound = 'sound/weapons/gun/laser.ogg'

/decl/fire_mode/energy/declone
	name = "declone"
	projectile_type = /obj/projectile/energy/declone
	fire_sound = 'sound/weapons/gun/pulse3.ogg'

// The gun changes how much energy this uses, depending on its temperature.
/decl/fire_mode/energy/temperature
	name = "temperature"
	projectile_type = /obj/projectile/temp
	fire_sound = 'sound/weapons/gun/pulse3.ogg'

/decl/fire_mode/energy/plasma
	name = "plasma"
	projectile_type = /obj/projectile/energy/plasma
	fire_sound = 'sound/effects/stealthoff.ogg'

/decl/fire_mode/energy/mind_flay
	name = "mind flay"
	projectile_type = /obj/projectile/energy/beam/mindflayer
	fire_sound = 'sound/weapons/gun/laser.ogg'

/decl/fire_mode/energy/meteor
	name = "meteor"
	projectile_type = /obj/projectile/meteor

/decl/fire_mode/energy/bolt
	name = "bolt"
	projectile_type = /obj/projectile/energy/bolt
	fire_sound = 'sound/weapons/melee/genhit.ogg'

/decl/fire_mode/energy/bolt/large
	projectile_type = /obj/projectile/energy/bolt/large

/decl/fire_mode/energy/sonic
	name = "sonic"
	projectile_type = /obj/projectile/energy/sonic
	fire_sound = 'sound/effects/basscannon.ogg'