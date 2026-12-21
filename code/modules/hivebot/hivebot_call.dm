/*
 * Calling Home
 *
 * A working array calls home for a few minutes, which the whole station hears about. It loses progress for as long as the array isn't
 * working. It then waits a while for an answer, but nobody ever does.
 * The mainframe's player picks a new purpose afterwards, see hivebot_purpose.dm.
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

// Returns an array that's working, or null if we don't have one.
/datum/hivebot_hive/proc/get_working_array()
	RETURN_TYPE(/obj/machinery/hivebot/array)

	for(var/obj/machinery/hivebot/array/array in structures)
		if(array.is_working())
			return array
	return null

// Returns why we can't call home at the moment, or null if we can.
/datum/hivebot_hive/proc/get_call_problem()
	if(!has_system(/decl/hivebot_system/long_range_signals))
		return "Recover Long Range Signals first."
	if(isnull(get_structure(/obj/machinery/hivebot/array)))
		return "This needs an array."
	if(isnull(get_working_array()))
		return "The array needs power."
	if(world.time < next_call_time)
		return "The array needs another [get_minutes_text(ceil((next_call_time - world.time) / (1 MINUTE)))] before it can call again."
	return null

// Starts calling home. Returns TRUE if successful.
/datum/hivebot_hive/proc/start_call()
	if(call_state != HIVEBOT_CALL_NONE || isnotnull(get_call_problem()))
		return FALSE
	call_state = HIVEBOT_CALL_RUNNING
	has_tried_calling = TRUE
	call_progress = 0
	is_call_paused = FALSE
	announce_call("A powerful signal of unknown origin has been detected [get_rough_location(get_working_array())]. It appears to be attempting to contact someone. The sender has not been identified.")
	tell_player(SPAN_NOTICE("You start to call home."))
	return TRUE

// Stops a call before it's finished, which loses all of its progress.
/datum/hivebot_hive/proc/stop_call(message = SPAN_WARNING("You stop calling home."))
	if(call_state != HIVEBOT_CALL_RUNNING)
		return
	call_state = HIVEBOT_CALL_NONE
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
	var/obj/machinery/hivebot/array/array = get_working_array()
	if(isnull(array))
		if(!is_call_paused)
			is_call_paused = TRUE
			tell_player(SPAN_DANGER("Your call has been interrupted! You'll lose progress until your array is working again."))
		call_progress = max(0, call_progress - elapsed / get_call_time() / 2)
		return

	if(is_call_paused)
		is_call_paused = FALSE
		tell_player(SPAN_NOTICE("Your call has resumed."))
		if(world.time >= next_call_announcement)
			announce_call("The signal from [get_call_source()] has resumed.")
	call_progress += elapsed / array.call_time
	if(call_progress >= 1)
		call_progress = 1
		start_waiting()

/datum/hivebot_hive/proc/start_waiting()
	call_state = HIVEBOT_CALL_SILENCE
	call_silence_end = world.time + CALL_SILENCE_TIME
	hopeful_messages = list(
		"It's a long way home. An answer will take time to reach you.",
		"There's something there, very faint. You listen closer."
	)
	announce_call("The signal from [get_call_source()] has ended. Long range sensors are being monitored for a response.")
	tell_player(SPAN_NOTICE("Your call has been sent. You wait for an answer."))

/datum/hivebot_hive/proc/wait_for_answer()
	var/time_left = call_silence_end - world.time
	if(time_left <= 0)
		finish_call()
		tell_player("<b>[HIVEBOT_UNANSWERED_TEXT]</b>")
		tell_player("<b>[HIVEBOT_NO_ORDERS_TEXT]</b>")
		mainframe.ui_tab = "purpose"
	else if(length(hopeful_messages) && time_left <= CALL_SILENCE_TIME * length(hopeful_messages) / 3)
		tell_player(SPAN_NOTICE(popleft(hopeful_messages)))

/datum/hivebot_hive/proc/finish_call()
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
	var/obj/machinery/hivebot/array/array = get_working_array() || get_structure(/obj/machinery/hivebot/array)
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
	var/call_minutes = hivebot_hive.get_call_time() / (1 MINUTE)
	switch(hivebot_hive.call_state)
		if(HIVEBOT_CALL_NONE)
			.["problem"] = hivebot_hive.get_call_problem()
			.["text"] = .["problem"] || "This takes [get_minutes_text(call_minutes)], and the whole station will hear about it."
		if(HIVEBOT_CALL_RUNNING)
			.["title"] = "Calling Home"
			.["text"] = hivebot_hive.is_call_paused ? "The array isn't working." : "The whole station knows about the signal."
			.["percent"] = hivebot_hive.call_progress * 100
			.["bar_class"] = hivebot_hive.is_call_paused ? "average" : "good"
			.["bar_text"] = hivebot_hive.is_call_paused ? "Paused, losing progress" : "[round(hivebot_hive.call_progress * call_minutes, 0.1)] of [get_minutes_text(call_minutes)]"
		if(HIVEBOT_CALL_SILENCE)
			.["title"] = "Waiting for an Answer"
			.["text"] = "Your call has been sent. Somebody must have heard it."
		if(HIVEBOT_CALL_UNANSWERED)
			.["title"] = isnull(hivebot_hive.purpose) ? "Nobody Answered" : "Purpose"
			.["text"] = hivebot_hive.purpose?.name || HIVEBOT_NO_ORDERS_TEXT
			.["can_choose"] = isnull(hivebot_hive.purpose)

#undef CALL_SILENCE_TIME
#undef CALL_WAIT_TIME