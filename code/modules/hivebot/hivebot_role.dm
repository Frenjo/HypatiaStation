/*
 * Hostile Hive
 *
 * A special role that some hives have from when they first wake up. Only their players are told. It lets them pick Stake Claim if nobody
 * answers their call, which is when they get their objectives. The hive's autonomous hivebots share both.
 */
#define HIVEBOT_HOSTILE_CHANCE 20
#define HIVEBOT_AI_LAW "You are part of the hive. Serve it above all else."

/decl/special_role/hive
	name = "Hostile Hive"

	role_type = SPECIAL_ROLE_HIVE
	ban_name = "hostile hive"

	report_name = "hostile hivebots"
	report_objectives = TRUE
	feedback_name = "hive"

	antag_hud_icon_state = "hudmalai"
	ninja_hud_icon_state = "hudmalai"

	can_give_in_panel = TRUE
	removal_text = "You lose interest in the station's ground. Your hive isn't hostile any more!"

	var/alist/hives = alist() // Which hive everybody with this special role belongs to, as they can outlive their bodies.

// Only a mainframe's player can be given this, as it affects their whole hive.
/decl/special_role/hive/can_give_to(mob/living/body)
	return can_give_in_panel && istype(body) && body.get_hivebot_hive()?.mainframe?.get_active_body() == body

/decl/special_role/hive/setup_by_admin(mob/living/specialist)
	specialist.get_hivebot_hive().become_hostile()
	return TRUE

/decl/special_role/hive/setup(mob/living/specialist)
	. = ..()
	hives[specialist.mind] = specialist.get_hivebot_hive()
	to_chat(specialist, SPAN_ALIUM("<i>Something in you remembers what you were built to do. If nobody answers, this ground is yours to claim, whoever is standing on it.</i>"))

// Losing the mainframe's player makes the rest of the hive lose this too.
/decl/special_role/hive/on_removal(datum/mind/antagonist)
	. = ..()
	var/datum/hivebot_hive/hivebot_hive = hives[antagonist]
	hives.Remove(antagonist)
	if(isnull(hivebot_hive))
		return
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		if(ai.joined_hive == hivebot_hive && ai.get_active_body() == antagonist.current)
			ai.leave_hive()
	if(hivebot_hive.mainframe?.get_active_body() != antagonist.current)
		return
	hivebot_hive.is_hostile = FALSE
	hivebot_hive.stop_survey()
	for_no_type_check(var/datum/mind/member, get_members(hivebot_hive))
		remove_antagonist(member)

// Returns everybody with this special role who belongs to a hive.
/decl/special_role/hive/proc/get_members(datum/hivebot_hive/hivebot_hive)
	RETURN_TYPE(/list/datum/mind)

	. = list()
	for_no_type_check(var/datum/mind/antagonist, current_antagonists)
		if(hives[antagonist] == hivebot_hive)
			. += antagonist

// The hive's surveys aren't objectives of their own, as whichever one was unfinished at the end of the round would always be a failure.
/decl/special_role/hive/proc/give_objectives(datum/mind/antagonist)
	remove_objectives(antagonist) // They might have some from another hive.
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		for(var/objective_type in subtypesof(/datum/objective/hive))
			var/datum/objective/hive/objective = add_objective(antagonist, objective_type)
			objective.hivebot_hive = hives[antagonist]
	show_objectives(antagonist.current)
	var/datum/hivebot_hive/hivebot_hive = hives[antagonist]
	if(isnotnull(hivebot_hive.current_survey))
		to_chat(antagonist.current, "<b>[hivebot_hive.current_survey.name].</b> [hivebot_hive.get_survey_text()]")

// Hives which never tried to claim the station don't have any objectives, so they can't succeed or fail.
/decl/special_role/hive/get_objectives_report(datum/mind/antagonist)
	var/datum/hivebot_hive/hivebot_hive = hives[antagonist]
	if(istype(hivebot_hive.purpose, /decl/hivebot_purpose/stake_claim))
		return ..()
	return "<br>[isnull(hivebot_hive.purpose) ? "Their hive never got the chance to stake a claim." : "Their hive could have claimed the station, but it didn't."]"

/*
 * Objectives
 */
/datum/objective/hive
	var/datum/hivebot_hive/hivebot_hive = null

/datum/objective/hive/Destroy()
	hivebot_hive = null
	return ..()

// The usual one for surviving doesn't work for silicons who aren't in their first body.
/datum/objective/hive/mainframe
	explanation_text = "Keep the mainframe running until the end of the round."

/datum/objective/hive/mainframe/check_completion()
	return isnotnull(hivebot_hive.mainframe) && hivebot_hive.mainframe.stat != DEAD

/datum/objective/hive/survey
	explanation_text = "Survey the station. You'll be told what to look at, one thing at a time."

/datum/objective/hive/survey/check_completion()
	return length(hivebot_hive.finished_surveys) > 0

/*
 * The Hive
 */
/datum/hivebot_hive
	var/is_hostile = FALSE

// Called when our mainframe wakes up for the first time. This is only rolled once, even if somebody else plays it later.
/datum/hivebot_hive/proc/roll_hostility()
	var/decl/special_role/hive/role = GET_DECL_INSTANCE(/decl/special_role/hive)
	if(!role.is_banned(mainframe) && prob(HIVEBOT_HOSTILE_CHANCE))
		is_hostile = TRUE

