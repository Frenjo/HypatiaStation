/datum/action/spell/targeted/projectile
	name = "Projectile"
	desc = "This spell summons projectiles which try to hit the targets."

	var/proj_icon = 'icons/obj/weapons/projectiles.dmi'
	var/proj_icon_state = "spell"
	var/proj_name = "a spell projectile"

	var/proj_trail = FALSE // Whether it leaves a trail.
	var/proj_trail_lifespan = 0
	var/proj_trail_icon = 'icons/obj/wizard.dmi'
	var/proj_trail_icon_state = "trail"

	var/proj_type = /datum/action/spell/targeted // The type of the spell which is cast on whoever this hits.
	var/datum/action/spell/hit_spell = null

	var/proj_lingering = FALSE // Whether it stays there upon hitting an obstacle, instead of disappearing.
	var/proj_homing = TRUE // Whether it follows the target.
	var/proj_insubstantial = FALSE // Whether it can pass through dense objects.
	var/proj_trigger_range = 0 // How close it has to be to the target to hit them.

	var/proj_lifespan = 15 // How many steps it takes before disappearing.
	var/proj_step_delay = 1 // How long there is between each step, lower is faster.

/datum/action/spell/targeted/projectile/New()
	. = ..()
	hit_spell = new proj_type()

/datum/action/spell/targeted/projectile/Destroy()
	QDEL_NULL(hit_spell)
	return ..()

/datum/action/spell/targeted/projectile/cast(list/targets, mob/living/user)
	for(var/destination in targets)
		fire_at(destination, user)

/datum/action/spell/targeted/projectile/proc/fire_at(atom/destination, mob/living/user)
	set waitfor = FALSE

	var/datum/action/spell/on_hit = hit_spell // We could lose this if the caster dies before it lands.
	var/obj/effect/spell_projectile/projectile = new /obj/effect/spell_projectile(user.loc, proj_name, proj_icon, proj_icon_state)
	projectile.set_dir(get_dir(projectile, destination))

	for(var/i in 1 to proj_lifespan)
		var/old_loc = projectile.loc
		if(proj_insubstantial)
			if(proj_homing)
				projectile.set_dir(get_dir(projectile, destination))
			projectile.forceMove(get_step(projectile, projectile.dir))
		else if(proj_homing)
			step_to(projectile, destination)
		else
			step(projectile, projectile.dir)
		if(GC_DESTROYED(projectile))
			return

		var/is_blocked = projectile.loc == old_loc
		var/hit = get_hit(projectile, destination, user, is_blocked)
		if(isnotnull(hit))
			on_hit.perform(list(hit), user, FALSE)
			break
		if(is_blocked && !proj_lingering)
			break

		if(proj_trail)
			projectile.leave_trail(proj_trail_icon, proj_trail_icon_state, proj_trail_lifespan)
		sleep(proj_step_delay)
		if(GC_DESTROYED(projectile))
			return

	qdel(projectile)

// Returns whatever the projectile has just hit, or null if it should keep going.
/datum/action/spell/targeted/projectile/proc/get_hit(obj/effect/spell_projectile/projectile, atom/destination, mob/living/user, is_blocked)
	return (projectile.loc in range(destination.loc, proj_trigger_range)) ? destination : null

/*
 * What a spell looks like while it's flying towards somebody.
 */
/obj/effect/spell_projectile
	density = FALSE
	opacity = FALSE

/obj/effect/spell_projectile/New(loc, new_name, new_icon, new_icon_state)
	. = ..()
	name = new_name
	icon = new_icon
	icon_state = new_icon_state

/obj/effect/spell_projectile/proc/leave_trail(trail_icon, trail_icon_state, lifespan)
	var/obj/effect/overlay/trail = new /obj/effect/overlay(loc)
	trail.icon = trail_icon
	trail.icon_state = trail_icon_state
	trail.density = FALSE
	QDEL_IN(trail, lifespan)