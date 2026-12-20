/*
 * Hive Structures
 *
 * These come in kits, which a hivebot unpacks. They're powered through conduit, see power/powernet.dm.
 * Without it they run from their own power cells, until those are empty.
 */
#define HIVE_CELL_USE (5000 * HIVE_PROCESS_TIME / (1 MINUTE)) // How much charge we use or gain each time that we process, which is 5,000 a minute.
#define HIVE_CELL_POWER (2 KILOWATTS) // How many watts refilling a power cell at that speed uses.

/obj/machinery/hive
	name = "hive structure"
	icon = 'icons/mob/silicon/hivebot.dmi'

	anchored = TRUE
	density = TRUE
	power_state = USE_POWER_OFF

	var/datum/hive/hive = null

	var/alist/kit_cost = alist()
	var/unpack_time = 20 SECONDS
	var/ui_desc = null // How the mainframe's window describes this.
	var/max_count = 1 // How many of these a hive can have.
	var/decl/hive_system/required_system = null // The type of system that a hive has to recover before it can make these.
	var/needs_cable = FALSE // Whether this has to be unpacked on top of one of the crew's cables.

	var/max_health = 100
	var/health = 100
	var/next_attack_warning = 0

	machinery_flags = MACHINERY_FLAG_HAS_PANEL

	var/list/part_types = list() // The stock parts that we're made with.
	var/obj/item/cell/cell = null
	var/cell_type = /obj/item/cell // The power cell that we're made with, or null if we don't use one.
	var/datum/component/hive_node/power_node = null
	var/power_use = 2 KILOWATTS // How many watts we use while we're running.
	var/power_gen = 0 // The most watts that we can make, if we're a source of power. These don't use any themselves.

/obj/machinery/hive/New()
	. = ..()
	setup()
	refresh_parts()

/obj/machinery/hive/initialise()
	. = ..()
	update_icon()

/obj/machinery/hive/Destroy()
	hive?.remove_structure(src)
	power_node = null
	cell = null
	return ..()

// Sets up anything that needs to exist before our parts are checked.
/obj/machinery/hive/proc/setup()
	SHOULD_CALL_PARENT(TRUE)

	if(isnotnull(cell_type))
		cell = new cell_type(src)
	power_node = add_component(/datum/component/hive_node/structure)
	update_demand()
	power_node.connect()

/*
 * Power
 */
/obj/machinery/hive/process()
	if(isnotnull(cell))
		if(!power_node.has_power && needs_power())
			cell.use(min(HIVE_CELL_USE, cell.charge))
		else if(power_node.cell_demand)
			cell.give(HIVE_CELL_USE * power_node.powernet?.cell_share)
	if(power_gen)
		update_supply()
	else
		update_demand()
	update_icon()

// Works out how much power we need, which our powernet shares out when it next updates.
/obj/machinery/hive/proc/update_demand()
	power_node.demand = needs_power() ? power_use : 0
	power_node.cell_demand = (isnotnull(cell) && cell.charge < cell.maxcharge) ? HIVE_CELL_POWER : 0

// Returns TRUE if this can be used at the moment.
/obj/machinery/hive/proc/is_working()
	if(stat & (BROKEN | EMPED))
		return FALSE
	return power_gen ? power_node.supply > 0 : (power_node.has_power || cell?.charge >= 1)

// Returns TRUE if somebody's close enough to use us by hand.
/obj/machinery/hive/proc/can_operate_by_hand(mob/user)
	return Adjacent(user) && !user.incapacitated()

// Returns TRUE if we should be using any power, which comes from our power cell when there's nothing else powering us.
/obj/machinery/hive/proc/needs_power()
	return !power_gen

// Returns how many watts we can make at the moment.
/obj/machinery/hive/proc/get_supply()
	return 0

/obj/machinery/hive/proc/update_supply()
	power_node.set_supply(get_supply())

/datum/component/hive_node/structure/on_update(had_power)
	. = ..()
	var/obj/machinery/hive/structure = parent_datum
	if(had_power && !has_power)
		if(is_connected())
			structure.hive?.tell_player(SPAN_WARNING("There isn't enough power for your [structure.name]!"))
		else if(isnotnull(structure.hive?.get_powernet()))
			structure.hive.tell_player(SPAN_WARNING("Your [structure.name] has been cut off from the rest of your power!"))
	structure.update_icon()

// We aren't connected to the area's power.
/obj/machinery/hive/power_change()
	return

/obj/machinery/hive/get_examine_text(mob/user)
	. = ..()
	if(health < max_health / 2)
		. += SPAN_DANGER("It looks severely damaged!")
	else if(health < max_health)
		. += SPAN_WARNING("It looks slightly damaged.")
	. += get_power_text()
	if(panel_open)
		var/list/part_names = list()
		for_no_type_check(var/obj/item/part, component_parts)
			part_names += part.name
		. += SPAN_INFO("Its panel is open, showing its [english_list(part_names)].")

