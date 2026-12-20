/*
 * Hive Generator
 *
 * Burns plasma to power everything that it's connected to. Somebody has to carry the plasma here by hand.
 * It only burns as much as it needs to for the power that's being used.
 */
#define GENERATOR_BURN_POWER (10 KILOWATTS) // How many watts each sheet makes for as long as our burn time.

/obj/machinery/hive/generator
	name = "hive generator"
	desc = "A sturdy old generator. There's a hatch on the side for sheets of plasma."
	icon_state = "pow_gen"
	ui_desc = "Burns plasma to power whatever it's connected to. A hivebot has to carry it here, and you can drop some from our materials."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS)
	part_types = list(/obj/item/stock_part/matter_bin, /obj/item/stock_part/micro_laser, /obj/item/stock_part/capacitor)
	cell_type = null

	var/is_on = TRUE
	var/datum/component/material_container/fuel_tank = null
	var/power_gen = 20 KILOWATTS // The most that we can make.
	var/burn_time = 1 MINUTE // How long each sheet lasts while we're making 10 kW.
	var/burn_time_left = 0 // How much is left of the sheet that we're burning.

/obj/machinery/hive/generator/Destroy()
	fuel_tank = null
	return ..()

/obj/machinery/hive/generator/setup()
	. = ..()
	fuel_tank = add_component(/datum/component/material_container, list(/decl/material/plasma))
	power_node.burns_fuel = TRUE

/obj/machinery/hive/generator/refresh_parts()
	. = ..()
	var/bin_rating = get_part_rating(/obj/item/stock_part/matter_bin)
	fuel_tank.set_max_capacity(bin_rating * bin_rating * 50 MATERIAL_SHEETS) // The same as a P.A.C.M.A.N.
	fuel_tank.eject_excess()
	burn_time = (45 + 15 * get_part_rating(/obj/item/stock_part/micro_laser)) SECONDS
	power_gen = initial(power_gen) * get_part_rating(/obj/item/stock_part/capacitor)
	update_supply()

/obj/machinery/hive/generator/process()
	var/output = get_output()
	if(is_working() && output)
		if(burn_time_left <= 0)
			fuel_tank.remove_amount(/decl/material/plasma, 1 MATERIAL_SHEET)
			burn_time_left += burn_time
			if(get_fuel() == 5)
				hive?.tell_player(SPAN_WARNING("Your [name] is running low on fuel."))
		burn_time_left -= 2 SECONDS * output / GENERATOR_BURN_POWER // How often machinery processes.
		if(burn_time_left <= 0 && !get_fuel())
			hive?.tell_player(SPAN_DANGER("Your [name] has run out of fuel!"))
	update_supply()

/obj/machinery/hive/generator/needs_power()
	return FALSE

// Returns how many watts we're making, which is only as many as are being used.
/obj/machinery/hive/generator/proc/get_output()
	return power_node.supply * power_node.powernet?.generator_share

// Returns how many sheets of plasma we have left, not including the one that we're burning.
/obj/machinery/hive/generator/proc/get_fuel()
	return fuel_tank.get_type_amount(/decl/material/plasma) / (1 MATERIAL_SHEET)

/obj/machinery/hive/generator/proc/get_fuel_text()
	return "It has [get_fuel()] of [fuel_tank.get_total_capacity() / (1 MATERIAL_SHEET)] sheets of plasma left"

/obj/machinery/hive/generator/is_working()
	return is_on && !(stat & (BROKEN | EMPED)) && (burn_time_left > 0 || get_fuel() > 0)

/obj/machinery/hive/generator/proc/update_supply()
	power_node.set_supply(is_working() ? power_gen : 0)

/obj/machinery/hive/generator/get_power_text()
	. = SPAN_INFO("[get_fuel_text()], and is [is_working() ? "running" : "not running"].")

/obj/machinery/hive/generator/attack_by(obj/item/I, mob/user)
	if(user.a_intent != INTENT_HARM)
		if(istype(I, /obj/item/stack/sheet/plasma) || istype(I, /obj/item/bag/sheetsnatcher))
			add_fuel(I, user)
			return TRUE
	return ..()

/obj/machinery/hive/generator/get_ui_status()
	if(!is_on)
		return "Switched Off"
	return is_working() ? "Running" : "No Fuel"

