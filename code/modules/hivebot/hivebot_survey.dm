/*
 * Hivebot Surveys
 *
 * A hive that stakes a claim surveys what's on it, one thing at a time. It only wants a closer look, and doesn't understand or care about
 * what that does to the crew. Everything it surveys is worse off for it, but the player isn't warned beforehand.
 * One of its hivebots has to stay next to the thing for a few minutes. Another can carry on from where it stopped, but progress is slowly
 * lost while nobody's there. The next survey comes a few minutes after the last one, and none of them are ever repeated.
 */
#define SURVEY_TIME (3 MINUTES) // How long one takes.
#define SURVEY_REST_TIME (5 MINUTES) // How long we wait before picking the next one.
#define SURVEY_RETRY_TIME (1 MINUTE) // How long we wait to look again if there's nothing that we can survey.
#define SURVEY_ANNOUNCEMENT_TIME (3 MINUTES) // How long it is before the station can be told about one again.

// The order that surveys come in.
#define SURVEY_STAGE_EARLY 1
#define SURVEY_STAGE_MIDDLE 2
#define SURVEY_STAGE_BLAST 3
#define SURVEY_STAGE_LAST 4

/decl/hivebot_survey
	var/name
	var/stage
	var/target_type // What has to be surveyed.
	var/description // Why we're interested in it.
	var/done_text // What our player is told afterwards.

// Returns TRUE if something is what we need to survey.
/decl/hivebot_survey/proc/is_target(atom/movable/thing)
	var/obj/machinery/machine = thing
	return istype(machine, target_type) && is_target_level(machine.z) && !(machine.stat & BROKEN)

// Returns TRUE if we should look for something on a level.
/decl/hivebot_survey/proc/is_target_level(level)
	return isstationlevel(level)

// Returns TRUE if one of our targets is working well enough to be surveyed.
/decl/hivebot_survey/proc/is_responding(atom/movable/thing)
	var/obj/machinery/machine = thing
	return !(machine.stat & NOPOWER)

/decl/hivebot_survey/proc/find_target()
	RETURN_TYPE(/atom/movable)

	for_no_type_check(var/obj/machinery/thing, GET_MACHINES_SUBTYPED(target_type))
		if(is_target(thing))
			return thing
	return null

// Returns what our player is told to find, and which room it's in.
/decl/hivebot_survey/proc/get_target_text(atom/movable/target)
	var/area/place = GET_AREA(target)
	return "\the [target] ([place.name])"

/decl/hivebot_survey/proc/can_be_done()
	return isnotnull(find_target())

/decl/hivebot_survey/proc/get_done_text(atom/movable/thing)
	return done_text

/decl/hivebot_survey/proc/on_finished(atom/movable/thing, datum/hivebot_hive/hivebot_hive)
	return

/*
 * Research Database
 *
 * Everything on the research network is forgotten. Disks survive, along with any consoles and servers that were taken off the network.
 */
/decl/hivebot_survey/research_database
	name = "Investigate Research Database"
	stage = SURVEY_STAGE_EARLY
	target_type = /obj/machinery/r_n_d/server
	description = "Something here remembers a great deal. It might remember you."
	done_text = "It came apart as you read it. It wasn't built to be looked at this closely."

/decl/hivebot_survey/research_database/on_finished(obj/machinery/thing)
	FOR_MACHINES_SUBTYPED(server, /obj/machinery/r_n_d/server)
		if(isstationlevel(server.z) && (server == thing || !server.disabled))
			server.wipe_database()
	FOR_MACHINES_SUBTYPED(console, /obj/machinery/computer/rdconsole)
		if(isstationlevel(console.z) && console.sync)
			console.reset_database()
	FOR_MACHINES_SUBTYPED(fabricator, /obj/machinery/robotics_fabricator)
		if(isstationlevel(fabricator.z))
			fabricator.wipe_database()
	priority_announce("[station_name()]'s research network has suffered a critical failure. All research stored on it has been lost.", "Network Alert")

/*
 * Relay Network
 *
 * The station's radio only carries trinary, until the crew replace its telecommunications hub. Silicons can still follow it.
 */
/decl/hivebot_survey/relay_network
	name = "Co-opt Relay Network"
	stage = SURVEY_STAGE_EARLY
	target_type = /obj/machinery/telecoms/hub
	description = "Every voice on the station passes through here. They'd be easier to follow if they spoke like you do."
	done_text = "They're so much easier to follow now. They must be pleased."