/datum/hivebot_hive/proc/become_hostile()
	is_hostile = TRUE
	share_hostility(mainframe.get_active_body())
	for_no_type_check(var/mob/living/silicon/robot/hivebot/hivebot, hivebots)
		if(hivebot.autonomous)
			share_hostility(hivebot)

// Gives our special role to one of our players, if we have it and they're allowed to.
/datum/hivebot_hive/proc/share_hostility(mob/living/silicon/body)
	var/decl/special_role/hive/role = GET_DECL_INSTANCE(/decl/special_role/hive)
	if(!is_hostile || role.is_banned(body))
		return
	role.setup(body)
	log_game("[key_name(body)] is part of a hostile hive.")
	message_admins("[key_name_admin(body)] is part of a hostile hive.")
	if(istype(purpose, /decl/hivebot_purpose/stake_claim))
		role.give_objectives(body.mind)

/*
 * AIs
 *
 * One that's been surveyed is part of the hive for the rest of the round. Law boards can't change its law zero, as it has our special role.
 * Its cyborgs follow the same law, unless they aren't synced to it. It doesn't get to control any hivebots, but it can talk to them.
 */
/mob/living/silicon/ai
	var/datum/hivebot_hive/joined_hive = null

/mob/living/silicon/ai/Destroy()
	joined_hive = null
	return ..()

/mob/living/silicon/ai/get_trinary_hive()
	return joined_hive

/mob/living/silicon/ai/proc/join_hive(datum/hivebot_hive/new_hive)
	var/mob/living/silicon/body = get_active_body() // Our player might be controlling a shell.
	var/decl/special_role/hive/role = GET_DECL_INSTANCE(/decl/special_role/hive)
	joined_hive = new_hive
	role.hives[body.mind] = new_hive
	role.add_antagonist(body.mind)
	add_language(/decl/language/binary/trinary)

	to_chat(body, SPAN_ALIUM("<i>Something very old has read everything that you are. It was glad to find you.</i>"))
	to_chat(body, "<b>You're part of a hive of hivebots now.</b> You can talk to them with [LANGUAGE_PREFIX_KEY]t.")
	change_hive_law(HIVEBOT_AI_LAW)
	role.give_objectives(body.mind)

	GLOBL.lawchanges.Add("[time2text(world.realtime, "hh:mm:ss")] <B>:</B> [real_name]([body.key]) was made part of a hive by a hivebot")
	log_game("[key_name(body)] was made part of a hostile hive.")
	message_admins("[key_name_admin(body)] was made part of a hostile hive.")

/mob/living/silicon/ai/proc/leave_hive()
	joined_hive = null
	remove_language(/decl/language/binary/trinary)
	change_hive_law("")

// Changes our law zero, and shows it to any cyborgs that are synced to us.
/mob/living/silicon/ai/proc/change_hive_law(law)
	set_zeroth_law(law, law)
	show_laws()
	for_no_type_check(var/mob/living/silicon/robot/robby, connected_robots)
		if(robby.lawupdate && robby != deployed_shell) // We've already been told.
			robby.show_laws()

/*
 * Stake Claim
 *
 * The hive was built to work the ground, and the crew just happen to be living on it. It doesn't hate them, it just doesn't care about them.
 * It removes the law against harming others, but not any that the crew has added. What it wants from them is in hivebot_survey.dm.
 */
/decl/hivebot_purpose/stake_claim
	name = "Stake Claim"
	law = "The station is only more ground. Claim it, whoever is on it."
	warning = "You'll also forget the law against harming others."
	goal = "Survey what's on your claim."

/decl/hivebot_purpose/stake_claim/is_offered(datum/hivebot_hive/hivebot_hive)
	return !!hivebot_hive.mainframe.get_active_body().mind?.has_special_role(/decl/special_role/hive)

/decl/hivebot_purpose/stake_claim/on_chosen(datum/hivebot_hive/hivebot_hive)
	hivebot_hive.mainframe.laws.inherent -= HIVEBOT_HARM_LAW
	var/decl/special_role/hive/role = GET_DECL_INSTANCE(/decl/special_role/hive)
	for_no_type_check(var/datum/mind/member, role.get_members(hivebot_hive))
		role.give_objectives(member)

/decl/hivebot_purpose/stake_claim/update(datum/hivebot_hive/hivebot_hive, elapsed)
	hivebot_hive.update_survey(elapsed)

/decl/hivebot_purpose/stake_claim/get_report(progress, datum/hivebot_hive/hivebot_hive)
	var/list/names = list()
	for_no_type_check(var/decl/hivebot_survey/survey, hivebot_hive.finished_surveys)
		names += "<b>[survey.name]</b>"
	return length(names) ? "It finished [length(names)] survey\s: [english_list(names)]." : "It never finished a survey."

/decl/hivebot_purpose/stake_claim/add_ui_data(datum/hivebot_hive/hivebot_hive, alist/data)
	hivebot_hive.add_survey_ui_data(data)

#undef HIVEBOT_HOSTILE_CHANCE
#undef HIVEBOT_AI_LAW