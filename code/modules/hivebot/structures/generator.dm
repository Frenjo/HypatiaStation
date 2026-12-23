/*
 * Hivebot Generator
 *
 * Burns plasma to power everything that it's connected to. Somebody has to carry the plasma here by hand.
 * It only burns as much as it needs to for the power that's being used.
 */
#define GENERATOR_BURN_POWER (10 KILOWATTS) // How many watts each sheet makes for as long as our burn time.

/decl/hivebot_blueprint/generator
	structure_type = /obj/machinery/hivebot/power_source/generator
	description = "Burns plasma to power whatever it's connected to. A hivebot has to carry it here, and you can drop some from our materials."

	kit_cost = alist(/decl/material/steel = 20 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS)

/obj/machinery/hivebot/power_source/generator
	name = "hivebot generator"
	desc = "A sturdy old generator. There's a hatch on the side for sheets of plasma."
	icon_state = "pow_gen"

	part_types = list(/obj/item/stock_part/matter_bin, /obj/item/stock_part/micro_laser, /obj/item/stock_part/capacitor)
	power_gen = 20 KILOWATTS
	ui_priority = 1

	var/is_on = TRUE
	var/datum/component/material_container/fuel_tank = null
	var/burn_time = 1 MINUTE // How long each sheet lasts while we're making 10 kW.
	var/burn_time_left = 0 // How much is left of the sheet that we're burning.

/obj/machinery/hivebot/power_source/generator/Destroy()
	fuel_tank = null
	return ..()

/obj/machinery/hivebot/power_source/generator/setup()
	. = ..()
	fuel_tank = add_component(/datum/component/material_container, list(/decl/material/plasma))
	power_node.burns_fuel = TRUE

/obj/machinery/hivebot/power_source/generator/refresh_parts()
	. = ..()
	var/bin_rating = get_part_rating(/obj/item/stock_part/matter_bin)
	fuel_tank.set_max_capacity(bin_rating * bin_rating * 50 MATERIAL_SHEETS) // The same as a P.A.C.M.A.N.
	fuel_tank.eject_excess()
	burn_time = (45 + 15 * get_part_rating(/obj/item/stock_part/micro_laser)) SECONDS

/obj/machinery/hivebot/power_source/generator/process()
	var/output = get_output()
	if(is_working() && output)
		if(burn_time_left <= 0)
			fuel_tank.remove_amount(/decl/material/plasma, 1 MATERIAL_SHEET)
			burn_time_left += burn_time
			if(get_fuel() == 5)
				hivebot_hive?.tell_player(SPAN_WARNING("Your [name] is running low on fuel."))
		burn_time_left -= HIVEBOT_PROCESS_TIME * output / GENERATOR_BURN_POWER
		if(burn_time_left <= 0 && !get_fuel())
			hivebot_hive?.tell_player(SPAN_DANGER("Your [name] has run out of fuel!"))
	update_supply()

// Returns how many watts we're making, which is only as many as are being used.
/obj/machinery/hivebot/power_source/generator/proc/get_output()
	return power_node.supply * power_node.powernet?.generator_share

// Returns how many sheets of plasma we have left, not including the one that we're burning.
/obj/machinery/hivebot/power_source/generator/proc/get_fuel()
	return fuel_tank.get_type_amount(/decl/material/plasma) / (1 MATERIAL_SHEET)

/obj/machinery/hivebot/power_source/generator/proc/get_max_fuel()
	return fuel_tank.get_total_capacity() / (1 MATERIAL_SHEET)

/obj/machinery/hivebot/power_source/generator/proc/get_fuel_text()
	return "It has [get_fuel()] of [get_max_fuel()] sheets of plasma left"

/obj/machinery/hivebot/power_source/generator/is_working()
	return is_on && !(stat & (BROKEN | EMPED)) && (burn_time_left > 0 || get_fuel() > 0)

/obj/machinery/hivebot/power_source/generator/get_supply()
	return is_working() ? power_gen : 0

/obj/machinery/hivebot/power_source/generator/get_supply_problem()
	if(is_working())
		return null
	return is_on ? "The generator is out of fuel!" : "The generator is switched off!"

