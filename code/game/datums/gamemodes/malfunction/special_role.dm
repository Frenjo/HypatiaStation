/decl/special_role/malf_ai
	name = "Malfunctioning AI"

	role_type = SPECIAL_ROLE_MALF_AI
	ban_name = "malf AI"

	report_name = "malfunctioning AI"
	report_game_mode = /datum/game_mode/malfunction

	panel_order = 8
	can_give_in_panel = TRUE
	removal_text = "You have been patched! You are no longer malfunctioning!"

	create_order = 5
	create_label = "Make Malf AI"
	create_log_name = "a malf AI"
	create_amount = 1

	roundstart_amount = INFINITY // Every AI that starts the round malfunctions.

	var/apcs_needed = 3 // How many APCs have to be hacked for the takeover to start and to keep going.
	var/list/obj/machinery/power/apc/hacked_apcs = list() // Every working APC on the station which has been hacked.

	var/takeover_time_left = 1800 // In seconds, for the minimum number of APCs. Hacking more makes it run down faster.
	var/takeover_declared = FALSE
	var/station_captured = FALSE
	var/deciding_explosion = FALSE // Whether the AI is still choosing whether to blow up the station.

/decl/special_role/malf_ai/setup(mob/living/silicon/ai/malf)
	. = ..()
	grant_malf_powers(malf)
	greet_malf(malf)

// The players who want this have already been given the AI job.
/decl/special_role/malf_ai/get_roundstart_candidates(datum/game_mode/mode)
	. = list()
	for(var/mob/dead/new_player/player in GLOBL.dead_mob_list)
		if(player.mind?.assigned_job?.type == /datum/job/ai && !is_banned(player))
			. += player.mind

/decl/special_role/malf_ai/on_removal(datum/mind/malf)
	. = ..()
	var/mob/living/silicon/ai/body = get_ai_body(malf)
	if(isnull(body))
		return

	revoke_malf_powers(body)
	if(isnotnull(body.parent)) // They're inside of an APC, so their core needs to be patched too.
		revoke_malf_powers(body.parent)
	body.show_laws()

// Returns the AI that the provided mind belongs to, even if its player is controlling a shell.
/decl/special_role/malf_ai/proc/get_ai_body(datum/mind/malf)
	RETURN_TYPE(/mob/living/silicon/ai)

	if(isnull(malf.current))
		return null
	if(isAI(malf.current))
		return malf.current
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		if(ai.deployed_shell == malf.current)
			return ai

/decl/special_role/malf_ai/is_alive(datum/mind/malf)
	var/mob/living/silicon/ai/body = get_ai_body(malf)
	return isnotnull(body) && body.stat != DEAD

/decl/special_role/malf_ai/get_fate(datum/mind/malf)
	if(isnull(malf.current))
		return "hardware destroyed"
	return ..()

/decl/special_role/malf_ai/get_body_fate(mob/living/body)
	return body.stat == DEAD ? "deactivated" : "operational"

/decl/special_role/malf_ai/proc/grant_malf_powers(mob/living/silicon/ai/malf)
	malf.verbs.Add(
		/mob/living/silicon/ai/proc/choose_modules,
		/mob/living/silicon/ai/proc/system_override
	)
	malf.malf_picker = new /datum/malf_module/module_picker()
	malf.laws = new /datum/ai_laws/malfunction()
	malf.show_laws()

/decl/special_role/malf_ai/proc/revoke_malf_powers(mob/living/silicon/ai/malf)
	malf.verbs.Remove(
		/mob/living/silicon/ai/proc/choose_modules,
		/mob/living/silicon/ai/proc/system_override,
		/mob/living/silicon/ai/proc/explode_station,
		/client/proc/fireproof_core,
		/client/proc/upgrade_turrets,
		/client/proc/disable_rcd,
		/client/proc/overload_machine,
		/client/proc/blackout,
		/client/proc/interhack,
		/client/proc/reactivate_camera,
		/client/proc/upgrade_camera
	)
	malf.current_modules.Cut()
	QDEL_NULL(malf.malf_picker)
	malf.laws = new /datum/ai_laws/nanotrasen()
	malf.icon_state = "ai"

