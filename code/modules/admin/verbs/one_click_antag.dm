/client/proc/one_click_antag()
	set category = PANEL_ADMIN
	set name = "Create Antagonist"
	set desc = "Auto-create an antagonist of your choice"

	holder?.ui_interact(mob, "create_antagonist")

// This uses nano/templates/create_antagonist.tmpl and nano/css/antagonist.css.
/datum/admins/ui_interact(mob/user, ui_key = "create_antagonist", datum/nanoui/ui = null)
	var/list/crew_roles = list()
	var/list/ghost_roles = list()
	for_no_type_check(var/decl/special_role/role, get_ordered_special_roles("create_order"))
		if(role.create_hidden)
			continue
		var/alist/role_data = alist("type" = "[role.type]", "label" = role.create_label, "amount" = role.create_amount)
		if(isnull(role.create_prompt))
			crew_roles += list(role_data)
		else
			ghost_roles += list(role_data)

	var/alist/data = alist("crew_roles" = crew_roles, "ghost_roles" = ghost_roles)
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "create_antagonist.tmpl", "Create Antagonist", 400, 400)
		ui.add_stylesheet("antagonist.css")
		ui.set_initial_data(data)
		ui.open()

/datum/admins/get_nanoui_status(mob/user)
	return (user.client == owner && (rights & R_FUN)) ? STATUS_INTERACTIVE : STATUS_DISABLED

// Called when one of the buttons in the window is clicked.
/datum/admins/proc/create_antagonists(role_path)
	if(!check_rights(R_FUN) || !ispath(role_path, /decl/special_role))
		return
	var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
	if(isnull(role?.create_order) || role.create_hidden)
		return

	log_admin("[key_name(usr)] has spawned [role.create_log_name].")
	if(!role.create_antagonists())
		to_chat(usr, SPAN_WARNING("Unfortunately there weren't enough candidates available."))