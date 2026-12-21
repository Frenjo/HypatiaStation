/*
 * Hivebot Solar Panel
 *
 * Turns to face the sun by itself, and makes power for as long as there isn't anything in the way. A hive can have four of these.
 */
/decl/hivebot_blueprint/solar
	structure_type = /obj/machinery/hivebot/power_source/solar
	description = "Turns sunlight into power, so the generator burns less plasma. Rock and walls block the sun, so panels need open ground."

	kit_cost = alist(/decl/material/steel = 10 MATERIAL_SHEETS, /decl/material/glass = 15 MATERIAL_SHEETS)
	max_count = 4
	required_system = /decl/hivebot_system/solar_power

/obj/machinery/hivebot/power_source/solar
	name = "hivebot solar panel"
	desc = "A solar panel on a motorised stand. It's turning to follow the sun, but there isn't a computer controlling it."
	icon_state = "hivebot_solar"

	max_health = 30
	health = 30
	part_types = list(/obj/item/stock_part/capacitor)
	power_gen = 5 KILOWATTS

/obj/machinery/hivebot/power_source/solar/get_power_gen()
	var/static/list/power_by_rating = list(5 KILOWATTS, 6 KILOWATTS, 8 KILOWATTS, 10 KILOWATTS)
	return get_value_by_rating(/obj/item/stock_part/capacitor, power_by_rating)

/obj/machinery/hivebot/power_source/solar/process()
	set_dir(angle2dir(global.PCsun.angle))
	..()

/obj/machinery/hivebot/power_source/solar/get_supply()
	return (isturf(loc) && !global.PCsun.is_shaded(src)) ? power_gen : 0

/obj/machinery/hivebot/power_source/solar/get_supply_problem()
	return is_working() ? null : "The solar panels aren't getting any sunlight!"

/obj/machinery/hivebot/power_source/solar/get_power_text()
	return power_node.supply ? SPAN_INFO("It's in the sun.") : SPAN_WARNING("It isn't getting any sunlight.")

/obj/machinery/hivebot/power_source/solar/get_ui_status()
	return is_working() ? "In Sunlight" : "No Sunlight"

/obj/machinery/hivebot/power_source/solar/get_part_effect(part_type, rating)
	return "Makes [get_kilowatt_text(power_gen)] in sunlight"