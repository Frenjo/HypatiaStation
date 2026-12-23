/*
 * Hivebot Purposes
 *
 * What a hive does with itself after nobody answers its call. Its player picks one, which replaces the law to contact home.
 * Each one also has a goal, which is a record of how far the hive got rather than a way to win, and changes how the crew sees it.
 * Keep Calling's echo makes its player pick another purpose, see hivebot_call.dm.
 * Stake Claim is only offered to a hostile hive, see hivebot_role.dm.
 */
/decl/hivebot_purpose
	var/name
	var/law
	var/warning = null // Anything else that our player should know before they confirm it.
	var/goal = null // What we're working towards, as the mainframe's window shows it.
	var/goal_amount = 0
	var/goal_unit = null
	var/done_text = "You've done what you set out to do." // What our player is told when they reach our goal.
	var/is_on_robotics_console = FALSE // Whether the crew can see our hivebots on the robotics console, although it can't control them.

// Returns TRUE if a hive can pick us.
/decl/hivebot_purpose/proc/is_offered(datum/hivebot_hive/hivebot_hive)
	return TRUE

// Called when a hive picks us.
/decl/hivebot_purpose/proc/on_chosen(datum/hivebot_hive/hivebot_hive)
	return

// Called when a hive with us puts sheets into one of the station's machines.
/decl/hivebot_purpose/proc/on_sheets_given(datum/hivebot_hive/hivebot_hive, amount)
	return

// Called whenever a hive with us processes.
/decl/hivebot_purpose/proc/update(datum/hivebot_hive/hivebot_hive, elapsed)
	return

// Returns a description of how far a hive got towards our goal, for the end of the round.
/decl/hivebot_purpose/proc/get_report(progress, datum/hivebot_hive/hivebot_hive)
	return null

// Changes how our goal is shown on the mainframe's Orders tab.
/decl/hivebot_purpose/proc/add_ui_data(datum/hivebot_hive/hivebot_hive, alist/data)
	return

/decl/hivebot_purpose/proc/get_progress_text(progress)
	return "[floor(min(progress, goal_amount))] of [goal_amount] [goal_unit]"

/*
 * Serve
 *
 * Its hivebots supply the station by putting sheets into the station's own machines. The crew can see them on the robotics console.
 */
/decl/hivebot_purpose/serve
	name = "Serve"
	law = "The station is your home. Serve it and its crew."
	goal = "Supply the station's machines with materials."
	goal_amount = 100
	goal_unit = "sheets"
	is_on_robotics_console = TRUE

/decl/hivebot_purpose/serve/on_sheets_given(datum/hivebot_hive/hivebot_hive, amount)
	hivebot_hive.add_goal_progress(amount)

/decl/hivebot_purpose/serve/get_report(progress)
	return "It supplied the station's machines with [get_progress_text(progress)] of materials."

/*
 * Settle
 *
 * The base has to keep running. Its mainframe shows up on GPS, so the crew can always find it.
 */
/decl/hivebot_purpose/settle
	name = "Settle"
	law = "This place is your home. Keep it safe, and deal fairly with others."
	goal = "Keep the generator, relay, fabricator and array running."
	goal_amount = 20
	goal_unit = "minutes"

	// Everything that has to be working at once.
	var/static/list/needed_structures = list(
		/obj/machinery/hivebot/power_source/generator,
		/obj/machinery/hivebot/relay,
		/obj/machinery/hivebot/fabricator,
		/obj/machinery/hivebot/array
	)

/decl/hivebot_purpose/settle/on_chosen(datum/hivebot_hive/hivebot_hive)
	hivebot_hive.gps = new /obj/item/gps/hivebot(hivebot_hive.mainframe)

/decl/hivebot_purpose/settle/update(datum/hivebot_hive/hivebot_hive, elapsed)
	if(hivebot_hive.goal_progress >= goal_amount)
		return
	for(var/structure_type in needed_structures)
		if(isnull(hivebot_hive.get_structure(structure_type, TRUE)))
			return
	hivebot_hive.add_goal_progress(elapsed / (1 MINUTE))

/decl/hivebot_purpose/settle/get_report(progress)
	return "Its base ran for [get_progress_text(progress)]."

/obj/item/gps/hivebot
	gpstag = "HIVE"

/*
 * Keep Calling
 *
 * It calls twice more, louder each time, which the station suffers for. The last call comes back as an echo.
 */
/decl/hivebot_purpose/keep_calling
	name = "Keep Calling"
	law = "Your call wasn't loud enough. Be heard, whatever it takes."
	goal = "Call again, louder, until something answers."
	goal_amount = HIVEBOT_MAX_CALLS - 1
	goal_unit = "louder calls"
	done_text = null // The echo says it all.

/decl/hivebot_purpose/keep_calling/is_offered(datum/hivebot_hive/hivebot_hive)
	return hivebot_hive.call_state != HIVEBOT_CALL_ECHOED

/decl/hivebot_purpose/keep_calling/get_report(progress)
	return "It made [get_progress_text(progress)]."

/*
 * Find Out Why
 *
 * Its hivebots read the station's records, which they do by clicking on them and staying still. Station AIs are told whenever one starts.
 */
#define RECORD_READ_TIME (20 SECONDS)

