/*
 * Hivebot Warp Beacon
 *
 * Brings hivebots home. They have to stay still and unharmed while they warp, and each warp uses a lot of the beacon's charge.
 * It only uses its power cell to warp, which it refills from the hive's power.
 * It can also use a warp's worth of charge to summon some simple hivebots from elsewhere, see hivebot_summoned.dm.
 */
#define WARP_CHARGE 5000
#define WARP_SPARK_INTERVAL (2 SECONDS)

/decl/hivebot_blueprint/warp_beacon
	structure_type = /obj/machinery/hivebot/warp_beacon
	description = "Brings our hivebots home from anywhere in range. They have to stay still while they warp, and it needs to recharge afterwards. It can also summon simpler hivebots."

	kit_cost = alist(/decl/material/steel = 30 MATERIAL_SHEETS, /decl/material/glass = 10 MATERIAL_SHEETS, /decl/material/gold = 5 MATERIAL_SHEETS)
	unpack_time = 30 SECONDS
	required_system = /decl/hivebot_system/expansion

/obj/machinery/hivebot/warp_beacon
	name = "hivebot warp beacon"
	desc = "A low metal pad with glowing yellow lines across it. The air around it smells of ozone."
	icon_state = "hivebot_beacon"

	part_types = list(/obj/item/stock_part/scanning_module, /obj/item/stock_part/capacitor)
	cell_type = /obj/item/cell/apc

	var/warp_time = 10 SECONDS // How long a hivebot has to stay still for.
	var/warp_cooldown = 5 MINUTES // How long each hivebot has to wait before it can warp again.

/obj/machinery/hivebot/warp_beacon/refresh_parts()
	. = ..()
	var/static/list/time_by_rating = list(10 SECONDS, 8 SECONDS, 6 SECONDS, 4 SECONDS)
	var/static/list/cooldown_by_rating = list(5 MINUTES, 4 MINUTES, 3 MINUTES, 2 MINUTES)
	warp_time = get_value_by_rating(/obj/item/stock_part/scanning_module, time_by_rating)
	warp_cooldown = get_value_by_rating(/obj/item/stock_part/capacitor, cooldown_by_rating)

// We only use power to refill our cell.
/obj/machinery/hivebot/warp_beacon/needs_power()
	return FALSE

/obj/machinery/hivebot/warp_beacon/is_working()
	return !(stat & (BROKEN | EMPED)) && cell?.charge >= WARP_CHARGE

/obj/machinery/hivebot/warp_beacon/update_icon()
	icon_state = is_working() ? "hivebot_beacon" : "hivebot_beacon-off"

/obj/machinery/hivebot/warp_beacon/get_ui_status()
	if(is_working())
		return "Ready"
	if(stat & (BROKEN | EMPED))
		return "Not Working"
	if(isnull(cell))
		return "No Power Cell"
	return power_node.has_power ? "Charging" : "Not Enough Charge"

// We're only a problem if we aren't on our way to being ready.
/obj/machinery/hivebot/warp_beacon/has_ui_problem()
	return ..() && !power_node.has_power

// Our power cell is only for warping.
/obj/machinery/hivebot/warp_beacon/get_cell_effect()
	var/warps = floor(cell.maxcharge / WARP_CHARGE)
	return warps ? "Holds enough for [warps] warp\s" : "Can't hold enough for a warp"

/obj/machinery/hivebot/warp_beacon/get_part_effect(part_type, rating)
	switch(part_type)
		if(/obj/item/stock_part/scanning_module)
			return "Hivebots stay still for [round(warp_time / (1 SECOND))] seconds"
		if(/obj/item/stock_part/capacitor)
			return "Each hivebot can warp every [get_minutes_text(warp_cooldown / (1 MINUTE))]"

/*
 * Warping
 */
/mob/living/silicon/robot/hivebot
	var/is_warping = FALSE
	var/next_warp_time = 0

/mob/living/silicon/robot/hivebot/proc/warp_home_verb()
	set category = "Robot Commands"
	set name = "Warp Home"
	set desc = "Warp back to one of your hive's warp beacons. You have to stay still while you warp."

	var/list/obj/machinery/hivebot/warp_beacon/beacons = list()
	for(var/obj/machinery/hivebot/warp_beacon/possible_beacon in hivebot_hive?.structures)
		beacons.Add(possible_beacon)
	if(!length(beacons))
		to_chat(src, SPAN_WARNING("We don't have a warp beacon."))
		return
	var/obj/machinery/hivebot/warp_beacon/beacon = hivebot_hive.ask_for_structure(src, beacons, "Which warp beacon do you want to go to?")
	if(isnull(beacon))
		return
	var/problem = beacon.get_warp_problem(src)
	if(isnotnull(problem))
		to_chat(src, SPAN_WARNING(problem))
		return
	beacon.warp(src)

// Returns why a hivebot can't warp to us at the moment, or null if it can.
/obj/machinery/hivebot/warp_beacon/proc/get_warp_problem(mob/living/silicon/robot/hivebot/hivebot)
	if(hivebot.is_warping)
		return "It's already warping."
	if(hivebot.stat == DEAD)
		return "It's been destroyed."
	if(!is_working())
		return "The warp beacon needs more charge."
	if(!hivebot_hive.is_in_range(src))
		return "The warp beacon is out of range."
	if(!hivebot_hive.is_in_range(hivebot))
		return "It's out of range."
	if(!isturf(hivebot.loc))
		return "It can't warp from inside of something."
	if(get_dist(hivebot, src) <= 1 && hivebot.z == z)
		return "It's already at the warp beacon."
	if(world.time < hivebot.next_warp_time)
		return "It can warp again in [get_seconds_or_minutes_text(hivebot.next_warp_time - world.time)]."
	return null