/obj/machinery/hive/proc/get_power_text()
	var/charge_text = isnull(cell) ? "doesn't have a power cell" : "has \a [cell] at [round(cell.percent())]%"
	if(power_node.has_power)
		return SPAN_INFO("It has power, and [charge_text].")
	return SPAN_WARNING("It [power_node.is_connected() ? "isn't getting enough power" : "isn't connected to any power"], and [charge_text].")

/*
 * Damage
 */
/obj/machinery/hive/proc/take_damage(amount)
	if(amount <= 0 || GC_DESTROYED(src))
		return
	health -= amount
	if(health <= 0)
		hive?.tell_player(SPAN_DANGER("Your [name] has been destroyed!"))
		visible_message(SPAN_DANGER("\The [src] breaks apart!"))
		on_destroyed()
		qdel(src)
		return
	if(world.time >= next_attack_warning)
		hive?.tell_player(SPAN_DANGER("Your [name] is being damaged! Its integrity is at [round(health / max_health * 100)]%."))
		next_attack_warning = world.time + 10 SECONDS

// Called when we run out of health, before we're deleted.
/obj/machinery/hive/proc/on_destroyed()
	SHOULD_CALL_PARENT(TRUE)

	make_sparks(5, FALSE, src)
	move_parts_to(loc)

/obj/machinery/hive/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		take_damage(bullet.damage)
	. = ..()

/obj/machinery/hive/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && (W.damtype == BRUTE || W.damtype == BURN))
		take_damage(W.force)

/obj/machinery/hive/attack_animal(mob/living/simple/user)
	if(user.melee_damage_upper == 0)
		return
	visible_message(SPAN_DANGER("[user] [user.attacktext] \the [src]!"))
	take_damage(rand(user.melee_damage_lower, user.melee_damage_upper))

/obj/machinery/hive/ex_act(severity)
	switch(severity)
		if(1)
			take_damage(200)
		if(2)
			take_damage(60)
		if(3)
			take_damage(30)

/obj/machinery/hive/blob_act()
	take_damage(rand(20, 40))

/*
 * Tools
 */
/obj/machinery/hive/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool) && user.a_intent != INTENT_HARM)
		if(health >= max_health)
			to_chat(user, SPAN_WARNING("Nothing to fix here!"))
			return TRUE
		var/obj/item/welding_torch/welder = tool
		if(!welder.remove_fuel(0, user))
			FEEDBACK_NOT_ENOUGH_WELDING_FUEL(user)
			return TRUE
		health = min(health + 30, max_health)
		add_fingerprint(user)
		visible_message(SPAN_NOTICE("[user] has fixed some of the damage to \the [src]!"))
		return TRUE

	if(iswrench(tool))
		user.visible_message(
			SPAN_NOTICE("[user] starts to take down \the [src]."),
			SPAN_NOTICE("You start to take down \the [src].")
		)
		playsound(src, 'sound/items/Ratchet.ogg', 50, 1)
		if(do_after(user, 10 SECONDS, src) && !GC_DESTROYED(src))
			user.visible_message(
				SPAN_NOTICE("[user] packs \the [src] into its kit."),
				SPAN_NOTICE("You pack \the [src] into its kit.")
			)
			hive?.report_outsider(user, SPAN_DANGER("[user] has taken down your [name]!"))
			pack_up()
		return TRUE

	return ..()

// Turns us back into a kit.
/obj/machinery/hive/proc/pack_up()
	SHOULD_CALL_PARENT(TRUE)

	var/obj/item/hive_kit/kit = new /obj/item/hive_kit(loc, type)
	kit.has_parts = TRUE
	move_parts_to(kit)
	transfer_fingerprints_to(kit)
	qdel(src)

/*
 * Parts
 *
 * Better stock parts and power cells can be swapped in while our panel is open. The hive can't make its own.
 */
/obj/machinery/hive/add_parts()
	component_parts = list()
	for(var/part_type in part_types)
		component_parts.Add(new part_type(src))
	return TRUE

// Returns the rating of one of our parts.
/obj/machinery/hive/proc/get_part_rating(part_type)
	var/obj/item/stock_part/part = locate(part_type) in component_parts
	return isnull(part) ? 1 : part.rating

// Returns the entry in a list which matches the rating of one of our parts.
/obj/machinery/hive/proc/get_value_by_rating(part_type, list/values)
	return values[clamp(get_part_rating(part_type), 1, length(values))]

/obj/machinery/hive/proc/move_parts_to(atom/destination)
	for_no_type_check(var/obj/item/part, component_parts)
		part.forceMove(destination)
	component_parts = list()
	cell?.forceMove(destination)
	cell = null

// Replaces our parts with whatever was packed into our kit.
/obj/machinery/hive/proc/take_parts_from(obj/item/hive_kit/kit)
	QDEL_LIST(component_parts)
	QDEL_NULL(cell)
	for(var/obj/item/stock_part/part in kit)
		part.forceMove(src)
		component_parts.Add(part)
	for(var/obj/item/cell/packed_cell in kit)
		packed_cell.forceMove(src)
		cell = packed_cell
	refresh_parts()
	update_icon()

/obj/machinery/hive/attack_by(obj/item/I, mob/user)
	if(!isrobot(user) && swap_part(I, user)) // Their modules can't be taken out.
		return TRUE
	return ..()

