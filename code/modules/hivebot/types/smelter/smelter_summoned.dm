/*
 * Summoned Smelter Hivebots
 *
 * Walking furnaces which can be told to mine. They dig up whatever they're pointed at and any ore close to it, smelt it on the spot,
 * then carry the sheets to the hive's stores. Their furnaces are only lit while they've got something to do.
 */
#define SMELTER_DIG_TIME (8 SECONDS)
#define SMELTER_MINING_RANGE 7 // How far from the first rock they'll look for more ore.
#define SMELTER_PATH_LENGTH 30 // How far they'll walk to get to it.
#define SMELTER_CARRY_AMOUNT (10 MATERIAL_SHEETS) // How much they gather before they take it to a store.

/mob/living/simple/hostile/hivebot/summoned/smelter
	name = "smelter hivebot"
	desc = "A small, battered robot with an ember furnace in its chest. It doesn't seem interested in you."
	icon_state = "smelter"
	icon_living = "smelter"

	attacktext = "burns"
	melee_damage_type = BURN
	maxbodytemp = INFINITY

	burst_shots = 4
	shot_spread = 22
	shooting_range = 4

	kind_name = "Smelter"
	ui_desc = "Slow, but it digs up ore and smelts it for the hive."
	summon_amount = 1
	summon_limit = 2

	pick_replies = list(
		"Furnace: lit.",
		"Temperature: high.",
		"Ore: required.",
		"Slag: ejected.",
		"Fuel: loaded."
	)

	var/is_furnace_lit = FALSE
	var/turf/mining_start = null // The first rock that we were told to mine.
	var/turf/closed/rock/digging_rock = null
	var/dig_end_time = 0
	var/is_delivering = FALSE
	var/alist/carried_materials = alist() // What we've smelted, in cm3.

/mob/living/simple/hostile/hivebot/summoned/smelter/Destroy()
	mining_start = null
	digging_rock = null
	return ..()

/mob/living/simple/hostile/hivebot/summoned/smelter/add_ranged_attacker()
	add_component(/datum/component/ranged_attacker/hivebot/slag, burst_shots, shot_spread)

/mob/living/simple/hostile/hivebot/summoned/smelter/fire_act()
	return // We're a furnace.

/mob/living/simple/hostile/hivebot/summoned/smelter/Life()
	. = ..()
	if(. && !GC_DESTROYED(src))
		update_furnace()

/mob/living/simple/hostile/hivebot/summoned/smelter/drop_loot(gibbed)
	..()
	drop_materials()

/mob/living/simple/hostile/hivebot/summoned/smelter/give_order(decl/hivebot_order/new_order, atom/new_target = null)
	. = ..()
	digging_rock = null
	is_delivering = FALSE
	if(istype(new_order, /decl/hivebot_order/mine))
		mining_start = new_target
	else
		mining_start = null
		drop_materials()

/*
 * The Furnace
 */
/mob/living/simple/hostile/hivebot/summoned/smelter/get_overlay_states()
	return list(is_furnace_lit ? "eyes-[icon_state]" : "eyes-[icon_state]-cold", "tools-[icon_state]")

// Our furnace is only lit while we're digging or carrying something, so that everybody can see whether we're busy.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/update_furnace()
	var/should_be_lit = isnotnull(digging_rock) || length(carried_materials)
	if(is_furnace_lit == should_be_lit)
		return
	remove_overlay(get_overlay_states())
	is_furnace_lit = should_be_lit
	add_hivebot_overlays()

/*
 * Mining
 */
// Returns TRUE if we can dig a rock out. We leave anything that the hive can't store, or that has something buried in it.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/can_mine(turf/closed/rock/rock)
	return hivebot_hive?.can_mine_rock(rock)

/datum/hivebot_hive/proc/can_mine_rock(turf/closed/rock/rock)
	if(!istype(rock) || length(rock.finds) || isnotnull(rock.artifact_find))
		return FALSE
	return isnull(rock.ore) || isnotnull(ore_materials[rock.ore.item_path])

// Returns the closest ore to us that we can get to, out of everything that's near the first rock we were given.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/find_ore()
	RETURN_TYPE(/turf/closed/rock)

	var/nearest_distance = INFINITY
	for(var/turf/closed/rock/rock in range(SMELTER_MINING_RANGE, mining_start))
		var/distance = get_dist(src, rock)
		if(isnull(rock.ore) || distance >= nearest_distance || !can_mine(rock) || is_somebody_mining(rock) || !can_get_to(rock))
			continue
		nearest_distance = distance
		. = rock

// Returns TRUE if another smelter is already on its way to a rock.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/is_somebody_mining(turf/closed/rock/rock)
	for(var/mob/living/simple/hostile/hivebot/summoned/smelter/other in hivebot_hive.summoned)
		if(other != src && other.order_target == rock)
			return TRUE
	return FALSE

/mob/living/simple/hostile/hivebot/summoned/smelter/proc/can_get_to(turf/closed/rock/rock)
	for(var/direction in GLOBL.cardinal)
		if(isopenturf(get_step(rock, direction))) // Most rock is surrounded by more of it, so this saves looking for a way there.
			return isnotnull(find_path(rock, 1, SMELTER_PATH_LENGTH, FALSE))
	return FALSE

