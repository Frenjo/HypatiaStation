/*
 * Fortification
 *
 * Recovering Fortification lets engineering hivebots lay hivebot plating, and build hivebot walls and doors, with their hivebot builder.
 * Plating and walls are made of steel, so the crew can take them apart like the station's own. See hivebot_door.dm for the doors.
 */
#define HIVEBOT_PLATING_COST 1 // In sheets of steel.
#define HIVEBOT_WALL_COST 3 // The same as what a steel wall gives back when it's taken apart.
#define HIVEBOT_DOOR_COST 4

// The hivebot builder's modes, in the order that it switches between them.
#define HIVEBOT_BUILDER_WALLS "build plating and walls"
#define HIVEBOT_BUILDER_DOORS "build doors"
#define HIVEBOT_BUILDER_GLASS_DOORS "build glass doors"
#define HIVEBOT_BUILDER_TAKE_DOWN "take things down"

/*
 * Hivebot Plating
 */
/turf/open/floor/plating/hivebot
	name = "hivebot plating"
	desc = "Plates of steel set into a frame that doesn't match the station's."
	icon = 'icons/turf/hivebot.dmi'
	icon_state = "hivebot_floor"
	icon_plating = "hivebot_floor"

/turf/open/floor/plating/hivebot/break_tile()
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/turf/open/floor/plating/hivebot/burn_tile()
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/*
 * Hivebot Wall
 */
/turf/closed/wall/hivebot
	name = "hivebot wall"
	desc = "Steel plates fitted together in a way that the station's engineers wouldn't recognise."
	icon = 'icons/turf/hivebot.dmi'
	icon_state = "hivebot0"

	material = /decl/material/steel
	icon_prefix = "hivebot"

/*
 * Hivebot Builder
 *
 * Engineering hivebots have one of these. It's filled with steel from the mainframe or silo.
 * TODO: Refactor the RCD so that what it builds, its costs and its timings are settings, then base this on it.
 */
/obj/item/hivebot_builder
	name = "hivebot builder"
	desc = "Lays hivebot plating and builds hivebot walls and doors, or takes them back down. Use it on your mainframe or silo to fill it."
	icon = 'icons/obj/items.dmi'
	icon_state = "rcd"
	color = "#8e8e00"
	item_flags = ITEM_FLAG_NO_BLUDGEON

	var/steel = 0
	var/max_steel = 30
	var/mode = HIVEBOT_BUILDER_WALLS

/obj/item/hivebot_builder/get_examine_text(mob/user)
	. = ..()
	. += SPAN_INFO("It has [steel] steel left, and it's set to [mode].")

/obj/item/hivebot_builder/attack_self(mob/user)
	var/static/list/modes = list(HIVEBOT_BUILDER_WALLS, HIVEBOT_BUILDER_DOORS, HIVEBOT_BUILDER_GLASS_DOORS, HIVEBOT_BUILDER_TAKE_DOWN)
	mode = next_in_list(mode, modes)
	to_chat(user, SPAN_INFO("You set \the [src] to [mode]."))

/obj/item/hivebot_builder/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	var/datum/hivebot_hive/hivebot_hive = user.get_hivebot_hive()
	if(isnull(hivebot_hive))
		return
	if(!hivebot_hive.has_system(/decl/hivebot_system/fortification))
		to_chat(user, SPAN_WARNING("Your hive hasn't recovered Fortification."))
		return

	if(hivebot_hive.is_material_store(target))
		fill(target, user, hivebot_hive)
	else if(mode != HIVEBOT_BUILDER_TAKE_DOWN)
		if(isturf(target))
			build(target, user, hivebot_hive)
	else if(istype(target, /obj/machinery/door/airlock/hivebot))
		take_down_door(target, user, hivebot_hive)
	else if(isturf(target))
		take_down(target, user)

/obj/item/hivebot_builder/proc/fill(atom/movable/store, mob/user, datum/hivebot_hive/hivebot_hive)
	if(!has_room(1, user))
		return
	var/sheets = hivebot_hive.take_steel(store, user, max_steel - steel)
	if(!sheets)
		return
	steel += sheets
	to_chat(user, SPAN_INFO("You fill \the [src] using [sheets] steel. It has [steel] steel."))

