/*
 * Attack Mainframe
 *
 * What happens when a hivebot mainframe clicks on something, however far away it is.
 */
// Called when a mainframe clicks on us. Returns TRUE if that did something, which is only opening the menu of orders by default.
/atom/proc/attack_mainframe(mob/living/silicon/hivebot_mainframe/mainframe)
	if(!length(mainframe.picked_summoned))
		return FALSE
	mainframe.open_order_menu(src)
	return TRUE

// Opens our own window.
/mob/living/silicon/hivebot_mainframe/attack_mainframe(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	if(. || mainframe != src)
		return
	ui_interact(src)
	return TRUE

/mob/living/silicon/robot/hivebot/attack_mainframe(mob/living/silicon/hivebot_mainframe/mainframe)
	return ..() || mainframe.control_shell(src)

// Picks us, unless we already are or we belong to another hive.
/mob/living/simple/hostile/hivebot/summoned/attack_mainframe(mob/living/silicon/hivebot_mainframe/mainframe)
	if(hivebot_hive != mainframe.hivebot_hive)
		return ..()
	var/is_picked = (src in mainframe.picked_summoned)
	answer_click(is_picked)
	if(is_picked)
		return ..()
	mainframe.toggle_picked(src)
	return TRUE

// Opens our page in its window, unless we belong to another hive.
/obj/machinery/hivebot/attack_mainframe(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	if(. || hivebot_hive != mainframe.hivebot_hive)
		return
	mainframe.open_page(src)
	return TRUE

// Opens or closes us.
/obj/machinery/door/airlock/hivebot/attack_mainframe(mob/living/silicon/hivebot_mainframe/mainframe)
	. = ..()
	if(.)
		return
	attack_ai(mainframe)
	return TRUE