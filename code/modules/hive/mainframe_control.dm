/*
 * Hivebot Control
 */
/mob/living/silicon/hive_mainframe/verb/take_control()
	set category = PANEL_SILICON_COMMANDS
	set name = "Take Control"
	set desc = "Remotely control one of your hivebots."

	select_shell()

// We can also take control of a hivebot by clicking on it.
/mob/living/silicon/hive_mainframe/UnarmedAttack(atom/A, proximity_flag)
	if(istype(A, /mob/living/silicon/robot/hivebot))
		control_shell(A)

/mob/living/silicon/hive_mainframe/RangedAttack(atom/A, params)
	if(istype(A, /mob/living/silicon/robot/hivebot))
		control_shell(A)

// Creates the hivebot that every mainframe starts with.
/mob/living/silicon/hive_mainframe/proc/create_starting_hivebot()
	var/turf/location = GET_TURF(src)
	if(isnull(location))
		return
	for(var/turf/open/place in orange(1, location))
		if(!isspace(place) && !is_blocked_turf(place))
			location = place
			break
	hive.add_hivebot(new /mob/living/silicon/robot/hivebot(location))

// Slowly recharges any of our hivebots which are next to us.
/mob/living/silicon/hive_mainframe/proc/recharge_hivebots()
	for(var/mob/living/silicon/robot/hivebot/hivebot in range(1, src))
		if(hivebot.hive == hive && hivebot.stat != DEAD)
			hivebot.cell?.give(hivebot_recharge_rate)

// Warns our player if we're attacked while they're away.
/mob/living/silicon/hive_mainframe/proc/check_for_attacks()
	if(health < last_health && isnotnull(deployed_shell) && world.time >= next_attack_warning)
		to_chat(deployed_shell, SPAN_DANGER("Your mainframe is being damaged! Its integrity is at [round(health / maxHealth * 100)]%."))
		next_attack_warning = world.time + 10 SECONDS
	last_health = health

// Moves our player into a hivebot when we're destroyed, so they only die if there are none left.
/mob/living/silicon/hive_mainframe/proc/move_to_hivebot()
	var/mob/living/silicon/robot/hivebot/new_body = deployed_shell
	if(isnull(new_body))
		if(isnull(mind) || isnull(key))
			return
		new_body = hive.get_nearest_empty_hivebot(src)
		if(isnull(new_body))
			return

	deployed_shell = null
	new_body.become_main_body(src)
	mind?.transfer_to(new_body) // It's already in there if they were controlling it.
	new_body.updateicon()
	to_chat(new_body, SPAN_DANGER("Your mainframe has been destroyed! This hivebot is all that you have left, so you'll die if it's destroyed too."))
	to_chat(new_body, "<b>You can't move to another hivebot, or rebuild your mainframe.</b>")