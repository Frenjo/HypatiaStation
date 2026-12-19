/*
 * Miscellaneous
 */
/decl/admin_topic/use_secret
	href_key = "admin_secret"

/decl/admin_topic/use_secret/execute(mob/user, datum/admins/admin, list/href_list)
	var/secret_type = text2path(href_list["admin_secret"])
	if(!ispath(secret_type, /decl/hierarchy/admin_secret))
		return
	var/decl/hierarchy/admin_secret/secret = GET_DECL_INSTANCE(secret_type)
	secret.activate(user, admin)

/decl/admin_topic/check_ai_laws
	href_key = "adminchecklaws"

/decl/admin_topic/check_ai_laws/execute(mob/user, datum/admins/admin, list/href_list)
	admin.output_ai_laws()

/decl/admin_topic/edit_zas_settings
	href_key = "vsc"
	required_rights = R_ADMIN | R_SERVER

/decl/admin_topic/edit_zas_settings/execute(mob/user, datum/admins/admin, list/href_list)
	if(href_list["vsc"] == "airflow")
		global.vsc.ChangeSettingsDialog(user, vsc.settings)
	if(href_list["vsc"] == "plasma")
		global.vsc.ChangeSettingsDialog(user, vsc.plc.settings)
	if(href_list["vsc"] == "default")
		global.vsc.SetDefault(user)

/decl/admin_topic/inactive_custom_items
	href_key = "populate_inactive_customitems"
	required_rights = R_ADMIN | R_SERVER

/decl/admin_topic/inactive_custom_items/execute(mob/user, datum/admins/admin, list/href_list)
	populate_inactive_customitems_list(admin.owner)