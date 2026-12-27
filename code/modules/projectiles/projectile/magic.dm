/*
 * Magic Projectiles
 *
 * These are fired by spells. Armour doesn't do anything against them, but shields can still block them.
 */
/obj/projectile/magic
	name = "bolt of magic"
	icon_state = "spell"

	damage = 0
	damage_type = BURN
	nodamage = TRUE
	flag = null

// Magic never misses.
/obj/projectile/magic/attack_mob(mob/living/target_mob, distance, miss_modifier)
	return ..(target_mob, distance, -INFINITY)

/*
 * Magic Missile
 *
 * This slowly follows its target, going past anybody else that's in the way.
 */
/obj/projectile/magic/missile
	name = "magic missile"
	icon_state = "magicm"

	damage = 10
	nodamage = FALSE

	speed = 0.2
	range = 20
	homing = TRUE

/obj/projectile/magic/missile/leave_tile()
	. = ..()
	if(.)
		leave_trail()

/obj/projectile/magic/missile/proc/leave_trail()
	var/obj/effect/overlay/trail = new /obj/effect/overlay(loc)
	trail.icon = 'icons/obj/wizard.dmi'
	trail.icon_state = "magicmd"
	trail.pixel_x = offset_x
	trail.pixel_y = offset_y
	QDEL_IN(trail, 5)

// Returning FALSE makes it carry on past them.
/obj/projectile/magic/missile/attack_mob(mob/living/target_mob, distance, miss_modifier)
	if(target_mob != original)
		return FALSE
	return ..()

// This doesn't use our weaken var, as robots and simple mobs ignore that.
/obj/projectile/magic/missile/on_hit(atom/target, blocked = 0)
	. = ..()
	if(!isliving(target) || (blocked >= 2 && !issilicon(target))) // Silicons always say that they've blocked everything.
		return
	var/mob/living/victim = target
	victim.Weaken(5)

/*
 * Fireball
 *
 * This explodes when it hits something, or gets close to somebody.
 */
/obj/projectile/magic/fireball
	name = "fireball"
	icon_state = "fireball"

	range = 200

/obj/projectile/magic/fireball/hit_original()
	. = ..()
	for(var/mob/living/victim in range(1, src))
		if(victim != firer && !(victim in permutated))
			Bump(victim)
			return

/obj/projectile/magic/fireball/on_impact(atom/A)
	. = ..()
	// If we've hit a wall then this is just in front of it. Somebody could also have been teleported away by their armour.
	explosion(GET_TURF(ismob(A) && get_dist(src, A) <= 1 ? A : src), -1, 1, 2, 3)