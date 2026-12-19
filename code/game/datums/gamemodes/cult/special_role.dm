/decl/special_role/cultist
	name = "Cultist"

	role_type = SPECIAL_ROLE_CULTIST
	role_flag = BE_CULTIST

	restricted_jobs = list(
		/datum/job/chaplain, /datum/job/ai, /datum/job/robot,
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/hos, /datum/job/captain
	)

	report_name = "cultists"
	report_game_mode = /datum/game_mode/cult

	antag_hud_icon_state = "hudcultist"
	ninja_hud_icon_state = "hudcultist"

	team_icon_state = "cult"
	team_roles = list(/decl/special_role/cultist)