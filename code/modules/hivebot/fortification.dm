/*
 * Fortification
 *
 * Recovering Fortification lets engineering hivebots lay hivebot plating, and build hivebot walls and doors, with their hivebot builder.
 * Plating and walls are made of steel, so the crew can take them apart like the station's own. See hivebot_door.dm for the doors.
 */
#define HIVEBOT_PLATING_COST 1 // In sheets of steel.
#define HIVEBOT_WALL_COST 3 // The same as what a steel wall gives back when it's taken apart.
#define HIVEBOT_DOOR_COST 4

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

// This is what's left of a hivebot wall, so that taking one down doesn't make any air.
/turf/open/floor/plating/hivebot/airless
	initial_gases = null
	temperature = TCMB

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
 * An RCD which engineering hivebots have. It uses steel instead of matter, which it's filled with from the mainframe or silo.
 */
/obj/item/rcd/hivebot
	name = "hivebot builder"
	desc = "Lays hivebot plating and builds hivebot walls and doors, or takes them back down. Use it on your mainframe or silo to fill it."
	color = "#8e8e00"
	item_flags = ITEM_FLAG_NO_BLUDGEON

	modes = list(
		/decl/rcd_mode/hivebot_plating_and_walls,
		/decl/rcd_mode/hivebot_door,
		/decl/rcd_mode/hivebot_door/glass,
		/decl/rcd_mode/hivebot_deconstruct
	)

/obj/item/rcd/hivebot/get_examine_text(mob/user)
	. = ..()
	. += SPAN_INFO("It has [matter] steel left, and it's set to '[mode.name]'.")

/obj/item/rcd/hivebot/update_matter_desc()
	return

/obj/item/rcd/hivebot/afterattack(atom/A, mob/living/user, proximity)
	if(!proximity)
		return
	var/datum/hivebot_hive/hivebot_hive = user.get_hivebot_hive()
	if(isnull(hivebot_hive))
		return
	if(!hivebot_hive.has_system(/decl/hivebot_system/fortification))
		to_chat(user, SPAN_WARNING("Your hive hasn't recovered Fortification."))
		return

	if(hivebot_hive.is_material_store(A))
		fill(A, user, hivebot_hive)
		return
	var/obj/machinery/door/airlock/hivebot/door = A
	if(istype(door) && door.hivebot_hive != hivebot_hive) // Anybody else's have to be pried open or broken.
		to_chat(user, SPAN_WARNING("\The [door] doesn't belong to your hive."))
		return
	if(isturf(A) && isnull(mode.get_job(A, src)))
		to_chat(user, SPAN_WARNING("\The [src] can't do anything with \the [A]."))
		return
	return ..()

/obj/item/rcd/hivebot/proc/fill(atom/movable/store, mob/user, datum/hivebot_hive/hivebot_hive)
	if(matter >= max_matter)
		to_chat(user, SPAN_WARNING("\The [src] is full."))
		return
	var/sheets = hivebot_hive.take_steel(store, user, max_matter - matter)
	if(!sheets)
		return
	matter += sheets
	to_chat(user, SPAN_INFO("You fill \the [src] using [sheets] steel. It has [matter] steel."))

/obj/item/rcd/hivebot/warn_no_matter(mob/user, amount)
	if(amount < 0)
		to_chat(user, SPAN_WARNING("\The [src] is full."))
	else
		to_chat(user, SPAN_WARNING("\The [src] needs [amount] steel."))

/*
 * Hivebot Builder Modes
 */
/decl/rcd_mode/hivebot_plating_and_walls
	name = "Hivebot Plating & Walls"
	menu_icon_state = "rcd_hivebot_plating_and_walls"
	jobs = list(
		/decl/rcd_job/build_hivebot_wall, // This has to be first, as hivebot plating is still plating.
		/decl/rcd_job/hivebot_plating/build
	)

