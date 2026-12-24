/obj/projectile/energy/electrode
	name = "electrode"
	icon_state = "spark"

	damage_type = STAMINA
	nodamage = TRUE
	flag = "taser"

	range = 5
	stamina = 60 // This is for every second that the electrodes are attached.
	//Damage will be handled on the MOB side, to prevent window shattering.

	var/atom/movable/shooter = null // Whoever or whatever fired us, which stays the same even if we're reflected.

/obj/projectile/energy/electrode/launch(atom/target, atom/source, atom/launcher, target_zone, spread = 0)
	shooter = source
	return ..()

/obj/projectile/energy/electrode/on_impact(atom/A)
	. = ..()
	make_sparks(1, TRUE, src)

// Attaches our electrodes to whoever we hit, see /datum/component/taser_wire.
/obj/projectile/energy/electrode/on_hit(atom/target, blocked = 0)
	if(blocked >= 2 || stamina <= 0 || !iscarbon(target))
		return FALSE
	var/atom/movable/source = shot_from || shooter
	if(isnull(source) || isnotnull(source.get_component(/datum/component/taser_wire))) // It can only tase one person at a time.
		return FALSE

	source.add_component(/datum/component/taser_wire, target, shooter, stamina)
	return TRUE

/obj/projectile/energy/electrode/ai_turret
	stamina = 120

/obj/projectile/energy/declone
	name = "declone"
	icon_state = "declone"

	damage_type = CLONE
	nodamage = TRUE
	irradiate = 40

/obj/projectile/energy/dart
	name = "dart"
	icon_state = "toxin"

	damage = 5
	damage_type = TOX
	weaken = 5

/obj/projectile/energy/bolt
	name = "bolt"
	icon_state = "cbbolt"

	damage = 10
	damage_type = TOX
	stamina = 40
	stutter = 10

/obj/projectile/energy/bolt/large
	name = "largebolt"
	damage = 20

/obj/projectile/energy/neurotoxin
	name = "neuro"
	icon_state = "neurotoxin"

	damage = 5
	damage_type = TOX
	weaken = 5

/obj/projectile/energy/plasma
	name = "plasma bolt"
	icon_state = "energy"

	damage = 20
	damage_type = TOX
	irradiate = 20