/*
 * Hivebot Report
 *
 * Every hive that woke up is described at the end of the round, whatever it did.
 */
GLOBAL_GLOBL_LIST_NEW(datum/hivebot_hive/awakened_hivebot_hives)

/datum/hivebot_hive
	var/mainframe_name = null // What our mainframe was called when it was destroyed.
	var/awakened_place = null
	var/list/player_keys = list() // Everybody who's played our mainframe.

	var/mob/living/silicon/robot/hivebot/last_body = null // The hivebot that our player escaped to when our mainframe was destroyed.
	var/last_body_name = null

	var/hivebots_built = 0
	var/hivebots_lost = 0
	var/structures_built = 0
	var/sheets_given = 0 // How many sheets of materials the crew has put in our stores.

// Called whenever somebody new takes over our mainframe.
/datum/hivebot_hive/proc/add_player(mob/player)
	if(isnull(awakened_place))
		awakened_place = get_rough_location(mainframe)
		GLOBL.awakened_hivebot_hives.Add(src)
	player_keys |= player.key

/datum/hivebot_hive/proc/lose_mainframe()
	end_call_early()
	silence_implants()
	silence_links()
	stop_survey()
	QDEL_NULL(gps)
	mainframe_name = mainframe.name
	mainframe = null

/datum/hivebot_hive/proc/lose_hivebot(mob/living/silicon/robot/hivebot/hivebot)
	hivebots_lost++
	if(hivebot == last_body)
		last_body = null
	remove_hivebot(hivebot)

/datum/hivebot_hive/proc/is_on_station(atom/thing)
	var/turf/place = GET_TURF(thing)
	return isnotnull(place) && isstationlevel(place.z)

// These return where something is, as roughly as the station can tell.
/datum/hivebot_hive/proc/get_rough_place(atom/thing)
	return is_on_station(thing) ? station_name() : "the asteroid"

/datum/hivebot_hive/proc/get_rough_location(atom/thing)
	return "[is_on_station(thing) ? "aboard" : "on"] [get_rough_place(thing)]"

/datum/hivebot_hive/proc/get_report()
	var/list/lines = list("<FONT size = 2><B>A hive awoke [awakened_place]:</B></FONT>")
	lines += "The mainframe was <b>[mainframe?.name || mainframe_name]</b> (played by [english_list(player_keys)]), [get_mainframe_fate()]."
	if(length(autonomous_keys))
		lines += "Its autonomous hivebots were played by [english_list(autonomous_keys)]."
	if(length(linked_ai_names))
		lines += "Its hivebots were also controlled by [english_list(linked_ai_names)]."
	if(length(implanted_names))
		lines += "It was linked to [english_list(implanted_names)] through implants."
	lines += get_call_report()
	if(call_state == HIVEBOT_CALL_ECHOED && !istype(purpose, /decl/hivebot_purpose/keep_calling))
		var/decl/hivebot_purpose/keep_calling/keep_calling = GET_DECL_INSTANCE(/decl/hivebot_purpose/keep_calling)
		lines += get_purpose_report("At first, its purpose was to", keep_calling, keep_calling.goal_amount)
		lines += get_purpose_report("After the echo, its purpose was to", purpose, goal_progress)
	else if(isnotnull(purpose))
		lines += get_purpose_report("Its purpose was to", purpose, goal_progress)
		if(call_state == HIVEBOT_CALL_ECHOED)
			lines += "After the echo, it never found a new purpose."
	else if(call_state == HIVEBOT_CALL_UNANSWERED)
		lines += "It never found a new purpose."

	var/list/things_built = list("[hivebots_built] hivebot\s")
	if(structures_built)
		things_built += "[structures_built] structure\s"
	lines += "It built [english_list(things_built)][hivebots_lost ? ", and lost [hivebots_lost] hivebot\s" : ""]."
	if(length(made_circuits))
		lines += "It made [length(made_circuits)] hivebot circuit\s."
	if(round(sheets_given))
		lines += "The crew gave it [round(sheets_given)] sheet\s of materials."
	return jointext(lines, "<br>")

// Describes a purpose that we had, and how far we got with its goal.
/datum/hivebot_hive/proc/get_purpose_report(intro, decl/hivebot_purpose/reported, progress)
	var/goal_report = reported.get_report(progress, src)
	return "[intro] <b>[lowertext(reported.name)]</b>. [reported.law][isnotnull(goal_report) ? "<br>[goal_report]" : ""]"

/datum/hivebot_hive/proc/get_mainframe_fate()
	if(isnotnull(mainframe))
		return "which survived"
	if(isnull(last_body_name))
		return "which was destroyed"
	return "which was destroyed. Its player escaped in [last_body_name], which [isnull(last_body) ? "was destroyed as well" : "survived"]"

/datum/hivebot_hive/proc/get_call_report()
	var/called = "It called home"
	if(calls_sent > 1)
		called += calls_sent == 2 ? " twice" : " three times"
	switch(call_state)
		if(HIVEBOT_CALL_ECHOED)
			return "[called]. Only an echo came back."
		if(HIVEBOT_CALL_UNANSWERED)
			return "[called]. Nobody answered."
		if(HIVEBOT_CALL_SILENCE)
			return "[called], and was still waiting for an answer."
		if(HIVEBOT_CALL_RUNNING)
			if(calls_sent)
				return "[called], and was calling again."
	return has_tried_calling ? "It tried to call home, but never finished." : "It never called home."