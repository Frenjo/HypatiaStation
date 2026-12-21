/*
 * Hivebot Fabricator
 *
 * Builds new hivebots from the hive's materials, one at a time.
 */
/decl/hivebot_blueprint/fabricator
	structure_type = /obj/machinery/hivebot/fabricator
	description = "Builds new hivebots from our materials, one at a time, while it has power."

	kit_cost = alist(/decl/material/steel = 30 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS)
	required_system = /decl/hivebot_system/fabrication

/obj/machinery/hivebot/fabricator
	name = "hivebot fabricator"
	desc = "A tall machine with a pair of robotic arms folded up inside."
	icon_state = "fab_robot"

	part_types = list(/obj/item/stock_part/micro_laser, /obj/item/stock_part/manipulator)

	var/build_time = 1 MINUTE
	var/alist/hivebot_cost = alist(/decl/material/steel = 10 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS)

	var/build_progress = 0
	var/alist/paid_cost = null // What we spent on the hivebot that we're building, so that it can be given back. This is null if we aren't.

/obj/machinery/hivebot/fabricator/refresh_parts()
	. = ..()
	var/static/list/time_by_rating = list(60 SECONDS, 50 SECONDS, 40 SECONDS, 30 SECONDS)
	var/static/list/steel_by_rating = list(10, 9, 8, 7)
	var/static/list/glass_by_rating = list(5, 5, 4, 4)
	build_time = get_value_by_rating(/obj/item/stock_part/manipulator, time_by_rating)
	hivebot_cost = alist(
		/decl/material/steel = get_value_by_rating(/obj/item/stock_part/micro_laser, steel_by_rating) MATERIAL_SHEETS,
		/decl/material/glass = get_value_by_rating(/obj/item/stock_part/micro_laser, glass_by_rating) MATERIAL_SHEETS
	)

/obj/machinery/hivebot/fabricator/proc/is_building()
	return isnotnull(paid_cost)

/obj/machinery/hivebot/fabricator/needs_power()
	return is_building()

/obj/machinery/hivebot/fabricator/process()
	if(is_building() && is_working())
		build_progress += HIVEBOT_PROCESS_TIME
		if(build_progress >= build_time)
			finish_hivebot()
	..()

// Returns why we can't start building a hivebot, or null if we can.
/obj/machinery/hivebot/fabricator/proc/get_build_problem()
	if(is_building())
		return "It's already building one."
	if(hivebot_hive.count_hivebots() >= hivebot_hive.get_max_hivebots())
		return "We can't have any more hivebots."
	if(!is_working())
		return "It needs power."
	if(!hivebot_hive.has_materials(hivebot_cost))
		return "We don't have enough materials."
	return null

// Starts building a hivebot. Returns TRUE if successful.
/obj/machinery/hivebot/fabricator/proc/start_building()
	if(isnull(hivebot_hive) || isnotnull(get_build_problem()) || !hivebot_hive.use_materials(hivebot_cost))
		return FALSE
	paid_cost = hivebot_cost.Copy()
	build_progress = 0
	update_demand()
	return TRUE

// Stops building, and gives back what the hivebot cost.
/obj/machinery/hivebot/fabricator/proc/cancel_building()
	if(!is_building())
		return
	hivebot_hive?.refund_materials(paid_cost, src)
	stop_building()

/obj/machinery/hivebot/fabricator/proc/stop_building()
	build_progress = 0
	paid_cost = null
	update_demand()

/obj/machinery/hivebot/fabricator/proc/finish_hivebot()
	stop_building()
	var/mob/living/silicon/robot/hivebot/hivebot = new /mob/living/silicon/robot/hivebot/unformatted(get_open_turf_beside(src))
	hivebot.fabricated = TRUE
	visible_message(SPAN_INFO("\The [src] finishes building [hivebot]."))
	if(isnull(hivebot_hive))
		return
	hivebot_hive.add_hivebot(hivebot)
	hivebot_hive.hivebots_built++
	hivebot_hive.tell_player(SPAN_NOTICE("Your [name] has finished building [hivebot]."))

/obj/machinery/hivebot/fabricator/pack_up()
	cancel_building()
	. = ..()

/obj/machinery/hivebot/fabricator/get_examine_text(mob/user)
	. = ..()
	if(is_building())
		. += SPAN_INFO("It's building something.")

/obj/machinery/hivebot/fabricator/get_ui_status()
	if(is_working())
		return is_building() ? "Building" : "Ready"
	return ..()

/obj/machinery/hivebot/fabricator/get_ui_bars()
	. = ..()
	if(is_building())
		. += list(get_hivebot_bar("Building a hivebot", build_progress / build_time * 100, "[round(build_progress / (1 SECOND))] of [round(build_time / (1 SECOND))] seconds", null, "good"))

/obj/machinery/hivebot/fabricator/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	.["fabricator"] = alist(
		"building" = is_building(),
		"cost" = mainframe.get_cost_ui_data(hivebot_cost),
		"count" = "[hivebot_hive.count_hivebots()] / [hivebot_hive.get_max_hivebots()]",
		"problem" = get_build_problem()
	)

/obj/machinery/hivebot/fabricator/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/micro_laser)
			return "A hivebot costs [get_cost_text(hivebot_cost)]"
		if(/obj/item/stock_part/manipulator)
			return "Builds one in [round(build_time / (1 SECOND))] seconds"