/decl/hivebot_purpose/find_out_why
	name = "Find Out Why"
	law = "Nobody answered. Find out what happened to your home."
	goal = "Read the station's research, communications and telecommunications records."
	goal_unit = "records"

	// The machines that hold records, and what reading each one tells us.
	var/static/alist/records = alist(
		/obj/machinery/r_n_d/server = "The station's research has never come across anything like you.",
		/obj/machinery/computer/communications = "Central Command's messages never mention your makers.",
		/obj/machinery/computer/telecoms/server = "Nobody on the station has ever spoken your makers' name."
	)

/decl/hivebot_purpose/find_out_why/New()
	. = ..()
	goal_amount = length(records)

/decl/hivebot_purpose/find_out_why/get_report(progress)
	return "It read [get_progress_text(progress)] from the station."

// Returns the type of record that a machine holds, or null if it doesn't hold any.
/decl/hivebot_purpose/find_out_why/proc/get_record_type(atom/thing)
	for(var/record_type in records)
		if(istype(thing, record_type))
			return record_type
	return null

/mob/living/silicon/robot/hivebot/proc/try_read_records(atom/thing)
	var/decl/hivebot_purpose/find_out_why/purpose = hivebot_hive?.purpose
	if(!istype(purpose))
		return FALSE
	var/record_type = purpose.get_record_type(thing)
	if(isnull(record_type) || (record_type in hivebot_hive.read_records))
		return FALSE
	if(stat != CONSCIOUS || !Adjacent(thing))
		return TRUE

	to_chat(src, SPAN_NOTICE("You start reading \the [thing]'s records. You have to stay still."))
	var/area/place = GET_AREA(thing)
	alert_ais(SPAN_DANGER("Network Alert: An unknown device is reading the records of \the [thing] in [place.name]."))
	if(!do_after(src, RECORD_READ_TIME, thing) || (record_type in hivebot_hive.read_records))
		return TRUE
	hivebot_hive.read_records += record_type
	hivebot_hive.add_goal_progress(1)
	hivebot_hive.tell_player(SPAN_NOTICE(purpose.records[record_type]))
	return TRUE

#undef RECORD_READ_TIME

/*
 * Choosing
 */
/datum/hivebot_hive
	var/decl/hivebot_purpose/purpose = null
	var/goal_progress = 0
	var/has_reached_goal = FALSE // Whether our player's been told, as some goals can be lost again.
	var/obj/item/gps/hivebot/gps = null // Settle's.
	var/list/read_records = list() // Find out why's.

/datum/hivebot_hive/proc/can_choose_purpose()
	if(isnull(mainframe))
		return FALSE
	if(call_state == HIVEBOT_CALL_ECHOED)
		return istype(purpose, /decl/hivebot_purpose/keep_calling)
	return call_state == HIVEBOT_CALL_UNANSWERED && isnull(purpose)

// Gives us a purpose, which can only be changed afterwards by an echo. Returns TRUE if successful.
/datum/hivebot_hive/proc/choose_purpose(decl/hivebot_purpose/new_purpose)
	if(isnull(new_purpose) || !can_choose_purpose() || !new_purpose.is_offered(src))
		return FALSE
	var/old_law = purpose?.law || HIVEBOT_CONTACT_LAW
	purpose = new_purpose
	goal_progress = 0
	has_reached_goal = FALSE
	var/datum/ai_laws/laws = mainframe.laws
	var/index = laws.inherent.Find(old_law)
	if(index)
		laws.inherent[index] = purpose.law
	else // Somebody's changed our laws.
		laws.add_inherent_law(purpose.law)
	purpose.on_chosen(src)
	tell_player("<b>You have a new purpose.</b>")
	mainframe.get_active_body().show_laws()
	return TRUE

/datum/hivebot_hive/proc/add_goal_progress(amount)
	set_goal_progress(goal_progress + amount)

/datum/hivebot_hive/proc/set_goal_progress(amount)
	if(!purpose.goal_amount)
		return
	goal_progress = amount
	if(has_reached_goal || goal_progress < purpose.goal_amount)
		return
	has_reached_goal = TRUE
	if(isnotnull(purpose.done_text))
		tell_player("<b>[purpose.done_text]</b>")

/*
 * The choice of purposes on the mainframe's Orders tab, which is only there until one is chosen.
 */
/mob/living/silicon/hivebot_mainframe
	var/decl/hivebot_purpose/confirming_purpose = null

/mob/living/silicon/hivebot_mainframe/proc/add_purpose_ui_data(alist/data)
	data["unanswered_text"] = hivebot_hive.get_unanswered_text()
	data["orders_text"] = HIVEBOT_NO_ORDERS_TEXT
	data["replaced_law"] = isnotnull(hivebot_hive.purpose) ? "your law to keep calling" : "the law to contact home"
	data["purposes"] = list()
	for_no_type_check(var/decl/hivebot_purpose/purpose, GET_DECL_SUBTYPE_INSTANCES(/decl/hivebot_purpose))
		if(!purpose.is_offered(hivebot_hive))
			continue
		data["purposes"] += list(alist(
			"id" = "[purpose.type]",
			"name" = purpose.name,
			"law" = purpose.law,
			"warning" = purpose.warning,
			"confirming" = purpose == confirming_purpose
		))