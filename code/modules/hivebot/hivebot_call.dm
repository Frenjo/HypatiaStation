/*
 * Calling Home
 *
 * A working array calls home for a few minutes, which the whole station hears about. It loses progress for as long as the array isn't
 * working. It then waits a while for an answer, but nobody ever does.
 * The mainframe's player picks a new purpose afterwards, see hivebot_purpose.dm.
 * A hive that keeps calling can call twice more, louder each time, which needs one more working array each time. The second call causes
 * a communications blackout, and the third trips a grid check as well. The third comes back as an echo, and the hive picks another purpose.
 */
#define CALL_SILENCE_TIME (5 MINUTES) // How long we wait for an answer.
#define CALL_WAIT_TIME (3 MINUTES) // How long we have to wait to call again after stopping, or for the station to be told that it's resumed.

/datum/hivebot_hive
	var/call_state = HIVEBOT_CALL_NONE
	var/call_progress = 0 // From 0 to 1.
	var/is_call_paused = FALSE
	var/call_silence_end = 0
	var/list/hopeful_messages = list() // What we're still going to tell our player while they wait, spread evenly over the silence.
	var/next_call_time = 0
	var/next_call_announcement = 0
	var/has_tried_calling = FALSE
	var/calls_sent = 0

// Returns how many working arrays our next call needs, or the one that's running.
/datum/hivebot_hive/proc/get_needed_arrays()
	return calls_sent + (call_state == HIVEBOT_CALL_RUNNING ? 0 : 1)

/datum/hivebot_hive/proc/has_enough_arrays()
	return count_structures(/obj/machinery/hivebot/array, TRUE) >= get_needed_arrays()

// Returns TRUE if we're allowed to start a call, apart from anything that we could fix. Only keeping calling lets us call again.
/datum/hivebot_hive/proc/can_call()
	return call_state == HIVEBOT_CALL_NONE || (call_state == HIVEBOT_CALL_UNANSWERED && istype(purpose, /decl/hivebot_purpose/keep_calling))

// Returns why we can't call home at the moment, or null if we can.
/datum/hivebot_hive/proc/get_call_problem()
	if(!has_system(/decl/hivebot_system/long_range_signals))
		return "Recover Long Range Signals first."
	var/needed = get_needed_arrays()
	if(count_structures(/obj/machinery/hivebot/array) < needed)
		return needed > 1 ? "This needs [needed] arrays." : "This needs an array."
	if(!has_enough_arrays())
		return needed > 1 ? "The arrays need power." : "The array needs power."
	if(world.time < next_call_time)
		return "The array needs another [get_minutes_text(ceil((next_call_time - world.time) / (1 MINUTE)))] before it can call again."
	return null

// Starts calling home. Returns TRUE if successful.
/datum/hivebot_hive/proc/start_call()
	if(!can_call() || isnotnull(get_call_problem()))
		return FALSE
	call_state = HIVEBOT_CALL_RUNNING
	has_tried_calling = TRUE
	call_progress = 0
	is_call_paused = FALSE
	var/location = get_rough_location(get_structure(/obj/machinery/hivebot/array, TRUE))
	switch(calls_sent)
		if(0)
			announce_call("A powerful signal of unknown origin has been detected [location]. It appears to be attempting to contact someone. The sender has not been identified.")
		if(1)
			announce_call("A second, stronger signal has been detected [location]. At full strength, it is likely to disrupt the station's communications.")
		else
			announce_call("A third signal, stronger still, has been detected [location]. At full strength, it is likely to disrupt the station's communications and power grid.")
	tell_player(SPAN_NOTICE(calls_sent ? "You start to call home again, louder than before." : "You start to call home."))
	return TRUE

