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
	var/number = 1 // Which one we are, for telling us apart.
	var/ui_desc = "Weak, but it follows orders."

	var/decl/hivebot_order/order = null
	var/atom/order_target = null // Whatever our order is about, such as who to follow.

	var/alist/attackers = alist() // Everybody that we're angry with, and when they last attacked us or something nearby.
	var/atom/movable/enemy = null // Whoever we're fighting at the moment.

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
	hivebot_hive?.tell_player(SPAN_WARNING("One of your summoned hivebots has been destroyed."))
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
	is_stuck = FALSE
	next_path_time = 0
	next_detour_time = 0
	path.Cut()

// Returns TRUE if we're able to do anything.
/mob/living/simple/hostile/hivebot/summoned/proc/can_act()
	return stat == CONSCIOUS && isturf(loc) && isnull(buckled) && !stunned && !weakened && !paralysis && !GC_DESTROYED(src)

/mob/living/simple/hostile/hivebot/summoned/proc/follow_order()
	if(!can_act())
		path.Cut()
		return
	if(!order.is_still_valid(src))
		give_order(GET_DECL_INSTANCE(/decl/hivebot_order/hold))

	enemy = get_enemy()
	if(isnotnull(enemy))
		if(!Adjacent(enemy))
			shoot_enemy()
			travel_to(GET_TURF(enemy), ismob(enemy) ? 0 : 1, SUMMONED_CHASE_RANGE * 3)
			return
		path.Cut()
		is_stuck = FALSE
		target = enemy
		set_dir(get_dir(src, enemy))
		AttackingTarget()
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
	for(var/atom/movable/attacker, attack_time in attackers)
		if(GC_DESTROYED(attacker) || world.time - attack_time > SUMMONED_MEMORY_TIME || !can_attack(attacker))
			continue
		remembered[attacker] = attack_time
		var/distance = get_dist(src, attacker)
		if(attacker.z != z || distance >= nearest_distance || !can_go_after(attacker))
			continue
		nearest_distance = distance
		. = attacker
	attackers = remembered

// Returns TRUE if we can fight somebody without leaving whatever we're meant to be doing.
/mob/living/simple/hostile/hivebot/summoned/proc/can_go_after(atom/movable/attacker)
	if(Adjacent(attacker))
		return TRUE
	return order.can_chase && get_dist(order_target || src, attacker) <= SUMMONED_CHASE_RANGE

// Shoots at our enemy on our way over to them, if we've got a gun.
/mob/living/simple/hostile/hivebot/summoned/proc/shoot_enemy()
	return

/mob/living/simple/hostile/hivebot/summoned/proc/remember_attacker(mob/living/attacker)
	attackers[ismecha(attacker.loc) ? attacker.loc : attacker] = world.time

// Makes our summoned hivebots go after somebody who's attacked one of them, or something of ours that they're close to.
/datum/hivebot_hive/proc/call_for_help(atom/thing, mob/living/attacker)
	if(!istype(attacker) || !is_outsider(attacker))
		return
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
	is_stuck = isnull(new_path)
	if(is_stuck)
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
		if(isnotnull(enemy) && Adjacent(enemy))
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
 * Armed Ones
 *
 * One of each lot that's summoned has guns, which it fires while it's walking over to somebody. It claws them once it gets there.
 */
/mob/living/simple/hostile/hivebot/summoned/armed
	name = "armed hivebot"
	desc = "A small, battered robot with a gun on the end of each arm. It doesn't seem interested in you."
	icon_state = "armed"
	icon_living = "armed"
	icon_dead = "armed"

	ui_desc = "Weak and a bad shot, but it follows orders."

/mob/living/simple/hostile/hivebot/summoned/armed/add_ranged_attacker()
	add_component(/datum/component/ranged_attacker/hivebot, 6, HIVEBOT_ARMED_SPREAD)

/mob/living/simple/hostile/hivebot/summoned/armed/shoot_enemy()
	if(!(enemy in list_targets(HIVEBOT_SHOOTING_RANGE)) || !has_clear_shot())
		return
	GET_COMPONENT(ranged_attacker, /datum/component/ranged_attacker)
	ranged_attacker?.attack(enemy)

// Returns FALSE if we could hit somebody that we aren't angry with. Hostile hives don't care.
/mob/living/simple/hostile/hivebot/summoned/armed/proc/has_clear_shot()
	if(hivebot_hive?.is_hostile)
		return TRUE
	var/enemy_angle = Get_Angle(src, enemy)
	for(var/atom/movable/thing in list_targets())
		if(thing == enemy || (thing in attackers))
			continue
		var/obj/mecha/mecha = thing
		var/mob/living/bystander = istype(mecha) ? mecha.occupant : thing
		if(!istype(bystander) || bystander == src || bystander.stat == DEAD || (isnotnull(hivebot_hive) && !hivebot_hive.is_outsider(bystander)))
			continue
		var/distance = get_dist(src, thing)
		if(!distance)
			return FALSE
		var/difference = abs(Get_Angle(src, thing) - enemy_angle)
		// The closer they are, the more of our view they take up.
		if(min(difference, 360 - difference) <= HIVEBOT_ARMED_SPREAD + arctan(1 / distance))
			return FALSE
	return TRUE

/*
 * The Hive
 */
/datum/hivebot_hive
	var/list/mob/living/simple/hostile/hivebot/summoned/summoned = list()

// Adds a summoned hivebot with the lowest number that none of the others are using.
/datum/hivebot_hive/proc/add_summoned(mob/living/simple/hostile/hivebot/summoned/hivebot)
	hivebot.hivebot_hive = src
	hivebot.number = 1
	while(hivebot.number <= length(summoned) && summoned[hivebot.number].number == hivebot.number)
		hivebot.number++
	summoned.Insert(hivebot.number, hivebot)

/datum/hivebot_hive/proc/count_armed_summoned()
	. = 0
	for(var/mob/living/simple/hostile/hivebot/summoned/armed/hivebot in summoned)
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
		"icon" = get_icon_css(icon, icon_state),
		"status" = get_ui_status(),
		"problem" = has_ui_problem(),
		"place" = place?.name,
		"bars" = list(get_hivebot_bar("Health", health / maxHealth * 100)),
		"parts" = list(),
		"in_range" = hivebot_hive.is_in_range(src),
		"viewed" = mainframe.viewed_thing == src
	)

/mob/living/simple/hostile/hivebot/summoned/proc/get_label()
	return "Summoned [number]"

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
