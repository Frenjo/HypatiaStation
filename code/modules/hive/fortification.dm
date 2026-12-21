/*
 * Fortification
 *
 * Recovering Fortification lets engineering hivebots lay hive plating and raise hive walls with their hive builder.
 * Both are made of steel, so the crew can take them apart like the station's own.
 */
#define HIVE_PLATING_COST 1 // In sheets of steel.
#define HIVE_WALL_COST 3 // The same as what a steel wall gives back when it's taken apart.

/*
 * Hive Plating
 */
/turf/open/floor/plating/hive
	name = "hive plating"
	desc = "Plates of steel set into a frame that doesn't match the station's."
	icon = 'icons/turf/hive.dmi'
	icon_state = "hive_floor"
	icon_plating = "hive_floor"

/turf/open/floor/plating/hive/break_tile()
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/turf/open/floor/plating/hive/burn_tile()
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/*
 * Hive Wall
 */
/turf/closed/wall/hive
	name = "hive wall"
	desc = "Steel plates fitted together in a way that the station's engineers wouldn't recognise."
	icon = 'icons/turf/hive.dmi'
	icon_state = "hive0"

	material = /decl/material/steel
	icon_prefix = "hive"

/*
 * Hive Builder
 *
 * Engineering hivebots have one of these. It's filled with steel from the mainframe or silo.
 * TODO: Refactor the RCD so that what it builds, its costs and its timings are settings, then base this on it.
 */
/obj/item/hive_builder
	name = "hive builder"
	desc = "Lays hive plating and raises hive walls, or takes them back down. Use it on your mainframe or silo to fill it."
	icon = 'icons/obj/items.dmi'
	icon_state = "rcd"
	color = "#8e8e00"
	item_flags = ITEM_FLAG_NO_BLUDGEON

	var/steel = 0
	var/max_steel = 30
	var/taking_down = FALSE

/obj/item/hive_builder/get_examine_text(mob/user)
	. = ..()
	. += SPAN_INFO("It has [steel] steel left, and it's set to [get_mode_text()].")

/obj/item/hive_builder/attack_self(mob/user)
	taking_down = !taking_down
	to_chat(user, SPAN_INFO("You set \the [src] to [get_mode_text()]."))

/obj/item/hive_builder/proc/get_mode_text()
	return taking_down ? "take things down" : "build"

/obj/item/hive_builder/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	var/datum/hive/hive = user.get_hive()
	if(isnull(hive))
		return
	if(!hive.has_system(/decl/hive_system/fortification))
		to_chat(user, SPAN_WARNING("Your hive hasn't recovered Fortification."))
		return

	if(hive.is_material_store(target))
		fill(target, user, hive)
	else if(isturf(target))
		if(taking_down)
			take_down(target, user)
		else
			build(target, user)

/obj/item/hive_builder/proc/fill(atom/movable/store, mob/user, datum/hive/hive)
	if(!has_room(1, user))
		return
	var/sheets = hive.take_steel(store, user, max_steel - steel)
	if(!sheets)
		return
	steel += sheets
	to_chat(user, SPAN_INFO("You fill \the [src] using [sheets] steel. It has [steel] steel."))

/obj/item/hive_builder/proc/build(turf/place, mob/user)
	if(istype(place, /turf/open/floor/plating/hive))
		if(!can_raise_wall(place, user))
			return
		to_chat(user, SPAN_NOTICE("You start raising a hive wall."))
		if(!do_after(user, 3 SECONDS, place) || !istype(place, /turf/open/floor/plating/hive) || !can_raise_wall(place, user))
			return
		steel -= HIVE_WALL_COST
		place.ChangeTurf(/turf/closed/wall/hive)
	else if(istype(place, /turf/open/floor/plating))
		if(!has_steel(HIVE_PLATING_COST, user))
			return
		var/turf/open/floor/plating/plating = place
		steel -= HIVE_PLATING_COST
		plating.make_floor(/turf/open/floor/plating/hive)
	else
		to_chat(user, SPAN_WARNING("You can only lay hive plating on plating."))
		return
	playsound(place, 'sound/items/Deconstruct.ogg', 50, 1)

/obj/item/hive_builder/proc/can_raise_wall(turf/place, mob/user)
	if(!has_steel(HIVE_WALL_COST, user))
		return FALSE
	if(is_blocked_turf(place))
		to_chat(user, SPAN_WARNING("Something's in the way."))
		return FALSE
	return TRUE

/obj/item/hive_builder/proc/take_down(turf/place, mob/user)
	if(istype(place, /turf/closed/wall/hive))
		if(!has_room(HIVE_WALL_COST, user))
			return
		to_chat(user, SPAN_NOTICE("You start taking down \the [place]."))
		if(!do_after(user, 3 SECONDS, place) || !istype(place, /turf/closed/wall/hive) || !has_room(HIVE_WALL_COST, user))
			return
		steel += HIVE_WALL_COST
		place.ChangeTurf(/turf/open/floor/plating/hive)
	else if(istype(place, /turf/open/floor/plating/hive))
		if(!has_room(HIVE_PLATING_COST, user))
			return
		var/turf/open/floor/plating/hive/plating = place
		steel += HIVE_PLATING_COST
		plating.make_floor(/turf/open/floor/plating/metal)
	else
		to_chat(user, SPAN_WARNING("You can only take down hive plating and walls."))
		return
	playsound(place, 'sound/items/Deconstruct.ogg', 50, 1)

// Returns TRUE if we have this much steel, otherwise tells the user.
/obj/item/hive_builder/proc/has_steel(amount, mob/user)
	if(steel < amount)
		to_chat(user, SPAN_WARNING("\The [src] needs [amount] steel."))
		return FALSE
	return TRUE

// Returns TRUE if we have room for this much more steel, otherwise tells the user.
/obj/item/hive_builder/proc/has_room(amount, mob/user)
	if(steel + amount > max_steel)
		to_chat(user, SPAN_WARNING("\The [src] is full."))
		return FALSE
	return TRUE

#undef HIVE_WALL_COST
#undef HIVE_PLATING_COST