/*
 * Antagonist Panel
 *
 * The window that admins use to edit somebody's special roles, memory and objectives.
 * This uses nano/templates/antagonist_panel.tmpl and nano/css/antagonist.css.
 * The buttons are handled in mind_topic.dm, and each special role's row comes from special_role_panel.dm.
 */
/datum/mind/proc/edit_memory(mob/user)
	if(isnull(global.PCticker?.mode))
		alert(user, "Not before round-start!", "Alert")
		return

	ui_interact(user)

/datum/mind/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	var/alist/data = get_panel_data(user)
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, src, ui_key, "antagonist_panel.tmpl", "Antagonist Panel", 730, 920)
		ui.add_stylesheet("antagonist.css")
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

// Only admins can use this, but anybody else who's able to open it can still look.
/datum/mind/get_nanoui_status(mob/user)
	var/datum/admins/holder = user.client?.holder
	if(isnull(holder))
		return STATUS_DISABLED
	return (holder.rights & R_ADMIN) ? STATUS_INTERACTIVE : STATUS_UPDATE

/datum/mind/proc/get_panel_data(mob/user)
	RETURN_TYPE(/alist)

	var/list/role_rows = list()
	for_no_type_check(var/decl/special_role/role, get_ordered_special_roles("panel_order"))
		role_rows += list(role.get_panel_row(src, user))
	role_rows += list(get_panel_monkey_row())
	for_no_type_check(var/decl/special_role/role, get_unordered_panel_roles())
		role_rows += list(role.get_panel_row(src, user))

	var/list/objective_data = list()
	for_no_type_check(var/datum/objective/objective, objectives)
		objective_data += list(alist(
			"ref" = "\ref[objective]",
			"text" = objective.explanation_text,
			"completed" = objective.completed ? TRUE : FALSE
		))

	return alist(
		"name" = name,
		"real_name" = (isnotnull(current) && current.real_name != name) ? current.real_name : null,
		"key" = key,
		"connected" = active ? TRUE : FALSE,
		"job" = assigned_job?.title,
		"implants" = get_panel_implant_rows(),
		"roles" = role_rows,
		"objectives" = objective_data,
		"objective_buttons" = get_panel_objective_buttons(),
		"memory" = memory
	)

/datum/mind/proc/get_panel_implant_rows()
	RETURN_TYPE(/list)

	. = list()
	if(current?.is_lesser_form())
		. += list(get_antagonist_panel_row("Loyalty", list(list(get_antagonist_panel_note("Don't implant that monkey!")))))
	else if(ishuman(current))
		var/mob/living/carbon/human/body = current
		. += list(get_panel_implant_row("Mindshield", body.is_mindshield_implanted(), "shieldadd", "shieldremove"))
		. += list(get_panel_implant_row("Loyalty", body.is_loyalty_implanted(), "loyaltyadd", "loyaltyremove"))

/datum/mind/proc/get_panel_implant_row(title, is_implanted, add_action, remove_action)
	RETURN_TYPE(/alist)

	return get_antagonist_panel_row(title, list(list(
		get_antagonist_panel_button(is_implanted ? "Remove" : "No Implant", alist("implant" = remove_action), is_implanted ? null : "selected"),
		get_antagonist_panel_button(is_implanted ? "Implanted" : "Implant Him!", alist("implant" = add_action), is_implanted ? "selected" : null)
	)))

// This isn't a special role, but it goes with them as it's how somebody becomes an antagonist in the monkey game mode.
/datum/mind/proc/get_panel_monkey_row()
	RETURN_TYPE(/alist)

	var/is_monkey = current?.is_lesser_form()
	var/is_human = ishuman(current) && !is_monkey
	var/is_infected = is_monkey && isnotnull(locate(/datum/disease/jungle_fever) in current.viruses)
	var/is_other = !is_monkey && !is_human
	return get_antagonist_panel_row("Monkey", list(list(
		get_antagonist_panel_button("Human", alist("monkey" = "human"), is_other ? "disabled" : (is_human ? "selected" : null)),
		get_antagonist_panel_button("Healthy", alist("monkey" = "healthy"), is_other ? "disabled" : ((is_monkey && !is_infected) ? "selected" : null)),
		get_antagonist_panel_button("Infected", alist("monkey" = "infected"), is_other ? "disabled" : (is_infected ? "selected" : null)),
		get_antagonist_panel_button("Other", null, is_other ? "selected" : "disabled")
	)), is_monkey)

// Returns the first of this mind's special roles that uses an uplink, or null if none of them do.
/datum/mind/proc/get_uplink_role()
	RETURN_TYPE(/decl/special_role)

	for(var/role_path in special_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		if(role.uses_uplink)
			return role
	return null

/datum/mind/proc/get_panel_uplink_buttons(mob/user)
	RETURN_TYPE(/list)

	. = list(get_antagonist_panel_button("Give Uplink", alist("common" = "uplink"), ishuman(current) ? null : "disabled"))
	var/obj/item/uplink/uplink = ishuman(current) ? find_syndicate_uplink() : null
	if(isnotnull(uplink))
		var/can_edit = user.client?.holder?.rights & R_FUN
		. += list(get_antagonist_panel_button("[uplink.uses] Crystals", alist("common" = "crystals"), can_edit ? null : "disabled"))

// Returns a button for each special role that can give objectives to this mind, if it doesn't have any.
/datum/mind/proc/get_panel_objective_buttons()
	RETURN_TYPE(/list)

	. = list()
	if(length(objectives))
		return

	var/status = CONFIG_GET(/decl/configuration_entry/objectives_disabled) ? "disabled" : null
	for(var/role_path in special_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		if(isnotnull(role.objectives_label))
			. += list(role.get_panel_button(role.objectives_label, "autoobjectives", status, role.objectives_icon))

// Each group is a list of notes and buttons, which the panel separates with a line.
/proc/get_antagonist_panel_row(title, list/groups, is_antagonist = FALSE)
	RETURN_TYPE(/alist)

	var/list/group_data = list()
	for(var/list/group in groups)
		group_data += list(alist("items" = group))
	return alist("title" = title, "is_antagonist" = is_antagonist ? TRUE : FALSE, "groups" = group_data)

// The status can be "selected" or "disabled", which both stop the button from being clicked.
/proc/get_antagonist_panel_button(text, alist/link, status = null, icon = null)
	RETURN_TYPE(/alist)

	return alist("text" = text, "link" = status ? null : link, "status" = status, "icon" = icon)

/proc/get_antagonist_panel_note(text)
	RETURN_TYPE(/alist)

	return alist("note" = text)