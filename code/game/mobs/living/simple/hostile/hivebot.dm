/*
 * Simple Hivebots
 *
 * They fire a lot of bullets, but don't do much with them.
 */
/obj/projectile/hivebotbullet
	name = "bullet"
	icon_state = "tracer"

	damage = 2
	quiet = TRUE

	muzzle_type = /obj/effect/projectile/bullet/muzzle
	impact_type = /obj/effect/projectile/bullet/impact

	// Which side we're on, as whoever fired us could be destroyed before we get anywhere.
	var/datum/hivebot_hive/hive = null
	var/list/factions = null

/obj/projectile/hivebotbullet/Destroy()
	hive = null
	return ..()

/obj/projectile/hivebotbullet/launch(atom/target, atom/source, atom/launcher, target_zone, spread = 0)
	var/mob/living/shooter = source
	if(istype(shooter))
		hive = shooter.get_hivebot_hive()
		factions = (shooter.factions || list()) - "neutral" // Nearly everybody has this one, so it isn't a side.
	return ..()

// We aren't on anybody's side once we've been sent back.
/obj/projectile/hivebotbullet/reflect(atom/source, spread = 0)
	hive = null
	factions = null
	return ..()

// Our shots go past anybody and anything that's on the same side as whoever fired them.
/obj/projectile/hivebotbullet/is_own_firer(atom/A)
	return ..() || is_on_our_side(A)

/obj/projectile/hivebotbullet/proc/is_on_our_side(atom/A)
	if(isnull(hive))
		var/mob/other = A
		return istype(other) && other.is_same_faction(factions)

	var/obj/machinery/hivebot/structure = A
	if(istype(structure))
		return structure.hivebot_hive == hive
	return isliving(A) && !hive.is_outsider(A)

// This goes where the shot stopped, instead of in the middle of its tile.
/obj/projectile/hivebotbullet/impact_effect()
	var/obj/effect/projectile/effect = new impact_type(GET_TURF(src))
	effect.pixel_x = pixel_x
	effect.pixel_y = pixel_y
	effect.activate()

/*
 * Fires a burst of shots all over the place, which lights us up while it lasts.
 */
/datum/component/ranged_attacker/hivebot/initialise(burst_shots, spread)
	return ..(/obj/projectile/hivebotbullet, 'sound/weapons/gun/gunshot.ogg', burst_shots, 6 SECONDS, "fire", GUN_MODE_PULSE, HIVEBOT_SHOT_DELAY, spread)

/datum/component/ranged_attacker/hivebot/perform_attack(atom/target)
	set waitfor = FALSE

	var/mob/living/parent = parent_datum
	parent.set_light(4, 2, HIVEBOT_GUNFIRE_COLOUR)
	..()
	sleep(shot_delay * burst_shots)
	if(!GC_DESTROYED(src))
		parent.set_light(0)

/datum/component/ranged_attacker/hivebot/can_keep_firing()
	var/mob/living/parent = parent_datum
	return ..() && !parent.stunned

/mob/living/simple/hostile/hivebot
	name = "hivebot"
	desc = "A small, spindly robot with claws on the ends of its arms."
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "basic"
	icon_living = "basic"
	icon_dead = "basic"
	health = 15
	maxHealth = 15
	melee_damage_lower = 2
	melee_damage_upper = 3
	attacktext = "claws"
	factions = list("hivebot")

	death_message = "blows apart!"

	min_oxy = 0
	max_tox = 0
	max_co2 = 0
	minbodytemp = 0
	speed = 4

	var/burst_shots = 0 // How many shots we fire at a time, if we've got a gun.
	var/shot_spread = 0 // How far off target each of them can be, in degrees either way.

/mob/living/simple/hostile/hivebot/New()
	. = ..()
	add_hivebot_overlays()

// Our eyes and tools are separate from the rest of our sprite, as playable hivebots don't have them while they're empty.
/mob/living/simple/hostile/hivebot/proc/add_hivebot_overlays()
	add_overlay(get_overlay_states())

/mob/living/simple/hostile/hivebot/proc/get_overlay_states()
	RETURN_TYPE(/list)

	return list("eyes-[icon_state]", "tools-[icon_state]")

/mob/living/simple/hostile/hivebot/add_ranged_attacker()
	if(burst_shots)
		add_component(/datum/component/ranged_attacker/hivebot, burst_shots, shot_spread)

/mob/living/simple/hostile/hivebot/range
	name = "armed hivebot"
	desc = "A small, spindly robot with a gun on the end of each arm."
	icon_state = "armed"
	icon_living = "armed"
	icon_dead = "armed"

	burst_shots = 6
	shot_spread = 16

