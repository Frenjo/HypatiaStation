/*
 * Turrets
 *
 * These hide inside of a cover until there's something to shoot, then pop up out of it.
 * Everything that they share is here, each type decides what it shoots at and what it shoots with.
 */
/obj/machinery/turret
	name = "turret"
	icon = 'icons/obj/turrets.dmi'
	icon_state = "grey_target_prism"
	density = TRUE
	anchored = TRUE
	layer = 3
	invisibility = INVISIBILITY_LEVEL_TWO // It can't be seen while it's inside its cover.

	power_usage = alist(
		USE_POWER_IDLE = 50,
		USE_POWER_ACTIVE = 300
	)

	var/health = 80
	var/enabled = TRUE // Whether it's been switched on, see is_switched_on().
	var/disabled_until = 0 // The world.time that it switches itself back on, after something like an EMP.

	var/raised = FALSE
	var/popping = FALSE // Whether it's currently on its way up or down.
	var/raised_layer = 3 // The cover is on layer 3.5.
	var/obj/machinery/turret_cover/cover = null
	var/cover_name = "pop-up turret cover"
	var/usable_through_cover = FALSE // Whether using or hitting the cover does the same to the turret inside.

	var/shot_delay = 3 SECONDS
	var/shot_power = 200 // How much power each shot uses.
	var/shot_sound = null
	var/icon_prefix = "" // Laser tag turrets are in their team's colour.

	var/datum/effect/system/spark_spread/spark_system

/obj/machinery/turret/initialise()
	. = ..()
	spark_system = new /datum/effect/system/spark_spread()
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

/obj/machinery/turret/Destroy()
	QDEL_NULL(cover)
	QDEL_NULL(spark_system)
	return ..()

/obj/machinery/turret/update_icon()
	if(stat & BROKEN)
		icon_state = "[icon_prefix]destroyed_target_prism"
	else if(!is_active())
		icon_state = "[icon_prefix]grey_target_prism"
	else if(has_orange_prism())
		icon_state = "[icon_prefix]orange_target_prism"
	else
		icon_state = "[icon_prefix]target_prism"

/obj/machinery/turret/power_change()
	if(stat & BROKEN)
		return
	if(powered())
		stat &= ~NOPOWER
		update_icon()
		return

	spawn(rand(0, 15))
		if(GC_DESTROYED(src) || powered()) // It could have come back by now.
			return
		stat |= NOPOWER
		update_icon()

/obj/machinery/turret/process()
	if(stat & BROKEN)
		return PROCESS_KILL
	if(!anchored)
		return
	if(isnull(cover))
		make_cover()
	if(is_tasing()) // We stay up until we've finished tasing somebody.
		return
	if(!is_active())
		pop_down()
		return
	process_targets()

// Called by process() for as long as it's working. This finds something to shoot, and pops the turret up or down.
/obj/machinery/turret/proc/process_targets()
	return

// Returns FALSE if it's been switched off, or if something's disabled it for now.
/obj/machinery/turret/proc/is_switched_on()
	return enabled && world.time >= disabled_until

// Returns TRUE if it's switched on, has power and isn't broken.
/obj/machinery/turret/proc/is_active()
	return is_switched_on() && !(stat & (NOPOWER | BROKEN))

// Switches it off for a while, without changing what it was set to.
/obj/machinery/turret/proc/disable_for(duration)
	disabled_until = max(disabled_until, world.time + duration)
	update_icon()

/*
 * Cover
 */
/obj/machinery/turret/proc/make_cover()
	cover = new /obj/machinery/turret_cover(loc)
	cover.name = cover_name
	cover.host = src

// Returns TRUE if it started to pop up.
/obj/machinery/turret/proc/pop_up()
	if(raised || popping || stat & BROKEN)
		return FALSE
	popping = TRUE
	invisibility = 0
	update_icon()
	move_cover("popup", "openTurretCover")
	spawn(1 SECOND)
		popping = FALSE
		if(!(stat & BROKEN))
			raised = TRUE
			layer = raised_layer
	return TRUE

// Returns TRUE if it started to pop down.
/obj/machinery/turret/proc/pop_down()
	if(!raised || popping || stat & BROKEN)
		return FALSE
	popping = TRUE
	layer = initial(layer)
	move_cover("popdown", "turretCover")
	spawn(1 SECOND)
		popping = FALSE
		if(!(stat & BROKEN))
			raised = FALSE
			invisibility = INVISIBILITY_LEVEL_TWO
	return TRUE

/obj/machinery/turret/proc/move_cover(animation, new_icon_state)
	if(isnull(cover))
		return
	flick(animation, cover)
	cover.icon_state = new_icon_state

/*
 * Shooting
 */
// Returns the type of projectile that it's currently set to shoot.
/obj/machinery/turret/proc/get_shot_type()
	return /obj/projectile/energy/electrode

/obj/machinery/turret/proc/get_shot_power()
	return shot_power

// Returns what the projectile should be aimed at. If it's a turf then it goes over anybody who's lying down.
/obj/machinery/turret/proc/get_aim_point(atom/movable/target)
	return target

// Lethal turrets usually have an orange prism instead of a blue one.
/obj/machinery/turret/proc/has_orange_prism()
	return FALSE

// Returns TRUE if it fired.
/obj/machinery/turret/proc/shoot_at(atom/movable/target)
	if(isnull(GET_TURF(src)) || isnull(GET_TURF(target)) || is_tasing())
		return FALSE
	var/obj/projectile/shot_type = get_shot_type()
	if(get_dist(src, target) > initial(shot_type.range))
		return FALSE

	if(isnotnull(shot_sound))
		playsound(src, shot_sound, 75, 1)
	use_power(get_shot_power())
	var/obj/projectile/shot = new shot_type(loc)
	shot.launch(get_aim_point(target), src)
	return TRUE

/obj/machinery/turret/keep_tasing(atom/movable/shooter, seconds)
	if(!is_active())
		return FALSE
	use_power(shot_power * TASER_POWER_USE * seconds)
	return TRUE

/*
 * Damage
 */
/obj/machinery/turret/proc/take_damage(amount)
	if(stat & BROKEN)
		return
	health -= amount
	if(health <= 0)
		die()

/obj/machinery/turret/proc/die()
	health = 0
	stat |= BROKEN
	invisibility = 0
	QDEL_NULL(cover)
	update_icon()

/obj/machinery/turret/bullet_act(obj/projectile/bullet)
	. = ..()
	if(prob(45) && bullet.damage > 0)
		spark_system.start()
	take_damage(bullet.damage)

/obj/machinery/turret/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(.)
		take_weapon_damage(W)

// This is also called when the cover is hit, as long as usable_through_cover is set.
/obj/machinery/turret/proc/take_weapon_damage(obj/item/W)
	take_damage(W.force * 0.5)