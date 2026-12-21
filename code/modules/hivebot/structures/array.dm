/*
 * Hivebot Array
 *
 * Calls home, see hivebot_call.dm.
 */
/decl/hivebot_blueprint/array
	structure_type = /obj/machinery/hivebot/array
	description = "A dish that's strong enough to call home. It has to keep working for the whole call."

	kit_cost = alist(
		/decl/material/steel = 40 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS,
		/decl/material/gold = 5 MATERIAL_SHEETS, /decl/material/silver = 5 MATERIAL_SHEETS
	)
	unpack_time = 30 SECONDS
	required_system = /decl/hivebot_system/long_range_signals
	max_count = HIVEBOT_MAX_CALLS // Only a hive that keeps calling needs more than one.

/obj/machinery/hivebot/array
	name = "hivebot array"
	desc = "A large dish, pointed at an empty part of the sky."
	icon_state = "commdish"

	max_health = 75
	health = 75
	part_types = list(/obj/item/stock_part/capacitor)

	var/call_time = 5 MINUTES
	var/is_lit = FALSE

/obj/machinery/hivebot/array/refresh_parts()
	. = ..()
	var/static/list/time_by_rating = list(5 MINUTES, 4.5 MINUTES, 4 MINUTES, 3.5 MINUTES)
	call_time = get_value_by_rating(/obj/item/stock_part/capacitor, time_by_rating)

/obj/machinery/hivebot/array/proc/is_calling()
	return hivebot_hive?.call_state == HIVEBOT_CALL_RUNNING && is_working()

// Glows during a call, so that anybody nearby can tell where it's coming from.
/obj/machinery/hivebot/array/update_icon()
	var/should_be_lit = is_calling()
	if(is_lit == should_be_lit)
		return
	is_lit = should_be_lit
	set_light(is_lit ? 4 : 0, is_lit ? 2 : 0, "#b5b500")

/obj/machinery/hivebot/array/get_examine_text(mob/user)
	. = ..()
	if(is_calling())
		. += SPAN_WARNING("It's sending a very powerful signal.")

/obj/machinery/hivebot/array/get_ui_status()
	return is_calling() ? "Calling" : ..()

/obj/machinery/hivebot/array/get_part_effect(part_type, rating)
	return "A call takes [get_minutes_text(call_time / (1 MINUTE))]"