// Stops a call before it's finished, which loses all of its progress.
/datum/hivebot_hive/proc/stop_call(message = SPAN_WARNING("You stop calling home."))
	if(call_state != HIVEBOT_CALL_RUNNING)
		return
	call_state = calls_sent ? HIVEBOT_CALL_UNANSWERED : HIVEBOT_CALL_NONE
	call_progress = 0
	next_call_time = world.time + CALL_WAIT_TIME
	announce_call("The signal from [get_call_source()] has stopped abruptly.")
	tell_player(message)

// Called whenever our mainframe processes.
/datum/hivebot_hive/proc/update_call(elapsed)
	switch(call_state)
		if(HIVEBOT_CALL_RUNNING)
			run_call(elapsed)
		if(HIVEBOT_CALL_SILENCE)
			wait_for_answer()

/datum/hivebot_hive/proc/run_call(elapsed)
	if(!has_enough_arrays())
		if(!is_call_paused)
			is_call_paused = TRUE
			tell_player(SPAN_DANGER("Your call has been interrupted! You'll lose progress until your [get_needed_arrays() > 1 ? "arrays are" : "array is"] working again."))
		call_progress = max(0, call_progress - elapsed / get_call_time() / 2)
		return

	if(is_call_paused)
		is_call_paused = FALSE
		tell_player(SPAN_NOTICE("Your call has resumed."))
		if(world.time >= next_call_announcement)
			announce_call("The signal from [get_call_source()] has resumed.")
	call_progress += elapsed / get_call_time()
	if(call_progress >= 1)
		call_progress = 1
		start_waiting()

/datum/hivebot_hive/proc/start_waiting()
	call_state = HIVEBOT_CALL_SILENCE
	calls_sent++
	call_silence_end = world.time + CALL_SILENCE_TIME
	if(calls_sent == 1)
		hopeful_messages = list(
			"It's a long way home. An answer will take time to reach you.",
			"There's something there, very faint. You listen closer."
		)
	else
		hopeful_messages = list("Surely that was loud enough.")
		add_goal_progress(1)
	announce_call("The signal from [get_call_source()] has ended. Long range sensors are being monitored for a response.")
	tell_player(SPAN_NOTICE("Your call has been sent. You wait for an answer."))
	if(calls_sent >= 2)
		new /datum/round_event/communications_blackout(TRUE)
	if(calls_sent >= 3)
		new /datum/round_event/grid_check()

/datum/hivebot_hive/proc/wait_for_answer()
	var/time_left = call_silence_end - world.time
	if(time_left <= 0)
		finish_call()
		if(can_choose_purpose())
			tell_player("<b>[get_unanswered_text()]</b>")
			tell_player("<b>[HIVEBOT_NO_ORDERS_TEXT]</b>")
			mainframe.ui_tab = "orders"
		else
			tell_player("<b>Still nothing. It has to be louder.</b>")
	else if(length(hopeful_messages) && time_left <= CALL_SILENCE_TIME * length(hopeful_messages) / 3)
		tell_player(SPAN_NOTICE(popleft(hopeful_messages)))

// Returns what came back from our last call.
/datum/hivebot_hive/proc/get_unanswered_text()
	return call_state == HIVEBOT_CALL_ECHOED ? HIVEBOT_ECHO_TEXT : HIVEBOT_UNANSWERED_TEXT

/datum/hivebot_hive/proc/finish_call()
	if(calls_sent >= HIVEBOT_MAX_CALLS)
		call_state = HIVEBOT_CALL_ECHOED
		announce_call("All unidentified transmissions from [get_call_source()] have ceased. No further signals are expected.")
		return
	call_state = HIVEBOT_CALL_UNANSWERED
	announce_call("No response to the signal from [get_call_source()] has been detected.")

// Called when we lose our mainframe, as nothing else can carry on with a call.
/datum/hivebot_hive/proc/end_call_early()
	if(call_state == HIVEBOT_CALL_RUNNING)
		stop_call(SPAN_DANGER("Your call has been cut off!"))
	else if(call_state == HIVEBOT_CALL_SILENCE)
		finish_call()

