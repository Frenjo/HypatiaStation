/*
 * Hivebot Replies
 *
 * Summoned hivebots answer the mainframe's player when they're picked or given an order, and report when something happens to them. Only the
 * player can hear what they say, as an order could give the hive away. Anybody beside them just hears them beep.
 */
#define PICK_REPLY_COOLDOWN (3 SECONDS)
#define REPEATED_PICK_TIME (10 SECONDS) // How close together clicks on the same hivebot have to be to count as repeats.
#define REPEATED_PICK_AMOUNT 4 // How many of them it takes before it starts to complain.
#define REPORT_COOLDOWN (20 SECONDS) // This is separate for each kind of report, but shared by the whole hive.

/mob/living/simple/hostile/hivebot/summoned
	var/list/pick_times = list() // When we were last clicked on, starting with the oldest.

	var/list/pick_replies = list(
		"Status: ready.",
		"Status: idle.",
		"Task required.",
		"Awaiting input.",
		"Task queue: empty."
	)
	// Every kind uses these when they're clicked on over and over.
	var/static/list/repeated_pick_replies = list(
		"Input repeated.",
		"No task received.",
		"Duplicate input.",
		"Error: task not found.",
		"Input discarded."
	)

/mob/living/simple/hostile/hivebot/summoned/armed
	pick_replies = list(
		"Weapon: loaded.",
		"Accuracy: approximate.",
		"Calibration: expired.",
		"Targets: none.",
		"Safety: not found."
	)

/mob/living/simple/hostile/hivebot/summoned/rapid
	pick_replies = list(
		"Ready. Ready. Ready.",
		"Confirmed. Confirmed. Confirmed.",
		"Task? Task? Task?",
		"Input. Input. Input.",
		"Error. Error. Ready."
	)

/mob/living/simple/hostile/hivebot/summoned/strong
	pick_replies = list(
		"Speed: low.",
		"Lift capacity: high.",
		"Clearance required.",
		"Mass: over limit.",
		"Actuators: engaged."
	)

// Answers our player when they click on us. If we're already picked, we only have something to say if they keep doing it.
/mob/living/simple/hostile/hivebot/summoned/proc/answer_click(is_picked)
	while(length(pick_times) && world.time - pick_times[1] >= REPEATED_PICK_TIME)
		pick_times.Cut(1, 2)
	pick_times.Add(world.time)
	if(length(pick_times) >= REPEATED_PICK_AMOUNT)
		answer_pick(repeated_pick_replies)
	else if(!is_picked)
		answer_pick()

// Returns TRUE if we've got a mainframe that can hear us, and nothing's stopping us from talking to it.
/mob/living/simple/hostile/hivebot/summoned/proc/can_reply()
	return isnotnull(hivebot_hive?.mainframe) && can_act() && hivebot_hive.is_in_range(src)

/mob/living/simple/hostile/hivebot/summoned/proc/answer_pick(list/replies = pick_replies)
	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive?.mainframe
	if(!can_reply() || !COOLDOWN_FINISHED(mainframe, pick_reply_cooldown))
		return
	COOLDOWN_START(mainframe, pick_reply_cooldown, PICK_REPLY_COOLDOWN)
	mainframe.last_reply = pick(replies - mainframe.last_reply)
	reply(mainframe.last_reply)

// Every kind has the same replies to an order, which come from the order itself.
/mob/living/simple/hostile/hivebot/summoned/proc/answer_order(decl/hivebot_order/new_order)
	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive.mainframe
	mainframe.last_reply = pick(new_order.replies - mainframe.last_reply)
	reply(get_shared_reply(mainframe.last_reply))

// Tells our player that something's happened to us, unless they've heard about the same thing recently. Every kind has the same replies.
/mob/living/simple/hostile/hivebot/summoned/proc/report(event)
	var/static/alist/event_replies = alist(
		HIVEBOT_REPORT_STUCK = list(
			"Route: not found.",
			"Path: blocked.",
			"Destination: unreachable.",
			"Navigation: no result.",
			"Movement: stopped."
		),
		HIVEBOT_REPORT_ATTACKED = list(
			"Damage: detected.",
			"Impact: logged.",
			"Integrity: reduced.",
			"Status: damaged.",
			"Source: identified."
		),
		HIVEBOT_REPORT_CLEARED = list(
			"Obstruction: cleared.",
			"Clearance: complete.",
			"Target: inactive.",
			"Obstruction: removed.",
			"Resuming task."
		)
	)

	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive?.mainframe
	if(!can_reply() || world.time < mainframe.next_report_times[event])
		return
	mainframe.next_report_times[event] = world.time + REPORT_COOLDOWN
	mainframe.last_reply = pick(event_replies[event] - mainframe.last_reply)
	reply(get_shared_reply(mainframe.last_reply))

// Returns how we'd say something that every kind has the same replies for.
/mob/living/simple/hostile/hivebot/summoned/proc/get_shared_reply(message)
	return message

/mob/living/simple/hostile/hivebot/summoned/rapid/get_shared_reply(message)
	return "[message] [message] [message]"

// Says something that only our player can hear.
/mob/living/simple/hostile/hivebot/summoned/proc/reply(message)
	var/decl/language/binary/trinary/language = GET_DECL_INSTANCE(/decl/language/binary/trinary)
	var/verbage = copytext(message, length(message)) == "?" ? "queries" : "states"
	hivebot_hive.tell_player("<i><span class='game say'>[language.name], <span class='name'>[get_label()]</span> <span class='message'>[verbage], \"[message]\"</span></span></i>")
	language.beep_beside(src)

/mob/living/silicon/hivebot_mainframe
	COOLDOWN_DECLARE(pick_reply_cooldown)
	var/alist/next_report_times = alist() // When we can next hear about each kind of event.
	var/last_reply = null // So that we don't hear the same one twice in a row.

#undef PICK_REPLY_COOLDOWN
#undef REPEATED_PICK_TIME
#undef REPEATED_PICK_AMOUNT
#undef REPORT_COOLDOWN