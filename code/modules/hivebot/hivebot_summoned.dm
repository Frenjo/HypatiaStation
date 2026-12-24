/*
 * Summoned Hivebots
 *
 * Small hivebots which a warp beacon calls in from elsewhere. Nobody can control them directly, so they follow orders from the mainframe
 * instead, see hivebot_orders.dm. They leave everybody alone unless the hive is attacked or they're told to attack somebody.
 */
#define SUMMONED_HELP_RANGE 7 // How close something of ours has to be for them to help it.
#define SUMMONED_CHASE_RANGE 9 // How far they'll chase somebody from wherever they're meant to be.
#define SUMMONED_MEMORY_TIME (30 SECONDS) // How long they stay angry with somebody for.
#define SUMMONED_PATH_LENGTH 120
#define SUMMONED_PATH_COOLDOWN (30 SECONDS) // How long they wait before looking for another way after they couldn't find one.
#define SUMMONED_DETOUR_COOLDOWN (10 SECONDS) // The same, but for a way around anybody who's standing on the usual one.

/mob/living/simple/hostile/hivebot/summoned
	desc = "A small, battered robot. It doesn't seem interested in you."

	wander = FALSE
	stop_automated_movement = TRUE
	destroy_surroundings = FALSE

	var/datum/hivebot_hive/hivebot_hive = null
	var/kind_name = "Basic" // What our kind is called in the mainframe's window.
	var/number = 1 // Which one of our kind we are, for telling us apart.
	var/ui_desc = "Weak, but it follows orders."

	var/has_claws = TRUE // Whether we go up to people and claw them. Otherwise we only shoot, and stay where we are once we've got a clear shot.

	var/summon_amount = 3 // How many of us come each time.
	var/summon_limit = HIVEBOT_MAX_SUMMONED // How many of our kind there can be at once.

	var/decl/hivebot_order/order = null
	var/atom/order_target = null // Whatever our order is about, such as who to follow.

	var/alist/attackers = alist() // Everybody that we're angry with, and when they last attacked us or something nearby.
	var/atom/movable/enemy = null // Whoever we're fighting at the moment.
	var/is_fighting = FALSE // Whether we had an enemy the last time that we looked, as this is all that's left if they've been destroyed since.

	var/list/turf/path = list()
	var/is_walking = FALSE
	var/is_avoiding_mobs = FALSE // Whether we're looking for a way around anybody that's standing about.
	var/is_stuck = FALSE // Whether we can't find a way to where we're going.
	var/next_path_time = 0
	var/next_detour_time = 0

/mob/living/simple/hostile/hivebot/summoned/New(loc, datum/hivebot_hive/new_hive)
	. = ..()
	order = GET_DECL_INSTANCE(/decl/hivebot_order/hold)
	new_hive?.add_summoned(src)

/mob/living/simple/hostile/hivebot/summoned/Destroy()
	hivebot_hive?.remove_summoned(src)
	order_target = null
	enemy = null
	target = null
	attackers = alist()
	path.Cut()
	return ..()

/mob/living/simple/hostile/hivebot/summoned/get_hivebot_hive()
	return hivebot_hive

/mob/living/simple/hostile/hivebot/summoned/Die()
	hivebot_hive?.tell_player(SPAN_WARNING("One of your summoned [name]s has been destroyed."))
	return ..()

/mob/living/simple/hostile/hivebot/summoned/Life()
	. = ..()
	if(!. || isnotnull(client) || GC_DESTROYED(src))
		return
	follow_order()

// We only fight whoever get_enemy() picks, instead of anybody that we can see.
/mob/living/simple/hostile/hivebot/summoned/FindTarget()
	return null

/*
 * Following Orders
 */
/mob/living/simple/hostile/hivebot/summoned/proc/give_order(decl/hivebot_order/new_order, atom/new_target = null)
	order = new_order
	order_target = new_target
	enemy = null
	pick_times.Cut()
	is_stuck = FALSE
	next_path_time = 0
	next_detour_time = 0
	is_fighting = FALSE
	path.Cut()

// Returns TRUE if we're able to do anything.
/mob/living/simple/hostile/hivebot/summoned/proc/can_act()
	return stat == CONSCIOUS && isturf(loc) && isnull(buckled) && !stunned && !weakened && !paralysis && !GC_DESTROYED(src)