/obj/machinery/hivebot/power_source/generator/get_power_text()
	. = SPAN_INFO("[get_fuel_text()], and is [is_working() ? "running" : "not running"].")

/obj/machinery/hivebot/power_source/generator/attack_by(obj/item/I, mob/user)
	if(user.a_intent != INTENT_HARM)
		if(istype(I, /obj/item/stack/sheet/plasma) || istype(I, /obj/item/bag/sheetsnatcher))
			add_fuel(I, user)
			return TRUE
	return ..()

/obj/machinery/hivebot/power_source/generator/get_ui_status()
	if(!is_on)
		return "Switched Off"
	if(!is_working())
		return "No Fuel"
	return get_output() ? "Running" : "Standing By"

/obj/machinery/hivebot/power_source/generator/has_ui_problem()
	return ..() || (get_output() && get_fuel() <= 3)

/obj/machinery/hivebot/power_source/generator/get_ui_charge()
	return round(get_fuel() / get_max_fuel() * 100)

/obj/machinery/hivebot/power_source/generator/get_ui_bars()
	. = ..()
	var/output = get_output()
	. += list(
		get_hivebot_bar("Output", output / power_gen * 100, get_kilowatt_text(output), "of [get_kilowatt_text(power_gen)]", "good"),
		get_fuel_bar("Fuel", is_working() && output ? null : "") // Without any text it shows a percentage.
	)

// Returns the data for a bar which shows our fuel, and how long it'll last unless it's given some other text.
/obj/machinery/hivebot/power_source/generator/proc/get_fuel_bar(label, text = null)
	RETURN_TYPE(/alist)

	var/fuel = get_fuel()
	var/max_fuel = get_max_fuel()
	if(isnull(text))
		var/output = get_output()
		text = output ? "[get_minutes_text(ceil((fuel * burn_time + burn_time_left) * GENERATOR_BURN_POWER / output / (1 MINUTE)))] left" : "Not needed"
	var/bar_class = fuel > 7 ? "good" : (fuel > 3 ? "average" : "bad")
	return get_hivebot_bar(label, fuel / max_fuel * 100, text, "[fuel] / [max_fuel]", bar_class)

/obj/machinery/hivebot/power_source/generator/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/matter_bin)
			return "Holds [get_max_fuel()] sheets"
		if(/obj/item/stock_part/micro_laser)
			return "Makes [get_kilowatt_text(GENERATOR_BURN_POWER)] for [burn_time / (1 SECOND)] seconds from each sheet"
		if(/obj/item/stock_part/capacitor)
			return "Makes up to [get_kilowatt_text(power_gen)]"

// Adds plasma from a stack of sheets, or a sheet snatcher.
/obj/machinery/hivebot/power_source/generator/proc/add_fuel(obj/item/I, mob/user)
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
	hivebot_hive?.report_outsider(user, SPAN_NOTICE("[user] has added [added] plasma to your [name]."))
	update_supply()

// Anybody next to us can switch us off, or take our fuel out.
/obj/machinery/hivebot/power_source/generator/attack_hand(mob/user)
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
		hivebot_hive?.report_outsider(user, SPAN_WARNING("[user] has switched your [name] [is_on ? "on" : "off"]."))
	else if(get_fuel())
		user.visible_message(
			SPAN_INFO("[user] takes the plasma out of \the [src]."),
			SPAN_INFO("You take [get_fuel()] plasma out of \the [src].")
		)
		hivebot_hive?.report_outsider(user, SPAN_DANGER("[user] has taken the plasma out of your [name]!"))
		fuel_tank.eject_all_sheets()
	else
		to_chat(user, SPAN_WARNING("There isn't any plasma to take out."))
	update_supply()

/obj/machinery/hivebot/power_source/generator/on_destroyed()
	fuel_tank.eject_all_sheets()
	. = ..()

/obj/machinery/hivebot/power_source/generator/pack_up()
	fuel_tank.eject_all_sheets()
	. = ..()

#undef GENERATOR_BURN_POWER