// Spends some time digging a rock out, or walks over to it first.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/mine(turf/closed/rock/rock)
	if(!Adjacent(rock))
		digging_rock = null
		travel_to(rock, 1)
		return
	path.Cut()
	is_stuck = FALSE
	set_dir(get_dir(src, rock))
	if(digging_rock != rock)
		digging_rock = rock
		dig_end_time = world.time + SMELTER_DIG_TIME
	if(world.time < dig_end_time)
		playsound(src, 'sound/items/Welder.ogg', 25, 1)
		return
	digging_rock = null
	dig_out(rock)

// Digs a rock out and smelts its ore, so none of it's left on the floor.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/dig_out(turf/closed/rock/rock)
	if(isnotnull(rock.ore))
		var/sheets = rock.ore.result_amount - rock.mined_ore
		if(sheets > 0)
			carried_materials[hivebot_hive.ore_materials[rock.ore.item_path]] += sheets MATERIAL_SHEETS
		rock.mined_ore = rock.ore.result_amount
	rock.get_drilled()

/*
 * Delivering
 */
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/get_carried_amount()
	. = 0
	for(var/material_type, amount in carried_materials)
		. += amount

// Returns whichever of the hive's stores is closest to us, or null if there aren't any here.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/get_nearest_store()
	RETURN_TYPE(/atom/movable)

	var/list/atom/movable/stores = hivebot_hive.get_online_structures(/obj/machinery/hivebot/silo)
	if(isnotnull(hivebot_hive.mainframe))
		stores += hivebot_hive.mainframe
	var/nearest_distance = INFINITY
	for_no_type_check(var/atom/movable/store, stores)
		var/distance = get_dist(src, store)
		if(store.z == z && distance < nearest_distance)
			nearest_distance = distance
			. = store

// Takes everything that we're carrying to a store. Anything that there isn't room for is left beside it.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/deliver_materials()
	var/atom/movable/store = get_nearest_store()
	if(isnotnull(store) && !Adjacent(store))
		travel_to(GET_TURF(store), 1)
		return
	path.Cut()
	is_stuck = FALSE
	is_delivering = FALSE
	if(isnull(store))
		drop_materials()
		return
	hivebot_hive.refund_materials(carried_materials, store)
	carried_materials = alist()
	visible_message(SPAN_INFO("\The [src] unloads some sheets into \the [store]."))

// Leaves everything that we're carrying on the floor.
/mob/living/simple/hostile/hivebot/summoned/smelter/proc/drop_materials()
	for(var/material_type, amount in carried_materials)
		var/decl/material/material = material_type
		var/sheet_path = material::sheet_path
		new sheet_path(GET_TURF(src), floor(amount / material::per_unit))
	carried_materials = alist()

/*
 * The Mine Order
 *
 * Only smelters can follow this, and it's only for rock.
 */
/decl/hivebot_order/mine
	name = "Mine"
	icon = 'icons/obj/items.dmi'
	icon_state = "pickaxe"

	replies = list(
		"Mining.",
		"Deposit: marked.",
		"Excavation: started.",
		"Smelting: queued.",
		"Ore: located."
	)

/decl/hivebot_order/mine/is_offered(datum/hivebot_hive/hivebot_hive)
	return isnotnull(locate(/mob/living/simple/hostile/hivebot/summoned/smelter) in hivebot_hive?.mainframe?.picked_summoned)

/decl/hivebot_order/mine/can_target(datum/hivebot_hive/hivebot_hive, atom/target)
	return hivebot_hive.can_mine_rock(target)

/decl/hivebot_order/mine/can_give_to(mob/living/simple/hostile/hivebot/summoned/hivebot)
	return istype(hivebot, /mob/living/simple/hostile/hivebot/summoned/smelter)

/decl/hivebot_order/mine/carry_out(mob/living/simple/hostile/hivebot/summoned/smelter/smelter)
	if(smelter.is_delivering)
		smelter.deliver_materials()
		return

	var/is_carrying = smelter.get_carried_amount()
	if(is_carrying >= SMELTER_CARRY_AMOUNT)
		smelter.is_delivering = TRUE
	else if(!smelter.can_mine(smelter.order_target))
		var/turf/closed/rock/next_rock = smelter.find_ore()
		if(isnotnull(next_rock))
			smelter.order_target = next_rock
		else if(is_carrying)
			smelter.is_delivering = TRUE
		else // There's nothing left.
			smelter.give_order(GET_DECL_INSTANCE(/decl/hivebot_order/hold))
			return

	if(smelter.is_delivering)
		smelter.deliver_materials()
	else
		smelter.mine(smelter.order_target)

/decl/hivebot_order/mine/get_ui_status(mob/living/simple/hostile/hivebot/summoned/smelter/smelter)
	return smelter.is_delivering ? "Carrying Sheets" : "Mining"

#undef SMELTER_DIG_TIME
#undef SMELTER_MINING_RANGE
#undef SMELTER_PATH_LENGTH
#undef SMELTER_CARRY_AMOUNT