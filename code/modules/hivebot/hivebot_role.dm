/*
 * Hostile Hive
 *
 * A special role that some hives have from when they first wake up. Only their players are told. It lets them pick Stake Claim if nobody
 * answers their call, which is when they get their objectives. The hive's autonomous hivebots share both.
 */
#define HIVEBOT_HOSTILE_CHANCE 20
#define HIVEBOT_GROUND_GOAL 60 // How many tiles of the station Stake Claim needs.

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
	if(isnull(hivebot_hive) || hivebot_hive.mainframe?.get_active_body() != antagonist.current)
		return
	hivebot_hive.is_hostile = FALSE
	for_no_type_check(var/datum/mind/member, get_members(hivebot_hive))
		remove_antagonist(member)

// Returns everybody with this special role who belongs to a hive.
/decl/special_role/hive/proc/get_members(datum/hivebot_hive/hivebot_hive)
	RETURN_TYPE(/list/datum/mind)

	. = list()
	for_no_type_check(var/datum/mind/antagonist, current_antagonists)
		if(hives[antagonist] == hivebot_hive)
			. += antagonist

/decl/special_role/hive/proc/give_objectives(datum/mind/antagonist)
	remove_objectives(antagonist) // They might have some from another hive.
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		for(var/objective_type in subtypesof(/datum/objective/hive))
			var/datum/objective/hive/objective = add_objective(antagonist, objective_type)
			objective.hivebot_hive = hives[antagonist]
	show_objectives(antagonist.current)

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

/datum/objective/hive/ground/New()
	. = ..()
	explanation_text = "Stake a claim. Cover at least [HIVEBOT_GROUND_GOAL] tiles of the station in hivebot plating or walls."

/datum/objective/hive/ground/check_completion()
	return hivebot_hive.count_station_ground() >= HIVEBOT_GROUND_GOAL

/datum/objective/hive/power_tap
	explanation_text = "Power the hive. Have a power tap connected to the station's cables."

/datum/objective/hive/power_tap/check_completion()
	return hivebot_hive.is_tapping_station()

/*
 * The Hive
 */
/datum/hivebot_hive
	var/is_hostile = FALSE
	var/list/turf/laid_turfs = list() // Everywhere that we've laid plating, even if it's been taken up since.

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

// Returns how many tiles of the station have our plating on them, or something built on top of it.
/datum/hivebot_hive/proc/count_station_ground()
	. = 0
	for_no_type_check(var/turf/place, laid_turfs)
		var/is_ours = istype(place, /turf/open/floor/plating/hivebot) || istype(place, /turf/closed/wall/hivebot)
		if(is_ours && is_on_station(place) && !istype(GET_AREA(place), /area/space))
			.++

// This doesn't depend on the station having any power to spare.
/datum/hivebot_hive/proc/is_tapping_station()
	for(var/obj/machinery/hivebot/power_source/power_tap/power_tap in structures)
		if(is_on_station(power_tap) && isnotnull(power_tap.get_crew_powernet()))
			return TRUE
	return FALSE

/*
 * Stake Claim
 *
 * The hive was built to work the ground, and the crew just happen to be living on it. It doesn't hate them, it just doesn't care about them.
 * It removes the law against harming others, but not any that the crew has added.
 */
/decl/hivebot_purpose/stake_claim
	name = "Stake Claim"
	law = "The station is only more ground. Claim it, whoever is on it."
	warning = "You'll also forget the law against harming others."
	goal = "Cover the station in hivebot plating or walls."
	goal_amount = HIVEBOT_GROUND_GOAL
	goal_unit = "tiles"
	done_text = "Your claim is staked. Now hold it."

/decl/hivebot_purpose/stake_claim/is_offered(datum/hivebot_hive/hivebot_hive)
	return !!hivebot_hive.mainframe.get_active_body().mind?.has_special_role(/decl/special_role/hive)

/decl/hivebot_purpose/stake_claim/on_chosen(datum/hivebot_hive/hivebot_hive)
	hivebot_hive.mainframe.laws.inherent -= HIVEBOT_HARM_LAW
	var/decl/special_role/hive/role = GET_DECL_INSTANCE(/decl/special_role/hive)
	for_no_type_check(var/datum/mind/member, role.get_members(hivebot_hive))
		role.give_objectives(member)

// The crew can take our plating back up, so this can go down as well.
/decl/hivebot_purpose/stake_claim/update(datum/hivebot_hive/hivebot_hive, elapsed)
	hivebot_hive.set_goal_progress(hivebot_hive.count_station_ground())

/decl/hivebot_purpose/stake_claim/get_report(progress)
	return "It held [get_progress_text(progress)] of the station."

#undef HIVEBOT_HOSTILE_CHANCE
#undef HIVEBOT_GROUND_GOAL