/obj/machinery/hive/generator/get_ui_bars()
	. = ..()
	var/output = get_output()
	. += list(
		get_hive_bar("Output", output / power_gen * 100, get_kilowatt_text(output), "of [get_kilowatt_text(power_gen)]", "good"),
		get_fuel_bar("Fuel", is_working() ? null : get_ui_status())
	)

/obj/machinery/hive/generator/get_ui_power()
	return null

// Returns the data for a bar which shows our fuel, and how long it'll last unless it's given some other text.
/obj/machinery/hive/generator/proc/get_fuel_bar(label, text = null)
	RETURN_TYPE(/alist)

	var/fuel = get_fuel()
	var/max_fuel = fuel_tank.get_total_capacity() / (1 MATERIAL_SHEET)
	if(isnull(text))
		var/output = get_output()
		text = output ? "[get_minutes_text(ceil((fuel * burn_time + burn_time_left) * GENERATOR_BURN_POWER / output / (1 MINUTE)))] left" : "Nothing using it"
	var/bar_class = fuel > 7 ? "good" : (fuel > 3 ? "average" : "bad")
	return get_hive_bar(label, fuel / max_fuel * 100, text, "[fuel] / [max_fuel]", bar_class)

/obj/machinery/hive/generator/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/matter_bin)
			return "Holds [fuel_tank.get_total_capacity() / (1 MATERIAL_SHEET)] sheets"
		if(/obj/item/stock_part/micro_laser)
			return "Makes [get_kilowatt_text(GENERATOR_BURN_POWER)] for [burn_time / (1 SECOND)] seconds from each sheet"
		if(/obj/item/stock_part/capacitor)
			return "Makes up to [get_kilowatt_text(power_gen)]"

// Adds plasma from a stack of sheets, or a sheet snatcher.
/obj/machinery/hive/generator/proc/add_fuel(obj/item/I, mob/user)
	var/list/obj/item/stacks = list(I)
	if(isnotnull(I.storage))
		I.storage.hide_from(user)
		stacks = I.contents.Copy()

	var/added = 0
	for(var/obj/item/stack/sheet/plasma/sheets in stacks)
		added += fuel_tank.add_sheets(sheets)
	if(!added)
		to_chat(user, SPAN_WARNING(fuel_tank.get_remaining_type_capacity(/decl/material/plasma) <= 0 ? "\The [src] is already full." : "There isn't any plasma in \the [I]."))
		return

	add_fingerprint(user)
	user.visible_message(
		SPAN_INFO("[user] adds some plasma to \the [src]."),
		SPAN_INFO("You add [added] plasma to \the [src].")
	)
	hive?.report_outsider(user, SPAN_NOTICE("[user] has added [added] plasma to your [name]."))
	update_supply()

// Anybody next to us can switch us off, or take our fuel out.
/obj/machinery/hive/generator/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	if(!can_operate_by_hand(user))
		to_chat(user, SPAN_WARNING("You need to be next to \the [src] to use it."))
		return
	var/switch_choice = is_on ? "Switch Off" : "Switch On"
	var/choice = input(user, "[get_fuel_text()].", name) as null | anything in list(switch_choice, "Take Out Fuel")
	if(isnull(choice) || GC_DESTROYED(src) || !can_operate_by_hand(user))
		return

	if(choice == switch_choice)
		is_on = !is_on
		user.visible_message(
			SPAN_INFO("[user] switches \the [src] [is_on ? "on" : "off"]."),
			SPAN_INFO("You switch \the [src] [is_on ? "on" : "off"].")
		)
		hive?.report_outsider(user, SPAN_WARNING("[user] has switched your [name] [is_on ? "on" : "off"]."))
	else if(get_fuel())
		user.visible_message(
			SPAN_INFO("[user] takes the plasma out of \the [src]."),
			SPAN_INFO("You take [get_fuel()] plasma out of \the [src].")
		)
		hive?.report_outsider(user, SPAN_DANGER("[user] has taken the plasma out of your [name]!"))
		fuel_tank.eject_all_sheets()
	else
		to_chat(user, SPAN_WARNING("There isn't any plasma to take out."))
	update_supply()

/obj/machinery/hive/generator/on_destroyed()
	fuel_tank.eject_all_sheets()
	. = ..()

/obj/machinery/hive/generator/pack_up()
	fuel_tank.eject_all_sheets()
	. = ..()

// Returns TRUE if any of our generators are running.
/datum/hive/proc/has_running_generator()
	for(var/obj/machinery/hive/generator/generator in structures)
		if(generator.is_working())
			return TRUE
	return FALSE

#undef GENERATOR_BURN_POWER