/mob/living/simple/hostile/hivebot/rapid
	name = "rapid hivebot"
	desc = "A small, spindly robot with a rapid-fire gun on the end of each arm. It doesn't look like it aims them much."
	icon_state = "rapid"
	icon_living = "rapid"
	icon_dead = "rapid"

	burst_shots = 12
	shot_spread = 22

/mob/living/simple/hostile/hivebot/strong
	name = "strong hivebot"
	desc = "A bulky robot with heavy claws. It looks tough, but slow."
	icon_state = "strong"
	icon_living = "strong"
	icon_dead = "strong"
	health = 80
	maxHealth = 80
	melee_damage_lower = 8
	melee_damage_upper = 10
	move_to_delay = 6

	burst_shots = 3
	shot_spread = 12

// We'd rather claw people, so we only shoot on our way over to them.
/mob/living/simple/hostile/hivebot/strong/MoveToTarget()
	stop_automated_movement = TRUE
	if(isnull(target) || !can_attack(target))
		LoseTarget()
		return
	if(!(target in list_targets()))
		LostTarget()
		return

	go_to(target, move_to_delay)
	if(Adjacent(target))
		AttackingTarget()
	else if(get_dist(src, target) <= HIVEBOT_SHOOTING_RANGE)
		GET_COMPONENT(ranged_attacker, /datum/component/ranged_attacker)
		ranged_attacker?.attack(target)

/mob/living/simple/hostile/hivebot/Die()
	..()
	visible_message("<b>\The [src]</b> [get_death_message()]")
	new /obj/effect/decal/cleanable/blood/gibs/robot(src.loc)
	make_sparks(3, TRUE, src)
	qdel(src)
	return

// Hurts us, and stops us for a moment.
/mob/living/simple/hostile/hivebot/emp_act(severity)
	. = ..()
	adjustBruteLoss(round(rand(6, 10) / severity))
	Stun(4 - severity)
	LoseTarget()
	stop_automated_movement = TRUE

/mob/living/simple/hostile/hivebot/FindTarget()
	if(stunned)
		return null
	return ..()

/mob/living/simple/hostile/hivebot/tele	//this still needs work
	name = "Beacon"
	desc = "Some odd beacon thing"
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "hivebot_beacon-off"
	icon_living = "hivebot_beacon-off"
	health = 200
	maxHealth = 200
	status_flags = 0
	anchored = TRUE
	stop_automated_movement = TRUE

	var/bot_type = "norm" // Which kind we bring, or "norm" for a mixture of them.
	var/bot_amt = 10
	var/spawn_delay = 600
	var/turn_on = 0
	var/auto_spawn = 1

/mob/living/simple/hostile/hivebot/tele/New()
	..()
	make_smoke(5, FALSE, loc)
	visible_message("\red <B>The [src] warps in!</B>")
	playsound(src, 'sound/effects/EMPulse.ogg', 25, 1)

/mob/living/simple/hostile/hivebot/tele/add_hivebot_overlays()
	return

/mob/living/simple/hostile/hivebot/tele/Life()
	..()
	if(stat == CONSCIOUS)
		if(prob(2))//Might be a bit low, will mess with it likely
			warpbots()

/mob/living/simple/hostile/hivebot/tele/proc/warpbots()
	var/static/list/mixed_types = list(
		/mob/living/simple/hostile/hivebot,
		/mob/living/simple/hostile/hivebot/range,
		/mob/living/simple/hostile/hivebot,
		/mob/living/simple/hostile/hivebot/rapid,
		/mob/living/simple/hostile/hivebot,
		/mob/living/simple/hostile/hivebot/range,
		/mob/living/simple/hostile/hivebot,
		/mob/living/simple/hostile/hivebot/strong,
		/mob/living/simple/hostile/hivebot,
		/mob/living/simple/hostile/hivebot/range
	)

	icon_state = "hivebot_beacon"
	flick("hivebot_beacon-warp", src)
	visible_message("\red The [src] turns on!")
	while(bot_amt > 0)
		bot_amt--
		switch(bot_type)
			if("norm")
				var/new_type = mixed_types[bot_amt % length(mixed_types) + 1]
				new new_type(GET_TURF(src))
			if("basic")
				new /mob/living/simple/hostile/hivebot(GET_TURF(src))
			if("range")
				new /mob/living/simple/hostile/hivebot/range(GET_TURF(src))
			if("rapid")
				new /mob/living/simple/hostile/hivebot/rapid(GET_TURF(src))
			if("strong")
				new /mob/living/simple/hostile/hivebot/strong(GET_TURF(src))
	QDEL_IN(src, 10 SECONDS)
	return