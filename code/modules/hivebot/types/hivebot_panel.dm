/*
 * Hivebot Panel
 *
 * Hivebots have the same window as other robots, but it's about their hive instead of an AI. See robot_panel.dm for the rest of it.
 */
/mob/living/silicon/robot/hivebot/get_panel_theme()
	return "hivebot"

/mob/living/silicon/robot/hivebot/get_law_sync_ui_data()
	var/is_syncing = isnull(get_law_sync_problem())
	return alist("name" = "Law sync", "text" = is_syncing ? "Working" : "Signal lost", "good" = is_syncing)

/mob/living/silicon/robot/hivebot/get_network_ui_data()
	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive?.mainframe
	. = alist(
		"label" = "Mainframe",
		"tab_name" = "Hive",
		"name" = mainframe?.name,
		"status" = "Not connected",
		"online" = FALSE,
		"members" = list()
	)
	if(isnull(mainframe))
		return
	if(!can_sync_laws())
		.["status"] = "Signal lost"
		return
	.["status"] = "Online"
	.["online"] = TRUE
	if(panel_tab != "network")
		return
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebot_hive.hivebots)
		.["members"] += list(hivebot.get_member_ui_data())