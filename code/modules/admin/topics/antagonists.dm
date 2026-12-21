/*
 * Antagonists
 */
/decl/admin_topic/check_antagonists
	href_key = "check_antagonist"

/decl/admin_topic/check_antagonists/execute(mob/user, datum/admins/admin, list/href_list)
	admin.check_antagonists()

/decl/admin_topic/make_antagonists
	href_key = "makeAntag"

/decl/admin_topic/make_antagonists/execute(mob/user, datum/admins/admin, list/href_list)
	admin.create_antagonists(text2path(href_list["makeAntag"]))

/decl/admin_topic/traitor_panel
	href_key = "traitor"
	required_rights = R_ADMIN | R_MOD
	target_type = /mob

/decl/admin_topic/traitor_panel/execute(mob/user, datum/admins/admin, list/href_list, mob/M)
	if(!global.PCticker || !global.PCticker.mode)
		alert(user, "The game hasn't started yet!")
		return

	admin.show_traitor_panel(M)