/obj/item/hivebot_builder/proc/build(turf/place, mob/user, datum/hivebot_hive/hivebot_hive)
	if(istype(place, /turf/open/floor/plating/hivebot))
		var/static/alist/door_types = alist(
			HIVEBOT_BUILDER_DOORS = /obj/machinery/door/airlock/hivebot,
			HIVEBOT_BUILDER_GLASS_DOORS = /obj/machinery/door/airlock/hivebot/glass
		)
		var/door_type = door_types[mode] // Null if we're building a wall.
		var/cost = isnull(door_type) ? HIVEBOT_WALL_COST : HIVEBOT_DOOR_COST
		if(!can_build_on(place, cost, user))
			return
		to_chat(user, SPAN_NOTICE("You start building a hivebot [isnull(door_type) ? "wall" : "door"]."))
		if(!do_after(user, 3 SECONDS, place) || !istype(place, /turf/open/floor/plating/hivebot) || !can_build_on(place, cost, user))
			return
		steel -= cost
		if(isnull(door_type))
			place.ChangeTurf(/turf/closed/wall/hivebot)
		else
			var/obj/machinery/door/airlock/hivebot/door = new door_type(place)
			door.hivebot_hive = hivebot_hive
	else if(istype(place, /turf/open/floor/plating))
		if(!has_steel(HIVEBOT_PLATING_COST, user))
			return
		var/turf/open/floor/plating/plating = place
		steel -= HIVEBOT_PLATING_COST
		plating.make_floor(/turf/open/floor/plating/hivebot)
	else
		to_chat(user, SPAN_WARNING("You can only lay hivebot plating on plating."))
		return
	playsound(place, 'sound/items/Deconstruct.ogg', 50, 1)

/obj/item/hivebot_builder/proc/can_build_on(turf/place, cost, mob/user)
	if(!has_steel(cost, user))
		return FALSE
	if(is_blocked_turf(place))
		to_chat(user, SPAN_WARNING("Something's in the way."))
		return FALSE
	return TRUE

/obj/item/hivebot_builder/proc/take_down(turf/place, mob/user)
	if(istype(place, /turf/closed/wall/hivebot))
		if(!has_room(HIVEBOT_WALL_COST, user))
			return
		to_chat(user, SPAN_NOTICE("You start taking down \the [place]."))
		if(!do_after(user, 3 SECONDS, place) || !istype(place, /turf/closed/wall/hivebot) || !has_room(HIVEBOT_WALL_COST, user))
			return
		steel += HIVEBOT_WALL_COST
		place.ChangeTurf(/turf/open/floor/plating/hivebot)
	else if(istype(place, /turf/open/floor/plating/hivebot))
		if(!has_room(HIVEBOT_PLATING_COST, user))
			return
		var/turf/open/floor/plating/hivebot/plating = place
		steel += HIVEBOT_PLATING_COST
		plating.make_floor(/turf/open/floor/plating/metal)
	else
		to_chat(user, SPAN_WARNING("You can only take down hivebot plating and walls."))
		return
	playsound(place, 'sound/items/Deconstruct.ogg', 50, 1)

// Only takes down our own hive's doors, as anybody else's have to be pried open or broken.
/obj/item/hivebot_builder/proc/take_down_door(obj/machinery/door/airlock/hivebot/door, mob/user, datum/hivebot_hive/hivebot_hive)
	if(door.hivebot_hive != hivebot_hive)
		to_chat(user, SPAN_WARNING("\The [door] doesn't belong to your hive."))
		return
	if(!has_room(HIVEBOT_DOOR_COST, user))
		return
	to_chat(user, SPAN_NOTICE("You start taking down \the [door]."))
	if(!do_after(user, 3 SECONDS, door) || GC_DESTROYED(door) || !has_room(HIVEBOT_DOOR_COST, user))
		return
	steel += HIVEBOT_DOOR_COST
	playsound(door, 'sound/items/Deconstruct.ogg', 50, 1)
	qdel(door)

// Returns TRUE if we have this much steel, otherwise tells the user.
/obj/item/hivebot_builder/proc/has_steel(amount, mob/user)
	if(steel < amount)
		to_chat(user, SPAN_WARNING("\The [src] needs [amount] steel."))
		return FALSE
	return TRUE

// Returns TRUE if we have room for this much more steel, otherwise tells the user.
/obj/item/hivebot_builder/proc/has_room(amount, mob/user)
	if(steel + amount > max_steel)
		to_chat(user, SPAN_WARNING("\The [src] is full."))
		return FALSE
	return TRUE

#undef HIVEBOT_BUILDER_TAKE_DOWN
#undef HIVEBOT_BUILDER_GLASS_DOORS
#undef HIVEBOT_BUILDER_DOORS
#undef HIVEBOT_BUILDER_WALLS

#undef HIVEBOT_DOOR_COST
#undef HIVEBOT_WALL_COST
#undef HIVEBOT_PLATING_COST