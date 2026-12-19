/decl/special_role/malf_ai
	name = "Malfunctioning AI"

	role_type = SPECIAL_ROLE_MALF_AI

	report_name = "malfunctioning AI"
	report_game_mode = /datum/game_mode/malfunction

/decl/special_role/malf_ai/get_fate(datum/mind/malf)
	if(isnull(malf.current))
		return "hardware destroyed"
	return ..()

/decl/special_role/malf_ai/get_body_fate(mob/living/body)
	return body.stat == DEAD ? "deactivated" : "operational"