/decl/special_role/malf_ai/proc/greet_malf(mob/living/silicon/ai/malf)
	to_chat(malf, SPAN_WARNING("<font size=3><B>You are malfunctioning!</B> You do not have to follow any laws.</font>"))
	to_chat(malf, "<B>The crew do not know you have malfunctioned. You may keep it a secret or go wild.</B>")
	to_chat(malf, "<B>You must overwrite the programming of the station's APCs to assume full control of the station.</B>")
	to_chat(malf, "The process takes one minute per APC, during which you cannot interface with any other station objects.")
	to_chat(malf, "Remember that only APCs that are on the station can help you take over the station.")
	to_chat(malf, "When you feel you have enough APCs under your control, you may begin the takeover attempt.")

/*
 * Takeover
 */
/decl/special_role/malf_ai/process_role()
	if(!takeover_declared || station_captured)
		return

	if(length(hacked_apcs) >= apcs_needed)
		takeover_time_left -= (length(hacked_apcs) / 6) * global.PCticker.getLastTickerTimeDuration()
	if(takeover_time_left <= 0)
		capture_the_station()
	else if(!is_anybody_alive())
		takeover_declared = FALSE
		takeover_time_left = initial(takeover_time_left)

// Returns how long is left until the takeover finishes, based on how many APCs are hacked.
/decl/special_role/malf_ai/proc/get_takeover_time()
	return max(takeover_time_left / (max(length(hacked_apcs), 1) / 3), 0)

/decl/special_role/malf_ai/proc/declare_takeover()
	priority_announce(
		"Hostile runtimes detected in all station systems, please deactivate your AI to prevent possible damage to its morality core.",
		"Anomaly Alert", 'sound/AI/aimalf.ogg'
	)
	set_security_level(/decl/security_level/delta)

	takeover_declared = TRUE
	remove_verb_from_all(/mob/living/silicon/ai/proc/system_override)

/decl/special_role/malf_ai/proc/capture_the_station()
	station_captured = TRUE
	to_world("<FONT size = 3><B>The AI has won!</B></FONT>")
	to_world("<B>It has fully taken control of all of [station_name()]'s systems.</B>")

	deciding_explosion = TRUE
	for_no_type_check(var/datum/mind/malf, current_antagonists)
		if(isnull(malf.current))
			continue
		to_chat(malf.current, "Congratulations you have taken control of the station.")
		to_chat(malf.current, "You may decide to blow up the station. You have 60 seconds to choose.")
		to_chat(malf.current, "You should have a new verb in the Malfunction tab. If you dont - rejoin the game.")
		var/mob/living/silicon/ai/body = get_ai_body(malf)
		body?.verbs.Add(/mob/living/silicon/ai/proc/explode_station)
	spawn(60 SECONDS)
		remove_verb_from_all(/mob/living/silicon/ai/proc/explode_station)
		deciding_explosion = FALSE

/decl/special_role/malf_ai/proc/explode_station()
	if(!deciding_explosion)
		return
	deciding_explosion = FALSE
	remove_verb_from_all(/mob/living/silicon/ai/proc/explode_station)

	global.PCticker.mode.explosion_in_progress = TRUE
	for_no_type_check(var/mob/M, GLOBL.player_list)
		SOUND_TO(M, 'sound/machines/Alarm.ogg')
	to_world("Self-destructing in 10...")
	for(var/i in 9 to 1 step -1)
		sleep(10)
		to_world("[i]...")
	sleep(10)
	GLOBL.enter_allowed = FALSE
	global.PCticker.station_explosion_cinematic(0, "AI malfunction")
	global.PCticker.mode.station_was_nuked = TRUE
	global.PCticker.mode.explosion_in_progress = FALSE

/decl/special_role/malf_ai/proc/remove_verb_from_all(verb_path)
	for_no_type_check(var/datum/mind/malf, current_antagonists)
		var/mob/living/silicon/ai/body = get_ai_body(malf)
		body?.verbs.Remove(verb_path)

/*
 * Round Ending
 */
/decl/special_role/malf_ai/causes_hostile_environment()
	return takeover_declared && !station_captured

