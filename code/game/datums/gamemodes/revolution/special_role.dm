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

/decl/special_role/revolutionary/on_gain(datum/mind/revolutionary)
	. = ..()
	global.PCticker?.mode?.update_rev_icons_added(revolutionary)

/decl/special_role/revolutionary/on_removal(datum/mind/revolutionary)
	. = ..()
	global.PCticker?.mode?.update_rev_icons_removed(revolutionary)

/decl/special_role/revolutionary/on_body_transfer(datum/mind/revolutionary, mob/living/old_body, mob/living/new_body)
	. = ..()
	global.PCticker?.mode?.update_all_rev_icons()

/decl/special_role/revolutionary/head
	name = "Head Revolutionary"

	role_type = SPECIAL_ROLE_HEAD_REVOLUTIONARY