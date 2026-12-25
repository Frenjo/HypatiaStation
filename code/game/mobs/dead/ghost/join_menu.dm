/*
 * Join Menu
 *
 * The window that the "Join As..." button opens, which uses nano/templates/ghost_roles.tmpl and nano/css/ghost_roles.css.
 * What's listed in it comes from code/game/decls/ghost_roles.dm.
 */
/mob/dead/ghost/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	var/alist/data = alist("roles" = get_role_ui_data())
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "ghost_roles.tmpl", "Join As...", 460, 320)
		ui.add_stylesheet("ghost_roles.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

/mob/dead/ghost/get_nanoui_status(mob/user)
	return user == src ? STATUS_INTERACTIVE : STATUS_DISABLED

/mob/dead/ghost/proc/get_role_ui_data()
	RETURN_TYPE(/list)

	. = list()
	for_no_type_check(var/decl/ghost_role/role, GET_DECL_SUBTYPE_INSTANCES(/decl/ghost_role))
		. += list(alist(
			"type" = "[role.type]",
			"name" = role.name,
			"desc" = role.desc,
			"problem" = role.get_problem(src)
		))