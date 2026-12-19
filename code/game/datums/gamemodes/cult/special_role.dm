/decl/special_role/cultist
	name = "Cultist"

	role_type = SPECIAL_ROLE_CULTIST
	role_flag = BE_CULTIST

	restricted_jobs = list(
		/datum/job/chaplain, /datum/job/ai, /datum/job/robot,
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/hos, /datum/job/captain
	)

/decl/special_role/cultist/on_gain(datum/mind/cultist)
	. = ..()
	global.PCticker?.mode?.update_cult_icons_added(cultist)

/decl/special_role/cultist/on_removal(datum/mind/cultist)
	. = ..()
	global.PCticker?.mode?.update_cult_icons_removed(cultist)

/decl/special_role/cultist/on_body_transfer(datum/mind/cultist, mob/living/old_body, mob/living/new_body)
	. = ..()
	global.PCticker?.mode?.update_all_cult_icons()