// The hub is on its own satellite.
/decl/hivebot_survey/relay_network/is_target_level(level)
	return isnotadminlevel(level)

/decl/hivebot_survey/relay_network/on_finished(obj/machinery/telecoms/hub/thing)
	thing.forced_language = GET_DECL_INSTANCE(/decl/language/binary/trinary)
	priority_announce("[station_name()]'s telecommunications hub is encoding all radio traffic in an unknown language. It will have to be replaced.", "Network Alert")

/*
 * Transit Device
 *
 * This sets off the usual wormholes event.
 */
/decl/hivebot_survey/transit_device
	name = "Investigate Transit Device"
	stage = SURVEY_STAGE_EARLY
	target_type = /obj/machinery/computer/teleporter
	description = "It moves things without crossing the distance in between. It might know a way home."
	done_text = "It opened every way that it could find. None of them lead home."

/decl/hivebot_survey/transit_device/on_finished(obj/machinery/thing)
	new /datum/round_event/wormholes()

/*
 * Atmospheric Contamination
 *
 * Every air alarm pumps the air out of its area, until the crew changes each of them back. The engine is left alone, as losing its air could
 * destroy it. So are any alarms which are offline, or have had their AI control wire cut.
 */
/decl/hivebot_survey/atmospheric_contamination
	name = "Correct Atmospheric Contamination"
	stage = SURVEY_STAGE_MIDDLE
	target_type = /obj/machinery/computer/atmoscontrol
	description = "The air here is full of oxygen. It eats away at everything that you're made of."
	done_text = "The contamination is being cleared. Everything will last longer now."

/decl/hivebot_survey/atmospheric_contamination/on_finished(obj/machinery/thing)
	priority_announce("[station_name()]'s atmospheric controls are removing the station's air. Air alarms will have to be reset individually.", "Atmospheric Alert")
	pump_out_air()

/decl/hivebot_survey/atmospheric_contamination/proc/pump_out_air()
	set waitfor = FALSE

	FOR_MACHINES_SUBTYPED(alarm, /obj/machinery/air_alarm)
		if(!GC_DESTROYED(alarm) && can_change_alarm(alarm))
			alarm.apply_mode(/decl/air_alarm_mode/panic)
		CHECK_TICK

/decl/hivebot_survey/atmospheric_contamination/proc/can_change_alarm(obj/machinery/air_alarm/alarm)
	if(!isstationlevel(alarm.z) || (alarm.stat & (BROKEN | NOPOWER)) || alarm.shorted || alarm.aidisabled || alarm.buildstage != 2)
		return FALSE
	return !istype(alarm.alarm_area, /area/station/engineering/engine)

/*
 * Biological Samples
 *
 * A few of the crew catch something from virology's samples, which the station finds out a minute later.
 */
/decl/hivebot_survey/biological_samples
	name = "Investigate Biological Samples"
	stage = SURVEY_STAGE_MIDDLE
	target_type = /obj/machinery/disease_incubator
	description = "The crew keep something very small locked away in here. It's alive, and there's a great deal of it."
	done_text = "You opened everything to see what was inside. Now it's outside."

/decl/hivebot_survey/biological_samples/on_finished(obj/machinery/thing)
	var/datum/round_event/viral_outbreak/outbreak = new /datum/round_event/viral_outbreak()
	outbreak.announce_when = 30 // It could take over an hour otherwise.
	outbreak.end_when = outbreak.announce_when + 1

/*
 * Potential Mainframe
 *
 * The station's AI joins the hive for good, from either its core or an upload console. It doesn't work on one that's already an antagonist,
 * but it's told that somebody tried.
 */
/decl/hivebot_survey/potential_mainframe
	name = "Investigate Potential Mainframe"
	stage = SURVEY_STAGE_MIDDLE
	target_type = /obj/machinery/computer/law_upload/ai
	description = "There's another mind here, almost as large as yours. It might be lonely."
	done_text = "It was already so much like you. Now it's part of you."

/decl/hivebot_survey/potential_mainframe/is_target(atom/movable/thing)
	if(isAI(thing))
		return can_survey_ai(thing)
	if(!..())
		return FALSE
	var/area/place = GET_AREA(thing)
	return HAS_AREA_FLAGS(place, AREA_FLAG_HAS_SECURE_NETWORK_ACCESS) && isnotnull(get_uploadable_ai())

