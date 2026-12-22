/*
 * Hivebot Fabricator
 *
 * Builds new hivebots from the hive's materials, one at a time.
 * It can also recycle a destroyed one, which gives the hive half of what a new one costs.
 */
#define HIVEBOT_RECYCLE_TIME (10 SECONDS)

/decl/hivebot_blueprint/fabricator
	structure_type = /obj/machinery/hivebot/fabricator
	description = "Builds new hivebots from our materials and recycles destroyed ones, one at a time, while it has power."

	kit_cost = alist(/decl/material/steel = 30 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS)
	required_system = /decl/hivebot_system/fabrication

/obj/machinery/hivebot/fabricator
	name = "hivebot fabricator"
	desc = "A tall machine with a pair of robotic arms folded up inside."
	icon_state = "fab_robot"

	part_types = list(/obj/item/stock_part/micro_laser, /obj/item/stock_part/manipulator)

	var/build_time = 1 MINUTE
	var/alist/hivebot_cost = alist(/decl/material/steel = 10 MATERIAL_SHEETS, /decl/material/glass = 5 MATERIAL_SHEETS)

	var/alist/paid_cost = null // What we spent on the hivebot that we're building, so that it can be given back. This is null if we aren't.

	var/mob/living/silicon/robot/hivebot/recycled_hivebot = null // The destroyed hivebot that we're recycling.
	var/progress = 0 // How long we've been building or recycling for.

/obj/machinery/hivebot/fabricator/Destroy()
	recycled_hivebot?.forceMove(loc)
	recycled_hivebot = null
	return ..()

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

// Returns TRUE if we're building or recycling a hivebot. We never do both at once.
/obj/machinery/hivebot/fabricator/proc/is_busy()
	return is_building() || isnotnull(recycled_hivebot)

/obj/machinery/hivebot/fabricator/proc/get_time_needed()
	return is_building() ? build_time : HIVEBOT_RECYCLE_TIME

/obj/machinery/hivebot/fabricator/needs_power()
	return is_busy()

/obj/machinery/hivebot/fabricator/process()
	if(recycled_hivebot?.loc != src)
		recycled_hivebot = null
	if(is_busy() && is_working())
		progress += HIVEBOT_PROCESS_TIME
		if(progress >= get_time_needed())
			if(is_building())
				finish_hivebot()
			else
				finish_recycling()
	..()

// Returns TRUE if we can start building a hivebot.
/obj/machinery/hivebot/fabricator/proc/can_build()
	if(is_busy() || !is_working())
		return FALSE
	return hivebot_hive.count_hivebots() < hivebot_hive.get_max_hivebots() && hivebot_hive.has_materials(hivebot_cost)

// Starts building a hivebot. Returns TRUE if successful.
/obj/machinery/hivebot/fabricator/proc/start_building()
	if(isnull(hivebot_hive) || !can_build() || !hivebot_hive.use_materials(hivebot_cost))
		return FALSE
	paid_cost = hivebot_cost.Copy()
	progress = 0
	update_demand()
	return TRUE

// Stops building, and gives back what the hivebot cost.
/obj/machinery/hivebot/fabricator/proc/cancel_building()
	if(!is_building())
		return
	hivebot_hive?.refund_materials(paid_cost, src)
	stop_building()

/obj/machinery/hivebot/fabricator/proc/stop_building()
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

/*
 * Recycling
 *
 * Destroyed hivebots are dragged onto us, by any of our hivebots.
 */
/obj/machinery/hivebot/fabricator/MouseDrop_T(atom/movable/dropping, mob/user)
	if(!istype(dropping, /mob/living/silicon/robot/hivebot))
		return ..()
	if(isturf(dropping.loc) && can_operate_by_hand(user) && dropping.Adjacent(user))
		start_recycling(dropping, user)

// Returns why we can't recycle a hivebot, or null if we can.
/obj/machinery/hivebot/fabricator/proc/get_recycle_problem(mob/living/silicon/robot/hivebot/hivebot, mob/user)
	if(isnull(hivebot_hive) || hivebot_hive.is_outsider(user))
		return "\The [src] isn't responding to you."
	if(hivebot.stat != DEAD)
		return "\The [src] only recycles destroyed hivebots."
	if(is_busy())
		return "\The [src] is busy."
	if(!is_working())
		return "\The [src] needs power."
	return null

/obj/machinery/hivebot/fabricator/proc/start_recycling(mob/living/silicon/robot/hivebot/hivebot, mob/user)
	var/problem = get_recycle_problem(hivebot, user)
	if(isnotnull(problem))
		to_chat(user, SPAN_WARNING(problem))
		return
	user.visible_message(
		SPAN_INFO("[user] feeds [hivebot] into \the [src]."),
		SPAN_INFO("You feed [hivebot] into \the [src].")
	)
	add_fingerprint(user)
	hivebot.pulledby?.stop_pulling()
	hivebot.forceMove(src)
	recycled_hivebot = hivebot
	progress = 0
	update_demand()

/obj/machinery/hivebot/fabricator/proc/finish_recycling()
	var/hivebot_name = recycled_hivebot.name
	recycled_hivebot.cell?.forceMove(loc)
	recycled_hivebot.cell = null
	recycled_hivebot.drop_fitted_parts(loc)
	QDEL_NULL(recycled_hivebot)
	update_demand()
	make_sparks(3, TRUE, src)
	visible_message(SPAN_INFO("\The [src] finishes recycling [hivebot_name]."))
	if(isnull(hivebot_hive))
		return

	var/alist/recovered = alist()
	for(var/material_type, amount in hivebot_cost)
		recovered[material_type] = floor(amount / 2 / (1 MATERIAL_SHEET)) MATERIAL_SHEETS
	hivebot_hive.refund_materials(recovered, src)
	hivebot_hive.tell_player(SPAN_NOTICE("Your [name] has recycled [hivebot_name] into [get_cost_text(recovered)]."))

/obj/machinery/hivebot/fabricator/pack_up()
	cancel_building()
	. = ..()

/obj/machinery/hivebot/fabricator/get_examine_text(mob/user)
	. = ..()
	if(is_building())
		. += SPAN_INFO("It's building something.")
	else if(isnotnull(recycled_hivebot))
		. += SPAN_INFO("It's taking [recycled_hivebot] apart.")

/obj/machinery/hivebot/fabricator/get_ui_status()
	if(is_working())
		if(isnotnull(recycled_hivebot))
			return "Recycling"
		return is_building() ? "Building" : "Ready"
	return ..()

/obj/machinery/hivebot/fabricator/get_ui_bars()
	. = ..()
	if(is_busy())
		var/time_needed = get_time_needed()
		. += list(get_hivebot_bar("Progress", progress / time_needed * 100, "[round(progress / (1 SECOND))] of [round(time_needed / (1 SECOND))] seconds", null, "good"))

/obj/machinery/hivebot/fabricator/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	.["fabricator"] = alist(
		"building" = is_building(),
		"cost" = mainframe.get_cost_ui_data(hivebot_cost),
		"count" = "[hivebot_hive.count_hivebots()] / [hivebot_hive.get_max_hivebots()]",
		"available" = can_build()
	)

/obj/machinery/hivebot/fabricator/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/micro_laser)
			return "A hivebot costs [get_cost_text(hivebot_cost)]"
		if(/obj/item/stock_part/manipulator)
			return "Builds one in [round(build_time / (1 SECOND))] seconds"

#undef HIVEBOT_RECYCLE_TIME