/decl/rcd_mode/hivebot_door
	name = "Hivebot Door"
	menu_icon_state = "rcd_hivebot_door"
	jobs = list(
		/decl/rcd_job/build_hivebot_door,
		/decl/rcd_job/hivebot_plating/build
	)

/decl/rcd_mode/hivebot_door/glass
	name = "Hivebot Glass Door"
	menu_icon_state = "rcd_hivebot_glass_door"
	jobs = list(
		/decl/rcd_job/build_hivebot_door/glass,
		/decl/rcd_job/hivebot_plating/build
	)

/decl/rcd_mode/hivebot_deconstruct
	name = "Deconstruct"
	menu_icon_state = "rcd_hivebot_deconstruct"
	jobs = list(
		/decl/rcd_job/deconstruct_hivebot_wall,
		/decl/rcd_job/hivebot_plating/deconstruct,
		/decl/rcd_job/deconstruct_hivebot_door
	)

/*
 * Hivebot Builder Jobs
 */
// Swaps one plating for another, keeping its air and what it remembers about the floor that was on it.
/decl/rcd_job/hivebot_plating/finish(turf/open/floor/target, mob/user)
	var/datum/gas_mixture/old_air = new /datum/gas_mixture()
	old_air.copy_from(target.return_air())
	var/turf/open/floor/new_floor = target.make_floor(result_type)
	new_floor.air = old_air // Otherwise this would start with some new air, even in a vacuum.

/decl/rcd_job/hivebot_plating/build
	message = "Laying Hivebot Plating..."
	target_type = /turf/open/floor/plating
	result_type = /turf/open/floor/plating/hivebot
	cost = HIVEBOT_PLATING_COST

/decl/rcd_job/hivebot_plating/build/finish(turf/open/floor/target, mob/living/user)
	. = ..()
	user.get_hivebot_hive()?.laid_turfs |= target // Turfs keep the same reference when they change type.

/decl/rcd_job/build_hivebot_wall
	message = "Building Hivebot Wall..."
	target_type = /turf/open/floor/plating/hivebot
	result_type = /turf/closed/wall/hivebot
	cost = HIVEBOT_WALL_COST
	delay = 3 SECONDS
	needs_clear_tile = TRUE

/decl/rcd_job/build_hivebot_door
	message = "Building Hivebot Door..."
	target_type = /turf/open/floor/plating/hivebot
	result_type = /obj/machinery/door/airlock/hivebot
	cost = HIVEBOT_DOOR_COST
	delay = 3 SECONDS
	needs_clear_tile = TRUE

/decl/rcd_job/build_hivebot_door/finish(atom/target, mob/living/user)
	var/obj/machinery/door/airlock/hivebot/door = new result_type(target)
	door.hivebot_hive = user.get_hivebot_hive()

/decl/rcd_job/build_hivebot_door/glass
	message = "Building Hivebot Glass Door..."
	result_type = /obj/machinery/door/airlock/hivebot/glass

/decl/rcd_job/hivebot_plating/deconstruct
	message = "Deconstructing Hivebot Plating..."
	target_type = /turf/open/floor/plating/hivebot
	result_type = /turf/open/floor/plating/metal
	cost = -HIVEBOT_PLATING_COST

/decl/rcd_job/deconstruct_hivebot_wall
	message = "Deconstructing Hivebot Wall..."
	target_type = /turf/closed/wall/hivebot
	result_type = /turf/open/floor/plating/hivebot/airless
	cost = -HIVEBOT_WALL_COST
	delay = 3 SECONDS

/decl/rcd_job/deconstruct_hivebot_door
	message = "Deconstructing Hivebot Door..."
	target_type = /obj/machinery/door/airlock/hivebot
	cost = -HIVEBOT_DOOR_COST
	delay = 3 SECONDS

#undef HIVEBOT_DOOR_COST
#undef HIVEBOT_WALL_COST
#undef HIVEBOT_PLATING_COST