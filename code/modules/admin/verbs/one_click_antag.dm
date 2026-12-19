/client/proc/one_click_antag()
	set category = PANEL_ADMIN
	set name = "Create Antagonist"
	set desc = "Auto-create an antagonist of your choice"

	if(isnotnull(holder))
		holder.one_click_antag()

/datum/admins/proc/one_click_antag()
	var/dat = "<B>One-click Antagonist</B><br>"
	for_no_type_check(var/decl/special_role/role, get_ordered_special_roles("create_order"))
		if(!role.create_hidden)
			dat += "<a href='byond://?src=\ref[src];makeAntag=[role.type]'>[role.create_label]</a><br>"
	SHOW_BROWSER(usr, dat, "window=oneclickantag;size=400x400")

// Called when one of the buttons in the window is clicked.
/datum/admins/proc/create_antagonists(role_path)
	if(!ispath(role_path, /decl/special_role))
		return
	var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
	if(isnull(role?.create_order) || role.create_hidden)
		return

	log_admin("[key_name(usr)] has spawned [role.create_log_name].")
	if(!role.create_antagonists())
		to_chat(usr, SPAN_WARNING("Unfortunately there weren't enough candidates available."))