// Hivebots can't hold parts, so they drag them onto us from the floor instead.
/obj/machinery/hive/MouseDrop_T(atom/movable/dropping, mob/user)
	if(!isitem(dropping) || !isturf(dropping.loc) || !can_operate_by_hand(user) || !dropping.Adjacent(user))
		return
	swap_part(dropping, user)

// Swaps a stock part or power cell for the one of the same kind that we already have. Returns TRUE if we use that kind.
/obj/machinery/hive/proc/swap_part(obj/item/new_part, mob/user)
	if(!panel_open)
		return FALSE

	var/obj/item/old_part = null
	if(istype(new_part, /obj/item/cell) && isnotnull(cell_type))
		old_part = cell
		cell = new_part
	else
		var/kind = null
		for(var/part_type in part_types)
			if(istype(new_part, part_type))
				kind = part_type
				break
		if(isnull(kind))
			return FALSE
		old_part = locate(kind) in component_parts
		component_parts.Remove(old_part)
		component_parts.Add(new_part)

	if(new_part.loc == user)
		user.drop_item()
	new_part.forceMove(src)
	old_part?.forceMove(loc)
	refresh_parts()
	update_icon()
	add_fingerprint(user)
	playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
	user.visible_message(
		SPAN_INFO("[user] installs \a [new_part] in \the [src]."),
		SPAN_INFO("You install \the [new_part] in \the [src].")
	)
	return TRUE

// The power cell can be taken out while the panel's open.
/obj/machinery/hive/attack_hand(mob/user)
	. = ..()
	if(. || !panel_open || isnull(cell) || !Adjacent(user))
		return
	var/obj/item/cell/old_cell = cell
	cell = null
	old_cell.forceMove(loc)
	if(ishuman(user))
		user.put_in_hands(old_cell)
	user.visible_message(
		SPAN_INFO("[user] takes \the [old_cell] out of \the [src]."),
		SPAN_INFO("You take \the [old_cell] out of \the [src].")
	)
	hive?.report_outsider(user, SPAN_WARNING("[user] has taken the power cell out of your [name]."))
	update_icon()
	return TRUE

/*
 * Our page in the mainframe's window, see mainframe_ui.dm.
 */
/obj/machinery/hive/proc/get_ui_data(mob/living/silicon/hive_mainframe/mainframe)
	RETURN_TYPE(/alist)

	return alist(
		"id" = "\ref[src]",
		"name" = name,
		"desc" = ui_desc,
		"icon" = get_icon_css(icon, icon_state),
		"status" = get_ui_status(),
		"built" = TRUE,
		"working" = is_working(),
		"bars" = get_ui_bars(),
		"power" = get_ui_power(),
		"parts" = get_part_ui_data(),
		"in_range" = hive.is_in_range(src),
		"viewed" = mainframe.viewed_thing == src
	)

/obj/machinery/hive/proc/get_ui_status()
	if(is_working())
		return power_node.has_power ? "Running" : "On Power Cell"
	if(power_node.has_power)
		return "Not Working"
	if(power_node.is_connected())
		return "Not Enough Power"
	return isnotnull(hive.get_powernet()) ? "Disconnected" : "No Power"

// Returns a description of how much power we're using, or null if we don't use any.
/obj/machinery/hive/proc/get_ui_power()
	if(power_gen)
		return null
	if(!power_node.is_connected())
		return "None"
	return get_kilowatt_text((power_node.has_power ? power_node.demand : 0) + power_node.cell_demand * power_node.powernet.cell_share)

/obj/machinery/hive/proc/get_ui_bars()
	RETURN_TYPE(/list)

	. = list(get_hive_bar("Health", health / max_health * 100))
	if(isnotnull(cell))
		. += list(get_hive_bar("Power cell", cell.percent()))
	else if(isnotnull(cell_type))
		. += list(get_hive_bar("Power cell", 0, "No Power Cell"))

/obj/machinery/hive/proc/get_part_ui_data()
	RETURN_TYPE(/list)

	. = list()
	if(isnotnull(cell))
		. += list(alist(
			"name" = capitalize(cell.name),
			"effect" = "Lasts [get_seconds_or_minutes_text(cell.maxcharge / HIVE_CELL_USE * HIVE_PROCESS_TIME)] without power"
		))
	for(var/part_type in part_types)
		var/obj/item/stock_part/part = locate(part_type) in component_parts
		if(isnotnull(part))
			. += list(alist("name" = capitalize(part.name), "effect" = get_part_effect(part_type, part.rating)))

// Returns a description of what one of our parts does.
/obj/machinery/hive/proc/get_part_effect(part_type, rating)
	return null

// Returns a description of how quickly a part does something.
/obj/machinery/hive/proc/get_speed_text(action, rating)
	return rating > 1 ? "[action] [rating] times as fast" : "[action] at normal speed"

// Returns a number of watts as kilowatts, such as "2.5 kW".
/proc/get_kilowatt_text(watts)
	return "[round(watts / (1 KILOWATTS), 0.1)] kW"

#undef HIVE_CELL_USE
#undef HIVE_CELL_POWER