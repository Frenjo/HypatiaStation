// Disabler
/obj/projectile/energy/beam/disabler
	name = "disabler pulse"
	icon_state = "bluespark"

	pass_flags = parent_type::pass_flags | PASS_FLAG_SWARMER

	damage_type = STAMINA
	nodamage = TRUE
	flag = "energy"
	stamina = 30

	beam_name = "disabler beam"
	beam_muzzle_type = /obj/effect/projectile/laser_omni/muzzle
	beam_tracer_type = /obj/effect/projectile/laser_omni/tracer
	beam_impact_type = /obj/effect/projectile/laser_omni/impact

/obj/projectile/energy/beam/disabler/become_beam()
	. = ..()
	// It's INTENDED that disabler BEAMS do not pass through Swarmers like pulses do, since Swarmers don't use beams!
	UNSET_PASS_FLAGS(src, PASS_FLAG_SWARMER)

// This refers to actual pulse rifle pulses.
/obj/projectile/energy/beam/pulse
	name = "pulse"
	icon_state = "u_laser"

	damage = 50

	muzzle_type = /obj/effect/projectile/pulse/muzzle

	beam_name = "pulse beam"
	beam_muzzle_type = /obj/effect/projectile/laser_pulse/muzzle
	beam_tracer_type = /obj/effect/projectile/laser_pulse/tracer
	beam_impact_type = /obj/effect/projectile/laser_pulse/impact

/obj/projectile/energy/beam/death
	name = "death pulse"
	icon_state = "heavylaser"

	damage = 60

	beam_name = "death beam"
	beam_muzzle_type = /obj/effect/projectile/laser_heavy/muzzle
	beam_tracer_type = /obj/effect/projectile/laser_heavy/tracer
	beam_impact_type = /obj/effect/projectile/laser_heavy/impact

// Emitter
/obj/projectile/energy/beam/emitter
	name = "emitter pulse"
	icon_state = "emitter"

	damage = 30

	beam_name = "emitter beam"
	beam_muzzle_type = /obj/effect/projectile/emitter/muzzle
	beam_tracer_type = /obj/effect/projectile/emitter/tracer
	beam_impact_type = /obj/effect/projectile/emitter/impact

// Sniper
/obj/projectile/energy/beam/sniper
	name = "sniper pulse"
	icon_state = "xray"

	damage = 60
	stun = 5
	weaken = 5
	stutter = 5

	beam_name = "sniper beam"
	// This needs to be changed later.
	beam_muzzle_type = /obj/effect/projectile/xray/muzzle
	beam_tracer_type = /obj/effect/projectile/xray/tracer
	beam_impact_type = /obj/effect/projectile/xray/impact

// Mindflayer
/obj/projectile/energy/beam/mindflayer
	name = "flayer ray"
	invisibility = INVISIBILITY_MAXIMUM
	muzzle_type = /obj/effect/projectile/xray/muzzle
	tracer_type = /obj/effect/projectile/xray/tracer
	impact_type = /obj/effect/projectile/xray/impact

	damage = 0
	nodamage = TRUE

	hitscan = TRUE
	has_beam_mode = FALSE // This is always a beam.

/obj/projectile/energy/beam/mindflayer/on_hit(atom/target, blocked = 0)
	if(ishuman(target))
		var/mob/living/carbon/human/M = target
		M.adjustBrainLoss(20)
		M.adjust_hallucinations(20 SECONDS)