/mob/living/simple/hostile/hivebot/summoned/proc/follow_order()
	if(!can_act())
		path.Cut()
		return
	var/atom/movable/last_enemy = enemy
	var/was_fighting = is_fighting
	if(!order.is_still_valid(src))
		give_order(GET_DECL_INSTANCE(/decl/hivebot_order/hold))

	enemy = get_enemy()
	is_fighting = isnotnull(enemy)
	if(was_fighting && !is_fighting && has_fallen(last_enemy))
		report(HIVEBOT_REPORT_CLEARED)
	if(isnotnull(enemy))
		if(!is_in_position())
			shoot_enemy()
			if(!Adjacent(enemy))
				travel_to(GET_TURF(enemy), ismob(enemy) ? 0 : 1, SUMMONED_CHASE_RANGE * 3)
			return
		path.Cut()
		is_stuck = FALSE
		target = enemy
		set_dir(get_dir(src, enemy))
		if(has_claws)
			AttackingTarget()
		else
			shoot_enemy()
		return

	if(order.is_done(src))
		path.Cut()
		is_stuck = FALSE
	else
		travel_to(GET_TURF(order_target), order.travel_distance)

/*
 * Fighting
 */
// Returns whoever we should be fighting, or null if there's nobody.
/mob/living/simple/hostile/hivebot/summoned/proc/get_enemy()
	RETURN_TYPE(/atom/movable)

	. = order.get_ordered_enemy(src)
	if(isnotnull(.))
		return

	var/alist/remembered = alist()
	var/nearest_distance = INFINITY
	for(var/mob/living/attacker, attack_time in attackers)
		if(GC_DESTROYED(attacker) || world.time - attack_time > SUMMONED_MEMORY_TIME || !can_attack(attacker))
			continue
		remembered[attacker] = attack_time
		var/atom/movable/body = ismecha(attacker.loc) ? attacker.loc : attacker // We fight their exosuit for as long as they're inside of it.
		var/distance = get_dist(src, body)
		if(body.z != z || distance >= nearest_distance || !can_go_after(body))
			continue
		nearest_distance = distance
		. = body
	attackers = remembered

// Returns TRUE if somebody that we were fighting can't fight any more, instead of only having got away. They're null if they've been destroyed.
/mob/living/simple/hostile/hivebot/summoned/proc/has_fallen(atom/movable/last_enemy)
	if(isnull(last_enemy))
		return TRUE
	var/obj/mecha/mecha = last_enemy
	var/mob/living/victim = istype(mecha) ? mecha.occupant : last_enemy
	return isnotnull(victim) && victim.stat != CONSCIOUS

// Returns TRUE if we don't need to get any closer to our enemy.
/mob/living/simple/hostile/hivebot/summoned/proc/is_in_position()
	return has_claws ? Adjacent(enemy) : can_shoot_enemy()

// Returns TRUE if we can fight somebody without leaving whatever we're meant to be doing.
/mob/living/simple/hostile/hivebot/summoned/proc/can_go_after(atom/movable/attacker)
	if(Adjacent(attacker))
		return TRUE
	return order.can_chase && get_dist(order_target || src, attacker) <= SUMMONED_CHASE_RANGE

/mob/living/simple/hostile/hivebot/summoned/proc/remember_attacker(mob/living/attacker)
	attackers[attacker] = world.time

// Makes our summoned hivebots go after somebody who's attacked one of them, or something of ours that they're close to.
/datum/hivebot_hive/proc/call_for_help(atom/thing, mob/living/attacker)
	if(!istype(attacker) || !is_outsider(attacker))
		return
	var/mob/living/simple/hostile/hivebot/summoned/victim = thing
	if(istype(victim))
		victim.report(HIVEBOT_REPORT_ATTACKED)
	for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, summoned)
		if(hivebot == thing || (hivebot.order.can_chase && hivebot.z == thing.z && get_dist(hivebot, thing) <= SUMMONED_HELP_RANGE))
			hivebot.remember_attacker(attacker)

/mob/living/simple/hostile/hivebot/summoned/attack_hand(mob/living/carbon/human/M)
	. = ..()
	if(M.a_intent == INTENT_HARM || M.a_intent == INTENT_DISARM)
		hivebot_hive?.call_for_help(src, M)

/mob/living/simple/hostile/hivebot/summoned/attacked_by(obj/item/I, mob/living/user, def_zone)
	. = ..()
	if(I.force)
		hivebot_hive?.call_for_help(src, user)

