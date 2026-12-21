/*
 * Hivebot Power Sources
 *
 * Anything that makes power for a hive. These don't use any power themselves, so they don't have a power cell.
 */
/obj/machinery/hivebot/power_source
	cell_type = null

	var/power_gen = 0 // The most watts that we can make, which depends on our capacitor.
	var/ui_priority = 0 // The window mentions whichever source has the highest, if there are several.

/obj/machinery/hivebot/power_source/refresh_parts()
	. = ..()
	power_gen = get_power_gen()
	update_supply()

/obj/machinery/hivebot/power_source/proc/get_power_gen()
	return initial(power_gen) * get_part_rating(/obj/item/stock_part/capacitor)

/obj/machinery/hivebot/power_source/process()
	update_supply()
	update_icon()

/obj/machinery/hivebot/power_source/needs_power()
	return FALSE

/obj/machinery/hivebot/power_source/is_working()
	return !(stat & (BROKEN | EMPED)) && power_node.supply > 0

// Returns how many watts we can make at the moment, if we aren't broken.
/obj/machinery/hivebot/power_source/proc/get_supply()
	return 0

/obj/machinery/hivebot/power_source/proc/update_supply()
	power_node.set_supply((stat & (BROKEN | EMPED)) ? 0 : get_supply())

// Returns why we aren't making any power, or null if there's nothing wrong.
/obj/machinery/hivebot/power_source/proc/get_supply_problem()
	return null

/obj/machinery/hivebot/power_source/get_ui_power()
	return null