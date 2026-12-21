/*
 * Hivebot Power Tap
 *
 * Sits on top of one of the crew's cables, and moves any spare power from its powernet into ours.
 */
#define TAP_SOUND_INTERVAL (10 SECONDS)

/decl/hivebot_blueprint/power_tap
	structure_type = /obj/machinery/hivebot/power_source/power_tap
	description = "Draws power from the crew's cables, so the generator burns less plasma. They can see it, and cut us off."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS, /decl/material/gold = 5 MATERIAL_SHEETS)
	unpack_time = 30 SECONDS
	required_system = /decl/hivebot_system/power_tapping
	needs_cable = TRUE

/obj/machinery/hivebot/power_source/power_tap
	name = "hivebot power tap"
	desc = "A tall coil, with clamps around its base to grip a cable."
	icon_state = "hivebot_tap"

	max_health = 75
	health = 75
	part_types = list(/obj/item/stock_part/capacitor)
	power_gen = 20 KILOWATTS
	ui_priority = 2 // We're used before anything else.

	var/drawn_power = 0 // How many watts we last took from the crew.
	var/had_cable = FALSE
	var/next_sound = 0

/obj/machinery/hivebot/power_source/power_tap/process()
	var/datum/powernet/crew_powernet = get_crew_powernet()
	if(had_cable && isnull(crew_powernet))
		hivebot_hive?.tell_player(SPAN_DANGER("The cable underneath your [name] has been cut!"))
	had_cable = isnotnull(crew_powernet)
	drawn_power = 0
	..() // This offers the hive whatever the crew have spare, before we take what it's using.
	if(!is_working())
		return
	drawn_power = crew_powernet.draw_power(min(power_node.supply, power_node.powernet?.load))
	if(drawn_power && world.time >= next_sound)
		next_sound = world.time + TAP_SOUND_INTERVAL
		playsound(src, 'sound/effects/sparks/sparks1.ogg', 25, 1)

/obj/machinery/hivebot/power_source/power_tap/get_supply()
	var/datum/powernet/crew_powernet = get_crew_powernet()
	return isnull(crew_powernet) ? 0 : clamp(crew_powernet.last_surplus() + drawn_power, 0, power_gen)

/obj/machinery/hivebot/power_source/power_tap/get_supply_problem()
	return isnull(get_crew_powernet()) ? "The power tap has been cut off!" : null

// Returns the powernet of the cable underneath us, or whichever has the most spare power if there are several.
/obj/machinery/hivebot/power_source/power_tap/proc/get_crew_powernet()
	RETURN_TYPE(/datum/powernet)

	if(!isturf(loc))
		return null
	var/most_power = -1
	for(var/obj/structure/cable/cable in loc)
		if(isnotnull(cable.powernet) && cable.powernet.last_surplus() > most_power)
			. = cable.powernet
			most_power = cable.powernet.last_surplus()

/obj/machinery/hivebot/power_source/power_tap/update_icon()
	icon_state = is_working() ? "hivebot_tap" : "hivebot_tap-off"

/obj/machinery/hivebot/power_source/power_tap/get_power_text()
	if(is_working())
		return SPAN_WARNING("It's drawing power from the cable underneath it.")
	return SPAN_INFO("It isn't getting any power.")

/obj/machinery/hivebot/power_source/power_tap/get_ui_status()
	if(is_working())
		return "Running"
	return isnull(get_crew_powernet()) ? "Disconnected" : "No Spare Power"

/obj/machinery/hivebot/power_source/power_tap/get_ui_bars()
	. = ..()
	. += list(get_hivebot_bar("Drawing", drawn_power / power_gen * 100, get_kilowatt_text(drawn_power), "of [get_kilowatt_text(power_gen)]", "good"))

/obj/machinery/hivebot/power_source/power_tap/get_part_effect(part_type, rating)
	return "Draws up to [get_kilowatt_text(power_gen)]"

#undef TAP_SOUND_INTERVAL