/mob/living/simple/hostile/hivebot/summoned/bullet_act(obj/projectile/bullet, def_zone)
	var/mob/firer = bullet?.firer
	. = ..()
	hivebot_hive?.call_for_help(src, firer)

/mob/living/simple/hostile/hivebot/summoned/take_animal_damage(mob/living/attacker, damage)
	. = ..()
	hivebot_hive?.call_for_help(src, attacker)

// Full hivebots and mainframes get help in the same way. Nobody else has a hive to call.
/mob/living/silicon/attacked_by(obj/item/I, mob/living/user, def_zone)
	. = ..()
	if(I.force)
		get_hivebot_hive()?.call_for_help(src, user)

/mob/living/silicon/bullet_act(obj/projectile/bullet, def_zone)
	var/mob/firer = bullet.firer
	. = ..()
	get_hivebot_hive()?.call_for_help(src, firer)

/mob/living/silicon/take_animal_damage(mob/living/attacker, damage)
	. = ..()
	get_hivebot_hive()?.call_for_help(src, attacker)

/*
 * Moving
 *
 * They open the hive's own doors, but anything else that's closed is in their way. They never push past anybody, including each other.
 */
// Returns TRUE if a mob that we have to go around is standing somewhere. Any of our own who are walking should be gone before we get there.
/mob/living/simple/hostile/hivebot/summoned/proc/is_blocked_by_mob(turf/place, include_walking = FALSE)
	for(var/mob/living/other in place)
		if(other == src || !other.density)
			continue
		if(include_walking)
			return TRUE
		if(other == enemy || other == order_target)
			continue
		var/mob/living/simple/hostile/hivebot/summoned/hivebot = other
		if(!istype(hivebot) || !hivebot.is_walking)
			return TRUE
	return FALSE

// Starts walking to somewhere, unless we're already on our way there.
/mob/living/simple/hostile/hivebot/summoned/proc/travel_to(turf/destination, distance = 0, max_length = SUMMONED_PATH_LENGTH)
	if(length(path))
		var/turf/path_end = path[length(path)]
		if(path_end.z == destination?.z && get_dist(path_end, destination) <= distance)
			walk_path() // Something might have stopped us partway.
			return
	path.Cut()
	if(world.time < next_path_time)
		return
	if(!distance && is_blocked_by_mob(destination)) // We wait beside it instead.
		distance = 1
		order.on_blocked(src)

	var/list/turf/new_path = null
	if(destination?.z == z)
		new_path = find_path(destination, distance, max_length, FALSE)
	if(world.time >= next_detour_time)
		for_no_type_check(var/turf/place, new_path)
			if(!is_blocked_by_mob(place))
				continue
			var/list/turf/detour = find_path(destination, distance, max_length, TRUE)
			if(isnull(detour)) // There's no way around them, so we go as far as we can and wait for them to move.
				next_detour_time = world.time + SUMMONED_DETOUR_COOLDOWN
			else
				new_path = detour
			break
	var/was_stuck = is_stuck
	is_stuck = isnull(new_path)
	if(is_stuck)
		if(!was_stuck)
			report(HIVEBOT_REPORT_STUCK)
		next_path_time = world.time + SUMMONED_PATH_COOLDOWN
		return
	path = new_path
	path.Cut(1, 2) // The first one is where we are now.
	walk_path()

/mob/living/simple/hostile/hivebot/summoned/proc/find_path(turf/destination, distance, max_length, avoid_mobs)
	RETURN_TYPE(/list/turf)

	is_avoiding_mobs = avoid_mobs
	return AStar(loc, destination, /turf/proc/get_summoned_hivebot_steps, /turf/proc/Distance, 0, max_length, distance, id = src)

/mob/living/simple/hostile/hivebot/summoned/proc/walk_path()
	set waitfor = FALSE

	if(is_walking)
		return
	is_walking = TRUE
	var/waits = 0
	while(length(path) && can_act())
		var/turf/next_turf = path[1]
		var/obj/machinery/door/airlock/hivebot/door = locate() in next_turf
		if(door?.density && door.allowed(src))
			door.open()
		if(!length(path) || path[1] != next_turf) // We were given another order while it opened.
			continue
		if(is_blocked_by_mob(next_turf, TRUE)) // We'd push them or swap places if we bumped into them.
			if(++waits > 3)
				order.on_blocked(src)
				path.Cut()
				break
			sleep(move_to_delay)
			continue
		waits = 0
		if(!Adjacent(next_turf) || !Move(next_turf, get_dir(loc, next_turf))) // Something's moved into our way since, or moved us.
			path.Cut()
			break
		if(length(path))
			path.Cut(1, 2)
		if(isnotnull(enemy) && is_in_position())
			path.Cut()
		sleep(move_to_delay)
	is_walking = FALSE

