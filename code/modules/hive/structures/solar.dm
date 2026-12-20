/*
 * Hive Solar Panel
 *
 * Turns to face the sun by itself, and makes power for as long as there isn't anything in the way. A hive can have four of these.
 */
/decl/hive_blueprint/solar
	structure_type = /obj/machinery/hive/solar
	description = "Turns sunlight into power, so the generator burns less plasma. Rock and walls block the sun, so panels need open ground."

	kit_cost = alist(/decl/material/steel = 10 MATERIAL_SHEETS, /decl/material/glass = 15 MATERIAL_SHEETS)
	max_count = 4
	required_system = /decl/hive_system/solar_power

/obj/machinery/hive/solar
	name = "hive solar panel"
	desc = "A solar panel on a motorised stand. It's turning to follow the sun, but there isn't a computer controlling it."
	icon_state = "hive_solar"

	max_health = 30
	health = 30
	part_types = list(/obj/item/stock_part/capacitor)
	cell_type = null
	power_gen = 5 KILOWATTS

/obj/machinery/hive/solar/refresh_parts()
	. = ..()
	var/static/list/power_by_rating = list(5 KILOWATTS, 6 KILOWATTS, 8 KILOWATTS, 10 KILOWATTS)
	power_gen = get_value_by_rating(/obj/item/stock_part/capacitor, power_by_rating)
	update_supply()

/obj/machinery/hive/solar/process()
	set_dir(angle2dir(global.PCsun.angle))
	..()

/obj/machinery/hive/solar/get_supply()
	if((stat & (BROKEN | EMPED)) || !isturf(loc) || global.PCsun.is_shaded(src))
		return 0
	return power_gen

/obj/machinery/hive/solar/get_power_text()
	return power_node.supply ? SPAN_INFO("It's in the sun.") : SPAN_WARNING("It isn't getting any sunlight.")

/obj/machinery/hive/solar/get_ui_status()
	return is_working() ? "In Sunlight" : "No Sunlight"

/obj/machinery/hive/solar/get_part_effect(part_type, rating)
	return "Makes [get_kilowatt_text(power_gen)] in sunlight"