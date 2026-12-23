/obj/projectile/energy/beam/laser
	name = "laser pulse"
	icon_state = "laser"

	damage = 25

	beam_name = "laser beam"
	beam_muzzle_type = /obj/effect/projectile/laser/muzzle
	beam_tracer_type = /obj/effect/projectile/laser/tracer
	beam_impact_type = /obj/effect/projectile/laser/impact

/obj/projectile/energy/beam/laser/heavy
	name = "heavy laser pulse"
	icon_state = "heavylaser"

	damage = 40

	beam_name = "heavy laser beam"
	beam_muzzle_type = /obj/effect/projectile/laser_heavy/muzzle
	beam_tracer_type = /obj/effect/projectile/laser_heavy/tracer
	beam_impact_type = /obj/effect/projectile/laser_heavy/impact

/obj/projectile/energy/beam/laser/heavy/death
	name = "death laser pulse"

	damage = 60

	beam_name = "death laser beam"

/obj/projectile/energy/beam/laser/practice
	damage = 0
	nodamage = TRUE

	eyeblur = 2

// Axis energy projector variants
/obj/projectile/energy/beam/laser/axis_rapid
	name = "rapid laser pulse"
	icon_state = "axis"

	damage = 10

	beam_name = "rapid laser beam"
	beam_muzzle_type = /obj/effect/projectile/axis_rapid/muzzle
	beam_tracer_type = /obj/effect/projectile/axis_rapid/tracer
	beam_impact_type = /obj/effect/projectile/axis_rapid/impact

/obj/projectile/energy/beam/laser/heavy/axis_slow
	name = "sustained laser pulse"

	damage = 45 // Does 5 more damage than a regular heavy laser.

	beam_name = "sustained laser beam"
	beam_muzzle_type = /obj/effect/projectile/axis_heavy/muzzle
	beam_tracer_type = /obj/effect/projectile/axis_heavy/tracer
	beam_impact_type = /obj/effect/projectile/axis_heavy/impact

// X-ray
/obj/projectile/energy/beam/laser/xray
	name = "xray pulse"
	icon_state = "xray"

	damage = 30

	beam_name = "xray laser beam"
	beam_muzzle_type = /obj/effect/projectile/xray/muzzle
	beam_tracer_type = /obj/effect/projectile/xray/tracer
	beam_impact_type = /obj/effect/projectile/xray/impact

/*
 * Laser Tag Projectiles
 */
/obj/projectile/energy/beam/laser/tag
	name = "lasertag pulse"

	damage = 0
	nodamage = TRUE

	beam_name = "lasertag beam"

/obj/projectile/energy/beam/laser/tag/blue
	icon_state = "bluelaser"

	beam_muzzle_type = /obj/effect/projectile/laser_blue/muzzle
	beam_tracer_type = /obj/effect/projectile/laser_blue/tracer
	beam_impact_type = /obj/effect/projectile/laser_blue/impact

/obj/projectile/energy/beam/laser/tag/blue/on_hit(atom/target, blocked = 0)
	if(ishuman(target))
		var/mob/living/carbon/human/M = target
		if(istype(M.wear_suit, /obj/item/clothing/suit/laser_tag/red))
			M.Weaken(5)
	return TRUE

/obj/projectile/energy/beam/laser/tag/red
	icon_state = "laser"

	beam_muzzle_type = /obj/effect/projectile/laser/muzzle
	beam_tracer_type = /obj/effect/projectile/laser/tracer
	beam_impact_type = /obj/effect/projectile/laser/impact

/obj/projectile/energy/beam/laser/tag/red/on_hit(atom/target, blocked = 0)
	if(ishuman(target))
		var/mob/living/carbon/human/M = target
		if(istype(M.wear_suit, /obj/item/clothing/suit/laser_tag/blue))
			M.Weaken(5)
	return TRUE

/obj/projectile/energy/beam/laser/tag/omni // A laser tag bolt that stuns EVERYONE
	icon_state = "omnilaser"

	beam_muzzle_type = /obj/effect/projectile/laser_omni/muzzle
	beam_tracer_type = /obj/effect/projectile/laser_omni/tracer
	beam_impact_type = /obj/effect/projectile/laser_omni/impact

/obj/projectile/energy/beam/laser/tag/omni/on_hit(atom/target, blocked = 0)
	if(ishuman(target))
		var/mob/living/carbon/human/M = target
		if(istype(M.wear_suit, /obj/item/clothing/suit/laser_tag/blue) || istype(M.wear_suit, /obj/item/clothing/suit/laser_tag/red))
			M.Weaken(5)
	return TRUE