// Returns the turfs beside us that a summoned hivebot could walk to.
/turf/proc/get_summoned_hivebot_steps(mob/living/simple/hostile/hivebot/summoned/hivebot)
	RETURN_TYPE(/list/turf)

	. = list()
	var/has_door = hivebot.can_use_door_in(src)
	for(var/direction in GLOBL.cardinal)
		var/turf/open/next_turf = get_step(src, direction)
		if(!istype(next_turf) || next_turf.density)
			continue
		if(hivebot.is_avoiding_mobs && hivebot.is_blocked_by_mob(next_turf))
			continue
		if(hivebot.can_use_door_in(next_turf) || (!TurfBlockedNonWindow(next_turf) && (has_door || !LinkBlocked(src, next_turf))))
			. += next_turf

/mob/living/simple/hostile/hivebot/summoned/proc/can_use_door_in(turf/place)
	var/obj/machinery/door/airlock/hivebot/door = locate() in place
	return door?.allowed(src)

/*
 * Shooting
 *
 * Armed and rapid ones only shoot, from wherever they've got a clear shot. Strong ones shoot on their way over to somebody, then claw them.
 */
// Shoots at our enemy, if we're able to.
/mob/living/simple/hostile/hivebot/summoned/proc/shoot_enemy()
	if(!can_shoot_enemy())
		return
	GET_COMPONENT(ranged_attacker, /datum/component/ranged_attacker)
	ranged_attacker.attack(enemy)

// Returns TRUE if we've got a gun and nothing's stopping us from shooting our enemy, even if it isn't ready to fire yet.
/mob/living/simple/hostile/hivebot/summoned/proc/can_shoot_enemy()
	return burst_shots && (enemy in list_targets(HIVEBOT_SHOOTING_RANGE)) && has_clear_shot()

// Returns FALSE if we could hit somebody that we aren't angry with. Hostile hives don't care.
/mob/living/simple/hostile/hivebot/summoned/proc/has_clear_shot()
	if(hivebot_hive?.is_hostile)
		return TRUE
	var/enemy_angle = Get_Angle(src, enemy)
	for(var/atom/movable/thing in list_targets())
		if(thing == enemy)
			continue
		var/obj/mecha/mecha = thing
		var/mob/living/bystander = istype(mecha) ? mecha.occupant : thing
		if(!istype(bystander) || bystander == src || (bystander in attackers) || bystander.stat == DEAD || (isnotnull(hivebot_hive) && !hivebot_hive.is_outsider(bystander)))
			continue
		var/distance = get_dist(src, thing)
		if(!distance)
			return FALSE
		var/difference = abs(Get_Angle(src, thing) - enemy_angle)
		// The closer they are, the more of our view they take up.
		if(min(difference, 360 - difference) <= shot_spread + arctan(1 / distance))
			return FALSE
	return TRUE

/*
 * The Other Kinds
 */
/mob/living/simple/hostile/hivebot/summoned/armed
	name = "armed hivebot"
	desc = "A small, battered robot with a gun on the end of each arm. It doesn't seem interested in you."
	icon_state = "armed"
	icon_living = "armed"
	icon_dead = "armed"

	burst_shots = /mob/living/simple/hostile/hivebot/range::burst_shots
	shot_spread = /mob/living/simple/hostile/hivebot/range::shot_spread
	has_claws = FALSE

	ui_desc = "Weak and a bad shot, but it follows orders."
	kind_name = "Armed"
	summon_amount = 2
	summon_limit = 4

/mob/living/simple/hostile/hivebot/summoned/rapid
	name = "rapid hivebot"
	desc = "A small, battered robot with a rapid-fire gun on the end of each arm. It doesn't seem interested in you."
	icon_state = "rapid"
	icon_living = "rapid"
	icon_dead = "rapid"

	burst_shots = /mob/living/simple/hostile/hivebot/rapid::burst_shots
	shot_spread = /mob/living/simple/hostile/hivebot/rapid::shot_spread
	has_claws = FALSE

	ui_desc = "Weak, and it sprays bullets everywhere, but it follows orders."
	kind_name = "Rapid"
	summon_amount = 1
	summon_limit = 2