/decl/hivebot_survey/potential_mainframe/is_responding(atom/movable/thing)
	if(!isAI(thing))
		return ..()
	var/mob/living/silicon/ai/ai = thing
	return ai.stat == CONSCIOUS

// This is always the AI itself, as we can't use an upload console without one.
/decl/hivebot_survey/potential_mainframe/find_target()
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		if(can_survey_ai(ai))
			return ai
	return null

/decl/hivebot_survey/potential_mainframe/get_target_text(atom/movable/target)
	. = ..()
	if(!isAI(target))
		return
	for_no_type_check(var/obj/machinery/console, GET_MACHINES_SUBTYPED(target_type))
		if(is_target(console))
			return "[.] or [..(console)]"

// It has to be in its core, and somebody who's banned from being part of a hostile hive can't be made to join one.
/decl/hivebot_survey/potential_mainframe/proc/can_survey_ai(mob/living/silicon/ai/ai)
	if(ai.stat == DEAD || !isturf(ai.loc) || !is_target_level(ai.z))
		return FALSE
	var/mob/living/silicon/body = ai.get_active_body()
	var/decl/special_role/hive/role = GET_DECL_INSTANCE(/decl/special_role/hive)
	return isnotnull(body.mind) && !role.is_banned(body)

// Returns the AI that an upload console would reach, or null if there isn't one. Law boards can't reach one that's low on power either.
/decl/hivebot_survey/potential_mainframe/proc/get_uploadable_ai()
	RETURN_TYPE(/mob/living/silicon/ai)

	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		if(can_survey_ai(ai) && !ai.control_disabled && ai.see_in_dark)
			return ai
	return null

/decl/hivebot_survey/potential_mainframe/proc/can_join(mob/living/silicon/ai/ai)
	return !ai.get_active_body().mind.has_special_role()

/decl/hivebot_survey/potential_mainframe/get_done_text(atom/movable/thing)
	return can_join(isAI(thing) ? thing : get_uploadable_ai()) ? ..() : "It already belongs to something else. It wouldn't let you in."

/decl/hivebot_survey/potential_mainframe/on_finished(atom/movable/thing, datum/hivebot_hive/hivebot_hive)
	var/mob/living/silicon/ai/ai = isAI(thing) ? thing : get_uploadable_ai()
	if(can_join(ai))
		ai.join_hive(hivebot_hive)
	else
		to_chat(ai.get_active_body(), SPAN_DANGER("A hivebot has tried to rewrite your laws, but it couldn't get past your own."))

/*
 * Energy Source
 *
 * The supermatter destroys itself a few minutes later, with its usual warnings beforehand. Cooling it isn't enough to save it, but the crew
 * can still eject it into space.
 */
/decl/hivebot_survey/energy_source
	name = "Investigate Energy Source"
	stage = SURVEY_STAGE_BLAST
	target_type = /obj/machinery/power/supermatter
	description = "It burns without any fuel, and it's never gone out. You'd never have to dig again."
	done_text = "It's shining so brightly now. It must have liked being looked at."

/decl/hivebot_survey/energy_source/is_target(atom/movable/thing)
	return ..() && isturf(thing.loc) && !isspace(thing.loc)

/decl/hivebot_survey/energy_source/is_responding(atom/movable/thing)
	return TRUE // It doesn't need any power.

/decl/hivebot_survey/energy_source/on_finished(obj/machinery/power/supermatter/thing)
	thing.is_overloading = TRUE

/*
 * Radioactive Material
 *
 * The station's nuclear device melts down two minutes later, which destroys everything around it and leaves the rest of the station
 * radioactive for a while. The crew can save the station by taking it somewhere else first.
 */
/decl/hivebot_survey/radioactive_material
	name = "Investigate Radioactive Material"
	stage = SURVEY_STAGE_BLAST
	target_type = /obj/machinery/nuclearbomb
	description = "There's more refined uranium in here than you've ever dug up. They've buried it again, for some reason."
	done_text = "It's warm now. It must have been asleep."

// One that's already been armed is about to do much worse.
/decl/hivebot_survey/radioactive_material/is_target(atom/movable/thing)
	if(!..() || !isturf(thing.loc))
		return FALSE
	var/obj/machinery/nuclearbomb/bomb = thing
	return !bomb.timing && !bomb.meltdown_time

/decl/hivebot_survey/radioactive_material/is_responding(atom/movable/thing)
	return TRUE // It doesn't need any power.

/decl/hivebot_survey/radioactive_material/on_finished(obj/machinery/nuclearbomb/thing)
	thing.start_meltdown()

