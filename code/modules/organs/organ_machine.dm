/*
 * Machine Organs
 *
 * These are what Machines have instead of the usual kinds of organ.
 * Anything about how Machines are powered should go by runs_on_battery(), as not every synthetic species has a battery.
 */
#define BATTERY_DRAIN 1.3 // How much charge batteries use up each tick. This lasts for about two hours with the cell that they come with.
#define BATTERY_MOVING_MULTIPLIER 2 // How many times faster they drain while their owner's moving around.
#define BATTERY_DAMAGE_MULTIPLIER 10 // How many times faster still they drain once they're about to break.

#define COOLING_DAMAGED_MULTIPLIER 2 // How many times more heat Machines give off with a damaged cooling unit.
#define COOLING_BROKEN_MULTIPLIER 3.2 // The same, but without a working one. Ordinary air can't cool them down this quickly, so they'll keep getting hotter.

/*
 * Batteries
 *
 * These hold a real power cell, which can be swapped after taking the battery out.
 * Damaged ones drain faster and hold less charge.
 */
/obj/item/organ/internal/battery
	name = "microbattery"
	desc = "A small, powerful battery which keeps a Machine running."
	icon_state = "microbattery"
	organ_tag = "battery"
	organ_function = /decl/organ_function/power
	parent_organ = "chest"
	matter_amounts = /datum/design/robofab/machine_organ/battery::materials
	origin_tech = /datum/design/robofab/machine_organ/battery::req_tech
	robotic = 2
	emp_hardened = TRUE

	var/obj/item/cell/cell = /obj/item/cell/machine
	var/panel_open = FALSE // Whether the cell can be reached.
	var/warning_level = 100 // The percentage of charge that our owner was last warned about.

/obj/item/organ/internal/battery/New(atom/new_loc)
	cell = new cell(src)
	cell.charge = cell.maxcharge // New cells take a moment to do this for themselves.
	. = ..()

/obj/item/organ/internal/battery/Exited(atom/movable/mover)
	. = ..()
	if(mover == cell)
		cell = null

/obj/item/organ/internal/battery/get_examine_text()
	. = ..()
	if(isnull(cell))
		. += SPAN_WARNING("It doesn't have a power cell.")
	else
		. += SPAN_INFO("The charge meter reads <em>[round(get_charge_fraction() * 100)]%</em>.")
	. += SPAN_INFO("The panel is [panel_open ? "open" : "screwed shut"].")

/obj/item/organ/internal/battery/get_scan_status()
	. = ..()
	if(isnull(cell))
		return . + " - [SPAN_WARNING("No Power Cell")]"
	return . + " - Charge: [round(get_charge_fraction() * 100)]% ([round(min(cell.charge, get_capacity()))]/[cell.maxcharge])"

/obj/item/organ/internal/battery/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		panel_open = !panel_open
		to_chat(user, SPAN_NOTICE("You [panel_open ? "unscrew" : "screw shut"] the panel on \the [src]."))
		return TRUE

	if(iscrowbar(tool) && panel_open)
		if(isnull(cell))
			to_chat(user, SPAN_WARNING("\The [src] doesn't have a power cell."))
			return TRUE
		var/obj/item/cell/old_cell = cell
		old_cell.updateicon()
		old_cell.forceMove(GET_TURF(src))
		user.put_in_hands(old_cell)
		to_chat(user, SPAN_NOTICE("You pry \the [old_cell] out of \the [src]."))
		return TRUE

	return ..()

/obj/item/organ/internal/battery/attack_by(obj/item/I, mob/user)
	if(!istype(I, /obj/item/cell) || !panel_open)
		return ..()

	if(isnotnull(cell))
		to_chat(user, SPAN_WARNING("\The [src] already has a power cell."))
		return TRUE
	user.drop_item()
	I.forceMove(src)
	cell = I
	to_chat(user, SPAN_NOTICE("You put \the [I] into \the [src]."))
	return TRUE

/obj/item/organ/internal/battery/emp_act(severity)
	. = ..()
	cell?.emp_act(severity)

/obj/item/organ/internal/battery/rejuvenate()
	. = ..()
	if(isnull(cell))
		cell = new /obj/item/cell/machine(src)
	cell.charge = cell.maxcharge

/obj/item/organ/internal/battery/process()
	. = ..()
	if(isnull(owner))
		return
	if(!is_working() || !use_charge(get_drain()))
		owner.shut_down()
		return
	warn_owner()

// Returns how much charge we can hold, which is less than our cell can if we've been damaged.
/obj/item/organ/internal/battery/proc/get_capacity()
	if(isnull(cell))
		return 0
	return cell.maxcharge * max(1 - damage / min_broken_damage, 0)

// Returns how full we are, from 0 to 1. Damaged batteries can't be filled all the way.
/obj/item/organ/internal/battery/proc/get_charge_fraction()
	if(isnull(cell))
		return 0
	return min(cell.charge, get_capacity()) / cell.maxcharge

/obj/item/organ/internal/battery/proc/get_missing_charge()
	return isnull(cell) ? 0 : max(get_capacity() - cell.charge, 0)

// Returns how much charge our owner uses up each tick.
/obj/item/organ/internal/battery/proc/get_drain()
	. = BATTERY_DRAIN * (1 + BATTERY_DAMAGE_MULTIPLIER * damage / min_broken_damage)
	if(isnotnull(owner) && world.time - owner.l_move_time < 15)
		. *= BATTERY_MOVING_MULTIPLIER

// Uses up some of our charge, and returns FALSE if we don't have enough.
/obj/item/organ/internal/battery/proc/use_charge(amount)
	if(isnull(cell))
		return FALSE
	cell.charge = min(cell.charge, get_capacity()) // We lose anything that we can't hold any more.
	return cell.use(amount)