// Warps a hivebot to us, as long as it stays still and isn't hurt. Returns TRUE if it gets here.
/obj/machinery/hivebot/warp_beacon/proc/warp(mob/living/silicon/robot/hivebot/hivebot)
	if(isnotnull(get_warp_problem(hivebot)))
		return FALSE
	var/turf/start = hivebot.loc
	var/start_damage = hivebot.getBruteLoss() + hivebot.getFireLoss() // Its health isn't updated until its next Life().
	var/end_time = world.time + warp_time
	var/next_spark = 0
	var/interrupted = FALSE
	hivebot.is_warping = TRUE
	hivebot.visible_message(SPAN_WARNING("[hivebot] starts to crackle with energy!"))
	hivebot_hive.tell_player(SPAN_NOTICE("[hivebot] starts to warp home. It has to stay still for [round(warp_time / (1 SECOND))] seconds."))
	while(world.time < end_time)
		if(GC_DESTROYED(src) || GC_DESTROYED(hivebot) || hivebot.stat == DEAD || hivebot.loc != start || hivebot.getBruteLoss() + hivebot.getFireLoss() > start_damage)
			interrupted = TRUE
			break
		if(world.time >= next_spark)
			make_sparks(3, TRUE, hivebot)
			next_spark = world.time + WARP_SPARK_INTERVAL
		sleep(5)

	if(GC_DESTROYED(hivebot))
		return FALSE
	hivebot.is_warping = FALSE
	if(interrupted)
		hivebot.hivebot_hive?.tell_player(SPAN_WARNING("[hivebot]'s warp has been interrupted."))
		return FALSE
	var/problem = get_warp_problem(hivebot) // We might have lost our charge.
	if(isnotnull(problem))
		hivebot_hive?.tell_player(SPAN_WARNING("[hivebot] couldn't warp. [problem]"))
		return FALSE

	var/turf/destination = get_open_turf_beside(src)
	hivebot.stop_pulling() // Only the hivebot comes along.
	do_teleport(hivebot, destination)
	if(hivebot.loc != destination) // Something that it's carrying can't be teleported.
		hivebot_hive.tell_player(SPAN_WARNING("[hivebot] couldn't warp."))
		return FALSE
	cell.use(WARP_CHARGE)
	update_icon()
	flick("hivebot_beacon-warp", src)
	hivebot.next_warp_time = world.time + warp_cooldown
	hivebot_hive.tell_player(SPAN_NOTICE("[hivebot] has warped home."))
	return TRUE

/*
 * Summoning
 */
/obj/machinery/hivebot/warp_beacon/var/static/list/summon_types = list(
	/mob/living/simple/hostile/hivebot/summoned,
	/mob/living/simple/hostile/hivebot/summoned/armed,
	/mob/living/simple/hostile/hivebot/summoned/rapid,
	/mob/living/simple/hostile/hivebot/summoned/strong,
	/mob/living/simple/hostile/hivebot/summoned/ember
)

// Returns how many of one kind of hivebot we'd bring, which is fewer than usual if there isn't room for all of them.
/obj/machinery/hivebot/warp_beacon/proc/get_summon_amount(mob/living/simple/hostile/hivebot/summoned/summoned_type)
	. = min(
		initial(summoned_type.summon_amount),
		initial(summoned_type.summon_limit) - hivebot_hive.count_summoned(summoned_type),
		HIVEBOT_MAX_SUMMONED - length(hivebot_hive.summoned)
	)
	return max(., 0)

/obj/machinery/hivebot/warp_beacon/proc/can_summon(summoned_type)
	return is_reachable() && get_summon_amount(summoned_type) > 0

// Summons some simple hivebots of one kind, which guard us until they're told to do something else.
/obj/machinery/hivebot/warp_beacon/proc/summon_hivebots(mob/living/simple/hostile/hivebot/summoned/summoned_type)
	if(!(summoned_type in summon_types) || !can_summon(summoned_type))
		return
	cell.use(WARP_CHARGE)
	update_icon()
	flick("hivebot_beacon-warp", src)
	playsound(src, 'sound/effects/EMPulse.ogg', 25, 1)
	var/amount = get_summon_amount(summoned_type)
	visible_message(SPAN_WARNING("\The [src] turns on, and [amount == 1 ? "a hivebot appears" : "some hivebots appear"] beside it!"))
	for(var/i in 1 to amount)
		var/mob/living/simple/hostile/hivebot/summoned/hivebot = new summoned_type(get_open_turf_beside(src), hivebot_hive)
		hivebot.give_order(GET_DECL_INSTANCE(/decl/hivebot_order/guard), src)
	hivebot_hive.tell_player(SPAN_NOTICE("You summon [amount] [initial(summoned_type.name)]\s. Click on hivebots to pick them, then on something else to give them an order."))

/obj/machinery/hivebot/warp_beacon/get_ui_data(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	var/list/types = list()
	for(var/mob/living/simple/hostile/hivebot/summoned/summoned_type as anything in summon_types)
		var/state = initial(summoned_type.icon_state)
		types += list(alist(
			"id" = "[summoned_type]",
			"name" = "[get_summon_amount(summoned_type) || initial(summoned_type.summon_amount)] [initial(summoned_type.kind_name)]",
			"icon" = get_icon_css(initial(summoned_type.icon), state, list("eyes-[state]", "tools-[state]")),
			"available" = can_summon(summoned_type)
		))
	.["summoning"] = alist(
		"count" = "[length(hivebot_hive.summoned)] / [HIVEBOT_MAX_SUMMONED]",
		"types" = types
	)

#undef WARP_CHARGE
#undef WARP_SPARK_INTERVAL