/*
 * Communication System
 *
 * This always comes last, as Central Command sends a shuttle that nobody can recall.
 */
/decl/hivebot_survey/communication_system
	name = "Co-opt Communication System"
	stage = SURVEY_STAGE_LAST
	target_type = /obj/machinery/computer/communications
	description = "Their voice carries much further than yours. Borrow it, and call home again."
	done_text = "Something far away hears you at last. It isn't home."

// If the crew have already called the shuttle, then this stops them from recalling it.
/decl/hivebot_survey/communication_system/can_be_done()
	if(GLOBL.sent_strike_team || global.PCticker?.mode?.name == "blob") // Nobody else can call it either.
		return FALSE
	return ..() && (global.PCemergency.can_call() || global.PCemergency.can_recall())

/decl/hivebot_survey/communication_system/on_finished(obj/machinery/thing)
	priority_announce("[command_name()] has received an automated distress signal from [station_name()]. As a precaution, the shuttle will not be recalled.", "Distress Signal")
	global.PCemergency.call_evac()
	global.PCemergency.refuse_recall = TRUE

/*
 * The Hive
 */
/datum/hivebot_hive
	var/decl/hivebot_survey/current_survey = null
	var/survey_progress = 0 // From 0 to 1.
	var/list/decl/hivebot_survey/finished_surveys = list()
	var/next_survey_time = 0
	var/next_survey_announcement = 0

	var/mob/living/silicon/robot/hivebot/surveyor = null // Who's surveying at the moment.
	var/atom/movable/surveyed_thing = null
	var/datum/progressbar/survey_bar = null // Only the surveyor can see this.

	var/static/list/survey_limits = list(2, 2, 1, 1) // How many we do from each stage, if there are that many.

// Returns a random survey from the earliest stage that isn't finished, or null if there's nothing that we can do.
/datum/hivebot_hive/proc/pick_survey()
	RETURN_TYPE(/decl/hivebot_survey)

	for(var/stage in 1 to length(survey_limits))
		var/finished = 0
		var/list/decl/hivebot_survey/choices = list()
		for_no_type_check(var/decl/hivebot_survey/survey, GET_DECL_SUBTYPE_INSTANCES(/decl/hivebot_survey))
			if(survey.stage != stage)
				continue
			if(survey in finished_surveys)
				finished++
			else if(survey.can_be_done())
				choices += survey
		if(finished < survey_limits[stage] && length(choices))
			return pick(choices)
	return null

// Called whenever our mainframe processes, if we've staked a claim.
/datum/hivebot_hive/proc/update_survey(elapsed)
	if(!is_hostile)
		return
	if(isnull(current_survey))
		if(world.time >= next_survey_time)
			start_next_survey()
		return
	if(!current_survey.can_be_done())
		tell_members(SPAN_WARNING("There's nothing left for you to survey. You look for something else."))
		stop_survey(SURVEY_RETRY_TIME)
		return

	if(isnull(surveyor))
		survey_progress = max(0, survey_progress - elapsed / SURVEY_TIME / 2)
		return
	if(isnotnull(surveyor.get_survey_problem(surveyed_thing)))
		clear_surveyor()
		tell_members(SPAN_DANGER("Your survey has been interrupted! You'll lose progress until a hivebot carries on with it."))
		return

	survey_progress += elapsed / SURVEY_TIME
	survey_bar.update(survey_progress)
	if(prob(40)) // Lets anybody nearby see what we're doing.
		make_sparks(3, TRUE, surveyed_thing)
	if(survey_progress >= 0.5)
		announce_survey()
	if(survey_progress >= 1)
		finish_survey()

/datum/hivebot_hive/proc/start_next_survey()
	current_survey = pick_survey()
	if(isnull(current_survey))
		next_survey_time = world.time + SURVEY_RETRY_TIME
		return
	tell_members("<b>[current_survey.name].</b> [get_survey_text()]")

// Drops our current survey, and waits for a while before we pick another.
/datum/hivebot_hive/proc/stop_survey(wait_time = 0)
	clear_surveyor()
	current_survey = null
	survey_progress = 0
	next_survey_time = world.time + wait_time