// Charges us up by as much as we can hold, and returns how much that was.
/obj/item/organ/internal/battery/proc/give_charge(amount)
	amount = min(amount, get_missing_charge())
	if(amount <= 0)
		return 0
	return cell.give(amount)

// Lets our owner know that they're running low, but only once each time that it gets worse.
/obj/item/organ/internal/battery/proc/warn_owner()
	var/percentage = get_charge_fraction() * 100
	var/new_level = 100
	for(var/level in list(20, 10, 5))
		if(percentage <= level)
			new_level = level
	if(new_level < warning_level)
		to_chat(owner, SPAN_WARNING("Your battery is down to [new_level]%. You'll shut down if it runs out."))
	warning_level = new_level

/*
 * Cooling Units
 *
 * Machines give off heat all the time, and these stop it from building up.
 * Without a working one they'll start to burn after about a minute and a half, unless they're shut down first.
 */
/obj/item/organ/internal/cooling_unit
	name = "cooling unit"
	desc = "A heatsink and a set of tiny pumps, which stop a Machine from overheating."
	icon_state = "cooling_unit"
	organ_tag = "cooling unit"
	organ_function = /decl/organ_function/cooling
	parent_organ = "chest"
	matter_amounts = /datum/design/robofab/machine_organ/cooling_unit::materials
	origin_tech = /datum/design/robofab/machine_organ/cooling_unit::req_tech
	robotic = 2
	emp_hardened = TRUE

/obj/item/organ/internal/cooling_unit/process()
	. = ..()
	if(isnull(owner) || cut_away) // Being cut away is the same as not being there at all, see /decl/organ_function/cooling.
		return
	if(is_broken())
		owner.warn_overheating()
	else if(is_bruised() && owner.life_tick % 60 == 0)
		to_chat(owner, SPAN_WARNING("Your cooling unit is damaged, so you're running hotter than you should be."))

/*
 * Optical Sensors
 *
 * These are a Machine's eyes, so they work in the same way as anybody else's.
 */
/obj/item/organ/internal/eyes/optical_sensors
	name = "optical sensors"
	desc = "A pair of cameras which let a Machine see. They follow you around the room, and record it."
	icon = 'icons/obj/eyes.dmi'
	icon_state = "rseye"
	matter_amounts = /datum/design/robofab/machine_organ/optical_sensors::materials
	origin_tech = /datum/design/robofab/machine_organ/optical_sensors::req_tech
	robotic = 2
	mechanical_type = null
	emp_hardened = TRUE

#undef BATTERY_DRAIN
#undef BATTERY_MOVING_MULTIPLIER
#undef BATTERY_DAMAGE_MULTIPLIER

/*
 * Running On Batteries
 */
// Returns TRUE if our species is powered by a battery instead of by food, even if we don't have one at the moment.
/mob/living/carbon/human/proc/runs_on_battery()
	return species.needs_organ_function(/decl/organ_function/power)

/mob/living/carbon/human/gets_hungry()
	return !runs_on_battery()

// Returns TRUE if we're meant to have power, but don't.
/mob/living/carbon/human/proc/is_out_of_power()
	if(!runs_on_battery())
		return FALSE
	var/obj/item/organ/internal/battery/battery = get_working_organ(/decl/organ_function/power)
	return isnull(battery) || isnull(battery.cell) || battery.cell.charge < battery.get_drain()

// Knocks us out for as long as this keeps being called.
/mob/living/carbon/human/proc/shut_down()
	if(has_trait(/decl/trait/godmode))
		return
	if(stat == CONSCIOUS)
		to_chat(src, SPAN_DANGER("You don't have enough power to keep running!"))
		visible_message(SPAN_WARNING("[src] suddenly shuts down."))
	Paralyse(3)

/*
 * Scanning
 */
// Returns what a robot analyser says about us.
/obj/item/organ/internal/proc/get_scan_status()
	if(cut_away)
		return SPAN_DANGER("Disconnected")
	if(is_broken())
		return SPAN_DANGER("Broken")
	if(is_bruised())
		return SPAN_WARNING("Damaged")
	return damage > 0 ? "Slightly Damaged" : "OK"

// Returns a line about each of the organs that our species should have, including any that are missing.
/mob/living/carbon/human/proc/get_organ_scan()
	. = list()
	for(var/organ_tag in species.has_organ)
		var/obj/item/organ/internal/organ = internal_organs_by_name[organ_tag]
		if(isnotnull(organ))
			. += "[SPAN_INFO(capitalize(organ.name))]: [organ.get_scan_status()]"
			continue
		var/obj/item/organ/internal/missing_type = species.has_organ[organ_tag]
		. += "[SPAN_INFO(capitalize(initial(missing_type.name)))]: [SPAN_DANGER("Missing")]"

/*
 * Overheating
 */
// Returns how much hotter we get each tick, if we're a species that gives off heat.
/mob/living/carbon/human/proc/get_heat_gain()
	. = species.synth_temp_gain
	if(!species.needs_organ_function(/decl/organ_function/cooling))
		return
	if(is_out_of_power()) // Nothing's running.
		return 0
	var/obj/item/organ/internal/cooling_unit = get_working_organ(/decl/organ_function/cooling)
	if(isnull(cooling_unit))
		return . * COOLING_BROKEN_MULTIPLIER
	if(cooling_unit.is_bruised())
		return . * COOLING_DAMAGED_MULTIPLIER

/mob/living/carbon/human/proc/warn_overheating()
	if(life_tick % 15 == 0 && !is_out_of_power())
		to_chat(src, SPAN_DANGER("Your cooling unit isn't working, so you're overheating!"))

#undef COOLING_DAMAGED_MULTIPLIER
#undef COOLING_BROKEN_MULTIPLIER