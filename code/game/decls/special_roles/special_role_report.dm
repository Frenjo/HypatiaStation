/*
 * Round End Report
 *
 * Every special role with a report_name is listed at the end of the round.
 */
/decl/special_role
	var/report_name = null // What everybody with this special role is called, or null if they aren't listed.
	var/report_game_mode = null // The type of game mode that always lists this special role, even if nobody has it.

	var/list/extra_reported_roles = list() // Special roles without a list of their own, which go on this one instead.

	var/report_objectives = FALSE // Whether everybody's objectives are listed too.
	var/report_failure_text = "has failed!"
	var/feedback_name = "traitor" // The start of the variable names that objectives are recorded under.

// Tells everybody who had this special role.
/decl/special_role/proc/declare_report()
	var/text = get_report()
	if(isnotnull(text))
		to_world(text)

// Returns the list of everybody who had this special role, or null if there's nothing to say.
/decl/special_role/proc/get_report()
	if(isnull(report_name))
		return null

	var/list/datum/mind/antagonists = get_reported_antagonists()
	if(!length(antagonists) && (isnull(report_game_mode) || !IS_GAME_MODE(report_game_mode)))
		return null

	. = "<FONT size = 2><B>The [report_name] were:</B></FONT>"
	for_no_type_check(var/datum/mind/antagonist, antagonists)
		. += get_report_entry(antagonist)
		. += get_report_details(antagonist)
		if(report_objectives)
			. += get_objectives_report(antagonist)

// Returns the typepaths of every special role on this one's list.
/decl/special_role/proc/get_reported_roles()
	RETURN_TYPE(/list)

	return list(type) + extra_reported_roles

// Returns everybody who is on this special role's list.
/decl/special_role/proc/get_reported_antagonists()
	RETURN_TYPE(/list/datum/mind)

	. = list()
	for(var/role_path in get_reported_roles())
		. |= get_antagonists(role_path)

// Returns the line which says who somebody was and what happened to them.
/decl/special_role/proc/get_report_entry(datum/mind/antagonist)
	return "<br>[antagonist.key] was [antagonist.name] ([get_fate(antagonist)])"

// Returns anything else that should be listed below somebody's name.
/decl/special_role/proc/get_report_details(datum/mind/antagonist)
	return ""

// Returns what happened to the provided mind.
/decl/special_role/proc/get_fate(datum/mind/antagonist)
	if(antagonist.in_long_term_storage)
		return "entered long-term storage"

	var/mob/living/body = antagonist.current
	if(isnull(body))
		return "body destroyed"

	. = get_body_fate(body)
	if(body.real_name != antagonist.name)
		. += " as [body.real_name]"

/decl/special_role/proc/get_body_fate(mob/living/body)
	return body.stat == DEAD ? "died" : "survived"

// Returns FALSE if the provided mind has failed no matter how their objectives went.
/decl/special_role/proc/can_succeed(datum/mind/antagonist)
	return !antagonist.in_long_term_storage // Their objectives were deleted, so there'd be nothing left to fail.

// Returns the list of somebody's objectives and whether they succeeded overall.
/decl/special_role/proc/get_objectives_report(datum/mind/antagonist)
	. = ""
	var/list/reported_roles = get_reported_roles()
	var/succeeded = can_succeed(antagonist)
	var/count = 1
	for(var/datum/objective/objective in antagonist.objectives)
		// Objectives that admins have added don't belong to any special role, so they always count.
		if(isnotnull(objective.special_role) && !(objective.special_role in reported_roles))
			continue

		var/completed = objective.check_completion()
		if(!completed)
			succeeded = FALSE
		. += get_objective_report(objective, count, completed)
		count++

	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return

	var/list/role_names = list()
	for(var/role_path in antagonist.special_roles & reported_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		role_names += role.role_type
	var/role_text = lowertext(jointext(role_names, ", "))

	if(succeeded)
		. += "<br><font color='green'><B>The [role_text] was successful!</B></font>"
		feedback_add_details("[feedback_name]_success", "SUCCESS")
	else
		. += "<br><font color='red'><B>The [role_text] [report_failure_text]</B></font>"
		feedback_add_details("[feedback_name]_success", "FAIL")

// Returns the line for a single objective, and records how it went.
/decl/special_role/proc/get_objective_report(datum/objective/objective, number, completed)
	feedback_add_details("[feedback_name]_objective", "[objective.type]|[completed ? "SUCCESS" : "FAIL"]")
	return "<br><B>Objective #[number]</B>: [objective.explanation_text] [completed ? "<font color='green'><B>Success!</B></font>" : "<font color='red'>Fail.</font>"]"