/mob/living/simple/hostile/hivebot/summoned/strong
	name = "strong hivebot"
	desc = "A bulky, battered robot with heavy claws. It doesn't seem interested in you."
	icon_state = "strong"
	icon_living = "strong"
	icon_dead = "strong"
	health = /mob/living/simple/hostile/hivebot/strong::health
	maxHealth = /mob/living/simple/hostile/hivebot/strong::maxHealth
	melee_damage_lower = /mob/living/simple/hostile/hivebot/strong::melee_damage_lower
	melee_damage_upper = /mob/living/simple/hostile/hivebot/strong::melee_damage_upper
	move_to_delay = /mob/living/simple/hostile/hivebot/strong::move_to_delay

	burst_shots = /mob/living/simple/hostile/hivebot/strong::burst_shots
	shot_spread = /mob/living/simple/hostile/hivebot/strong::shot_spread

	ui_desc = "Slow, but it can take a beating and follows orders."
	kind_name = "Strong"
	summon_amount = 1
	summon_limit = 2

/*
 * The Hive
 */
/datum/hivebot_hive
	var/list/mob/living/simple/hostile/hivebot/summoned/summoned = list()

// Adds a summoned hivebot next to the others of its kind, with the lowest number that none of them are using.
/datum/hivebot_hive/proc/add_summoned(mob/living/simple/hostile/hivebot/summoned/hivebot)
	hivebot.hivebot_hive = src
	hivebot.number = 1
	var/position = length(summoned) + 1
	for(var/i in 1 to length(summoned))
		var/mob/living/simple/hostile/hivebot/summoned/other = summoned[i]
		if(other.type != hivebot.type)
			continue
		if(other.number != hivebot.number) // One of them has been destroyed since.
			position = i
			break
		hivebot.number++
		position = i + 1
	summoned.Insert(position, hivebot)

// Returns how many of one kind we have.
/datum/hivebot_hive/proc/count_summoned(summoned_type)
	. = 0
	for_no_type_check(var/mob/living/simple/hostile/hivebot/summoned/hivebot, summoned)
		if(hivebot.type == summoned_type)
			.++

/datum/hivebot_hive/proc/remove_summoned(mob/living/simple/hostile/hivebot/summoned/hivebot)
	summoned.Remove(hivebot)
	hivebot.hivebot_hive = null
	mainframe?.forget_thing(hivebot)

/*
 * Our page in the mainframe's window, which looks the same as a structure's. See mainframe_ui.dm.
 */
/mob/living/simple/hostile/hivebot/summoned/proc/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	RETURN_TYPE(/alist)

	var/area/place = GET_AREA(src)
	return alist(
		"id" = "\ref[src]",
		"name" = get_label(),
		"desc" = "[ui_desc] Click on it to pick it, then on something else to give it an order.",
		"icon" = get_ui_icon(),
		"status" = get_ui_status(),
		"problem" = has_ui_problem(),
		"place" = place?.name,
		"bars" = list(get_hivebot_bar("Health", health / maxHealth * 100)),
		"parts" = list(),
		"in_range" = hivebot_hive.is_in_range(src),
		"viewed" = mainframe.viewed_thing == src
	)

// Our eyes are always on.
/mob/living/simple/hostile/hivebot/summoned/proc/get_ui_icon()
	return get_icon_css(icon, icon_state, list("eyes-[icon_state]", "tools-[icon_state]"))

/mob/living/simple/hostile/hivebot/summoned/proc/get_label()
	return "[kind_name] [number]"

/mob/living/simple/hostile/hivebot/summoned/proc/has_ui_problem()
	return is_stuck || !hivebot_hive.is_in_range(src)

/mob/living/simple/hostile/hivebot/summoned/proc/get_ui_status()
	if(!hivebot_hive.is_in_range(src))
		return "Out of Range"
	if(is_stuck)
		return "Can't Get There"
	if(isnotnull(enemy))
		return "Fighting"
	return order.get_ui_status(src)

#undef SUMMONED_HELP_RANGE
#undef SUMMONED_CHASE_RANGE
#undef SUMMONED_MEMORY_TIME
#undef SUMMONED_PATH_LENGTH
#undef SUMMONED_DETOUR_COOLDOWN
#undef SUMMONED_PATH_COOLDOWN