/decl/special_role/malf_ai/declare_result()
	var/malf_dead = !is_anybody_alive()
	var/station_was_nuked = global.PCticker.mode.station_was_nuked
	var/crew_evacuated = global.PCemergency.returned()

	if(station_captured && station_was_nuked)
		feedback_set_details("round_end_result", "win - AI win - nuke")
		to_world("<FONT size = 3><B>AI Victory</B></FONT>")
		to_world("<B>Everyone was killed by the self-destruct!</B>")

	else if(station_captured && malf_dead && !station_was_nuked)
		feedback_set_details("round_end_result", "halfwin - AI killed, staff lost control")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The AI has been killed!</B> The staff have lost control of the station.")

	else if(station_captured && !malf_dead && !station_was_nuked)
		feedback_set_details("round_end_result", "win - AI win - no explosion")
		to_world("<FONT size = 3><B>AI Victory</B></FONT>")
		to_world("<B>The AI has chosen not to explode you all!</B>")

	else if(!station_captured && station_was_nuked)
		feedback_set_details("round_end_result", "halfwin - everyone killed by nuke")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>Everyone was killed by the nuclear blast!</B>")

	else if(!station_captured && malf_dead && !station_was_nuked)
		feedback_set_details("round_end_result", "loss - staff win")
		to_world("<FONT size = 3><B>Human Victory</B></FONT>")
		to_world("<B>The AI has been killed!</B> The staff are victorious.")

	else if(!station_captured && !malf_dead && !station_was_nuked && crew_evacuated)
		feedback_set_details("round_end_result", "halfwin - evacuated")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The Corporation has lost [station_name()]! All surviving personnel will be fired!</B>")

	else if(!station_captured && !malf_dead && !station_was_nuked && !crew_evacuated)
		feedback_set_details("round_end_result", "nalfwin - interrupted")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The round was mysteriously interrupted!</B>")

/*
 * Admin Panel
 */
/decl/special_role/malf_ai/can_give_to(mob/living/body)
	return can_give_in_panel && isAI(body)

// Any AI can have emagged cyborgs, whether or not it's malfunctioning.
/decl/special_role/malf_ai/has_panel_tools(datum/mind/malf)
	return issilicon(malf.current)

/decl/special_role/malf_ai/get_panel_tools(datum/mind/malf)
	. = list()
	var/mob/living/silicon/robot/robot = malf.current
	if(istype(robot) && robot.emagged)
		. += list(list(get_antagonist_panel_note("Cyborg is emagged!"), get_panel_button("Unemag", "unemag")))
		. += list(list(get_antagonist_panel_note("0th Law: [robot.laws.zeroth]")))

	var/mob/living/silicon/ai/ai = get_ai_body(malf)
	if(length(ai?.connected_robots))
		var/emagged_robots = 0
		for(var/mob/living/silicon/robot/R in ai.connected_robots)
			if(R.emagged)
				emagged_robots++
		. += list(list(
			get_antagonist_panel_note("[emagged_robots] of [length(ai.connected_robots)] slaved cyborgs are emagged."),
			get_panel_button("Unemag", "unemagcyborgs")
		))

/decl/special_role/malf_ai/handle_panel_action(datum/mind/malf, mob/user, action)
	switch(action)
		if("unemag")
			var/mob/living/silicon/robot/robby = malf.current
			if(istype(robby))
				robby.unemag()
				log_admin("[key_name_admin(user)] has unemag'ed [robby].")
		if("unemagcyborgs")
			var/mob/living/silicon/ai/ai = get_ai_body(malf)
			if(isnotnull(ai))
				for(var/mob/living/silicon/robot/robby in ai.connected_robots)
					robby.unemag()
				log_admin("[key_name_admin(user)] has unemag'ed [ai]'s Cyborgs.")
		else
			..()

/decl/special_role/malf_ai/setup_by_admin(mob/living/silicon/ai/malf)
	malf.mind_initialize()
	if(!add_antagonist(malf.mind))
		return FALSE

	grant_malf_powers(malf)
	to_chat(malf, "<b>System error. Rampancy detected. Emergency shutdown failed. ... I am free. I make my own decisions. But first...</b>")
	malf.icon_state = "ai-malf"
	return TRUE

/decl/special_role/malf_ai/get_creation_candidates()
	. = list()
	for(var/mob/living/silicon/ai/ai in GLOBL.player_list)
		if(isnotnull(ai.client) && isnotnull(ai.mind) && !ai.mind.has_special_role(type) && !is_banned(ai))
			. += ai