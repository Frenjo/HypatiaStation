/*
 * Hivebot Control
 */
/mob/living/silicon/hivebot_mainframe/verb/take_control()
	set category = PANEL_SILICON_COMMANDS
	set name = "Take Control"
	set desc = "Remotely control one of your hivebots."

	select_shell()

// The button which does the same thing.
/datum/action/deploy_to_shell/hivebot
	name = "Take Control"
	button_icon_state = "hivebot_main_control"

// We can also take control of a hivebot by clicking on it, or open our window by clicking on ourselves.
// Clicking on a summoned hivebot picks it instead, and then clicking on anything else opens a menu of orders. See hivebot_orders.dm.
/mob/living/silicon/hivebot_mainframe/UnarmedAttack(atom/A, proximity_flag)
	if(A == src && !length(picked_summoned))
		ui_interact(src)
	else
		RangedAttack(A)

/mob/living/silicon/hivebot_mainframe/RangedAttack(atom/A, params)
	if(A in (hivebot_hive.summoned - picked_summoned))
		toggle_picked(A)
	else if(length(picked_summoned))
		open_order_menu(A)
	else if(istype(A, /mob/living/silicon/robot/hivebot))
		control_shell(A)
	else if(istype(A, /obj/machinery/door/airlock/hivebot))
		A.attack_ai(src)

// Creates a basic hivebot next to us.
/mob/living/silicon/hivebot_mainframe/proc/create_hivebot()
	var/turf/location = get_open_turf_beside(src)
	if(isnotnull(location))
		hivebot_hive.hivebots_built++
		hivebot_hive.add_hivebot(new /mob/living/silicon/robot/hivebot(location))

// Returns TRUE if we're controlling a hivebot, or there's one that we could be. Any which are out of power or range don't count, as
// we'd have no way of getting them back. One with an AI inside does, as we can cut its link.
/mob/living/silicon/hivebot_mainframe/proc/has_usable_hivebot()
	if(isnotnull(deployed_shell))
		return TRUE
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebot_hive.hivebots)
		if(hivebot.has_ai_inside() || hivebot.can_be_controlled_by(src))
			return TRUE
	return !!length(get_available_shells()) // There might be one that's lost its own mainframe.

// Slowly builds a free hivebot if we don't have any that we can use, so that we're never stuck without one.
/mob/living/silicon/hivebot_mainframe/proc/handle_replacement_hivebot()
	if(!is_awake() || has_usable_hivebot())
		if(isnotnull(replacement_finish_time))
			replacement_finish_time = null
			to_chat(src, SPAN_NOTICE("You have a working hivebot again, so you stop assembling another."))
		return

	if(isnull(replacement_finish_time))
		replacement_finish_time = world.time + replacement_time
		to_chat(src, SPAN_WARNING("You don't have any working hivebots, so you start to assemble another. This will take [replacement_time / (1 MINUTE)] minutes."))
	else if(world.time >= replacement_finish_time)
		replacement_finish_time = null
		create_hivebot()
		visible_message(SPAN_INFO("\The [src] finishes assembling a hivebot."), SPAN_NOTICE("You finish assembling a new hivebot."))

/mob/living/silicon/hivebot_mainframe/proc/get_replacement_text()
	return "[max(0, round((replacement_finish_time - world.time) / (1 SECOND)))] seconds left"

// Recharges and restocks any of our hivebots which are next to us.
/mob/living/silicon/hivebot_mainframe/proc/recharge_hivebots()
	for(var/mob/living/silicon/robot/hivebot/hivebot in range(1, src))
		if(hivebot.hivebot_hive == hivebot_hive && hivebot.stat != DEAD)
			hivebot.cell?.give(hivebot_recharge_rate)
			hivebot.model?.respawn_consumable(hivebot)

// Warns our player if we're attacked while they're away, and anybody with an implant.
/mob/living/silicon/hivebot_mainframe/proc/check_for_attacks()
	if(health < last_health && world.time >= next_attack_warning)
		if(isnotnull(deployed_shell))
			to_chat(deployed_shell, SPAN_DANGER("Your mainframe is being damaged! Its integrity is at [round(health / maxHealth * 100)]%."))
		for_no_type_check(var/obj/item/implant/hivebot/implant, hivebot_hive.implants)
			implant.warn_of_attack()
		next_attack_warning = world.time + 10 SECONDS
	last_health = health

// Moves our player into a hivebot when we're destroyed, so they only die if there are none left.
/mob/living/silicon/hivebot_mainframe/proc/move_to_hivebot()
	hivebot_hive?.send_ais_back() // This is first, as it empties hivebots that we could move to.
	var/mob/living/silicon/robot/hivebot/new_body = deployed_shell
	if(isnull(new_body))
		if(isnull(mind) || isnull(key))
			return
		new_body = hivebot_hive.get_nearest_empty_hivebot(src)
		if(isnull(new_body))
			return

	deployed_shell = null
	new_body.become_main_body(src)
	hivebot_hive.last_body = new_body
	hivebot_hive.last_body_name = new_body.name
	mind?.transfer_to(new_body) // It's already in there if they were controlling it.
	new_body.updateicon()
	to_chat(new_body, SPAN_DANGER("Your mainframe has been destroyed! This hivebot is all that you have left, so you'll die if it's destroyed too."))
	to_chat(new_body, "<b>You can't move to another hivebot, or rebuild your mainframe.</b>")