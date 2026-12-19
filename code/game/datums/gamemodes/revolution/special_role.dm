/decl/special_role/revolutionary
	name = "Revolutionary"

	role_type = SPECIAL_ROLE_REVOLUTIONARY
	role_flag = BE_REV

	restricted_jobs = list(
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/ai, /datum/job/robot, /datum/job/captain,
		/datum/job/hop, /datum/job/hos, /datum/job/chief_engineer,
		/datum/job/rd, /datum/job/cmo
	)

	report_name = "revolutionaries"
	report_game_mode = /datum/game_mode/revolution

	antag_hud_icon_state = "hudrevolutionary"
	ninja_hud_icon_state = "hudrevolutionary"

	team_icon_state = "rev"
	team_roles = list(/decl/special_role/revolutionary, /decl/special_role/revolutionary/head)

// The leaders are listed first, and the heads of staff are listed last.
/decl/special_role/revolutionary/declare_report()
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/leaders_text = head_role.get_report()
	var/followers_text = get_report()
	if(isnotnull(leaders_text))
		to_world(leaders_text)
	if(isnotnull(followers_text))
		to_world(followers_text)
	if(isnotnull(leaders_text) || isnotnull(followers_text))
		to_world(get_heads_of_staff_report())

/decl/special_role/revolutionary/get_body_fate(mob/living/body)
	if(body.stat == DEAD)
		return "died"
	return isnotstationlevel(body.z) ? "fled the station" : "survived the revolution"

// Returns the list of every head of staff, with the revolution's targets in red.
/decl/special_role/revolutionary/proc/get_heads_of_staff_report()
	var/list/datum/mind/targets = list()
	for_no_type_check(var/datum/mind/leader, get_antagonists(/decl/special_role/revolutionary/head))
		for(var/datum/objective/mutiny/objective in leader.objectives)
			targets |= objective.target

	. = "<FONT size = 2><B>The heads of staff were:</B></FONT>"
	for(var/datum/mind/head_of_staff in global.PCticker.mode.get_all_heads())
		var/entry = get_report_entry(head_of_staff)
		. += (head_of_staff in targets) ? "<font color='red'>[entry]</font>" : entry

/decl/special_role/revolutionary/head
	name = "Head Revolutionary"

	role_type = SPECIAL_ROLE_HEAD_REVOLUTIONARY

	report_name = "head revolutionaries"

	antag_hud_icon_state = "hudheadrevolutionary"

	team_icon_state = "rev_head"

// The revolutionaries' report already includes this.
/decl/special_role/revolutionary/head/declare_report()
	return

// Gives the provided leader an objective for each living head of staff.
/decl/special_role/revolutionary/head/proc/forge_mutiny_objectives(datum/mind/leader)
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return

	for(var/datum/mind/head_of_staff in global.PCticker.mode.get_living_heads())
		add_mutiny_objective(leader, head_of_staff)

/decl/special_role/revolutionary/head/proc/add_mutiny_objective(datum/mind/leader, datum/mind/head_of_staff)
	var/is_rp_revolution = IS_GAME_MODE(/datum/game_mode/revolution/rp_revolution)
	var/datum/objective/mutiny/objective = add_objective(leader, is_rp_revolution ? /datum/objective/mutiny/rp : /datum/objective/mutiny)
	objective.target = head_of_staff
	objective.explanation_text = "[is_rp_revolution ? "Assassinate, convert or capture" : "Assassinate"] [head_of_staff.name], the [head_of_staff.assigned_job.title]."