// Returns how long a call takes with the array that we have.
/datum/hivebot_hive/proc/get_call_time()
	var/obj/machinery/hivebot/array/array = get_structure(/obj/machinery/hivebot/array, TRUE) || get_structure(/obj/machinery/hivebot/array)
	return isnull(array) ? /obj/machinery/hivebot/array::call_time : array.call_time

/datum/hivebot_hive/proc/announce_call(message)
	next_call_announcement = world.time + CALL_WAIT_TIME
	priority_announce(message, "Unidentified Transmission")

// Returns where a call is coming from, as roughly as the station can tell.
/datum/hivebot_hive/proc/get_call_source()
	return get_rough_place(get_structure(/obj/machinery/hivebot/array) || mainframe)

/*
 * Calling home's panel in the mainframe's window.
 */
/mob/living/silicon/hivebot_mainframe
	var/is_confirming_call = FALSE

/mob/living/silicon/hivebot_mainframe/proc/get_call_ui_data()
	RETURN_TYPE(/alist)

	. = alist("title" = "Call Home", "state" = hivebot_hive.call_state, "confirming" = is_confirming_call, "problem" = null, "text" = null)
	if(hivebot_hive.can_call())
		.["state"] = HIVEBOT_CALL_NONE // Calling again looks the same as the first call.
		.["problem"] = hivebot_hive.get_call_problem()
		.["text"] = .["problem"] || "This takes [get_minutes_text(hivebot_hive.get_call_time() / (1 MINUTE))], and [hivebot_hive.calls_sent ? "it'll be louder than before" : "the whole station will hear about it"]."
		if(hivebot_hive.calls_sent)
			.["title"] = "Call Again"
			add_goal_bar_ui_data(.)
		return

	switch(hivebot_hive.call_state)
		if(HIVEBOT_CALL_RUNNING)
			var/call_minutes = hivebot_hive.get_call_time() / (1 MINUTE)
			.["title"] = "Calling Home"
			.["text"] = hivebot_hive.is_call_paused ? (hivebot_hive.get_needed_arrays() > 1 ? "The arrays aren't working." : "The array isn't working.") : "The whole station knows about the signal."
			.["percent"] = hivebot_hive.call_progress * 100
			.["bar_class"] = hivebot_hive.is_call_paused ? "average" : "good"
			.["bar_text"] = hivebot_hive.is_call_paused ? "Paused, losing progress" : "[round(hivebot_hive.call_progress * call_minutes, 0.1)] of [get_minutes_text(call_minutes)]"
		if(HIVEBOT_CALL_SILENCE)
			.["title"] = "Waiting for an Answer"
			.["text"] = "Your call has been sent. Somebody must have heard it."
		if(HIVEBOT_CALL_UNANSWERED, HIVEBOT_CALL_ECHOED)
			.["can_choose"] = hivebot_hive.can_choose_purpose()
			if(.["can_choose"])
				.["title"] = hivebot_hive.call_state == HIVEBOT_CALL_ECHOED ? "Only an Echo" : "Nobody Answered"
				.["text"] = HIVEBOT_NO_ORDERS_TEXT
			else
				.["title"] = hivebot_hive.purpose.name
				.["text"] = hivebot_hive.purpose.goal || hivebot_hive.purpose.law
				add_goal_bar_ui_data(.)
				hivebot_hive.purpose.add_ui_data(hivebot_hive, .)

// Adds a bar for our purpose's goal, if it has one.
/mob/living/silicon/hivebot_mainframe/proc/add_goal_bar_ui_data(alist/data)
	var/decl/hivebot_purpose/purpose = hivebot_hive.purpose
	if(!purpose.goal_amount)
		return
	var/progress = hivebot_hive.goal_progress
	data["percent"] = min(progress / purpose.goal_amount, 1) * 100
	data["bar_class"] = "good"
	data["bar_text"] = progress >= purpose.goal_amount ? "Done" : purpose.get_progress_text(progress)

#undef CALL_SILENCE_TIME
#undef CALL_WAIT_TIME