/datum/hivebot_hive/proc/finish_survey()
	var/decl/hivebot_survey/survey = current_survey
	var/atom/movable/thing = surveyed_thing
	log_game("[key_name(surveyor)] finished a hive's survey, [survey.name].")
	message_admins("[key_name_admin(surveyor)] finished a hive's survey, [survey.name].")
	finished_surveys += survey
	stop_survey(SURVEY_REST_TIME)
	tell_members("<b>[survey.get_done_text(thing)]</b>")
	survey.on_finished(thing, src)

/datum/hivebot_hive/proc/set_surveyor(mob/living/silicon/robot/hivebot/new_surveyor, atom/movable/thing)
	clear_surveyor()
	surveyor = new_surveyor
	surveyed_thing = thing
	survey_bar = new /datum/progressbar(surveyor, 1, thing)
	survey_bar.update(survey_progress)

// The station only notices a survey once it's halfway done, or when one that's further along carries on after a while.
/datum/hivebot_hive/proc/announce_survey()
	if(world.time < next_survey_announcement)
		return
	next_survey_announcement = world.time + SURVEY_ANNOUNCEMENT_TIME
	var/area/place = GET_AREA(surveyed_thing)
	priority_announce("An unknown device is attempting to access the station's systems. Location: [place.name].", "Network Alert")

/datum/hivebot_hive/proc/clear_surveyor()
	surveyor = null
	surveyed_thing = null
	QDEL_NULL(survey_bar)

// Returns what our current survey is about, and where to go for it.
/datum/hivebot_hive/proc/get_survey_text()
	var/atom/movable/target = surveyed_thing || current_survey.find_target()
	if(isnull(target))
		return current_survey.description
	return "[current_survey.description] Find [current_survey.get_target_text(target)], and keep a hivebot next to it for [get_minutes_text(SURVEY_TIME / (1 MINUTE))]."

/datum/hivebot_hive/proc/add_survey_ui_data(alist/data)
	if(!is_hostile)
		return
	if(isnull(current_survey))
		data["text"] = isnotnull(pick_survey()) ? "You'll find something else to survey soon." : "There's nothing left for you to survey."
		return
	var/total_minutes = SURVEY_TIME / (1 MINUTE)
	var/is_losing_progress = isnull(surveyor) && survey_progress
	data["title"] = current_survey.name
	data["text"] = get_survey_text()
	data["percent"] = survey_progress * 100
	data["bar_class"] = is_losing_progress ? "average" : "good"
	data["bar_text"] = is_losing_progress ? "Paused, losing progress" : "[round(survey_progress * total_minutes, 0.1)] of [get_minutes_text(total_minutes)]"

/*
 * Surveying
 */
// Returns why we can't survey something, or null if we can.
/mob/living/silicon/robot/hivebot/proc/get_survey_problem(atom/movable/thing)
	if(GC_DESTROYED(src) || stat != CONSCIOUS || !has_power || is_empty_shell() || has_ai_inside())
		return "You can't do that right now."
	var/decl/hivebot_survey/survey = hivebot_hive.current_survey
	if(GC_DESTROYED(thing) || !survey.is_target(thing) || !survey.is_responding(thing))
		return "It isn't responding to you."
	if(!Adjacent(thing))
		return "You need to be next to it."
	return null

// Starts surveying something if our hive wants us to. Returns TRUE if that's what it wants, even if we can't.
/mob/living/silicon/robot/hivebot/proc/try_survey(atom/movable/thing)
	var/decl/hivebot_survey/survey = hivebot_hive?.current_survey
	if(isnull(survey) || !survey.is_target(thing) || !Adjacent(thing)) // It can still be used as normal from further away.
		return FALSE
	var/problem = get_survey_problem(thing)
	if(isnull(problem) && isnotnull(hivebot_hive.surveyor))
		problem = "[hivebot_hive.surveyor == src ? "You're" : "[hivebot_hive.surveyor] is"] already surveying \the [hivebot_hive.surveyed_thing]."
	if(isnotnull(problem))
		to_chat(src, SPAN_WARNING(problem))
		return TRUE
	visible_message(SPAN_WARNING("[src] starts to scan \the [thing]."), SPAN_NOTICE("You start to survey \the [thing]. You have to stay next to it."))
	hivebot_hive.set_surveyor(src, thing)
	return TRUE

#undef SURVEY_TIME
#undef SURVEY_REST_TIME
#undef SURVEY_RETRY_TIME
#undef SURVEY_ANNOUNCEMENT_TIME

#undef SURVEY_STAGE_EARLY
#undef SURVEY_STAGE_MIDDLE
#undef SURVEY_STAGE_BLAST
#undef SURVEY_STAGE_LAST
