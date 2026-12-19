/*
 * Admin Panel
 *
 * Every special role has a row in the panel that admins use to edit somebody's special roles.
 * See mind_panel.dm for the rest of the panel.
 */
/decl/special_role
	var/panel_order = null // Where the row goes in the panel, from lowest to highest. Any without this go at the end, in alphabetical order.
	var/can_give_in_panel = FALSE // Whether setup_by_admin() does everything that somebody needs to be this special role.
	var/removal_text = null // What somebody is told when an admin takes this special role away.

	var/uses_uplink = FALSE // Whether somebody with this special role can be given an uplink in the panel.

	// The button that gives objectives to somebody who doesn't have any, or null if there isn't one.
	var/objectives_label = null
	var/objectives_icon = "shuffle"

	var/loyalty_implant_text = null // What somebody is told when a loyalty implant takes this special role away, or null if it doesn't.

// Returns TRUE if an admin can give this special role to the provided body.
/decl/special_role/proc/can_give_to(mob/living/body)
	return can_give_in_panel && ishuman(body)

// Returns TRUE if this special role's extra buttons should be shown for the provided mind.
/decl/special_role/proc/has_panel_tools(datum/mind/antagonist)
	return antagonist.has_special_role(type)

// Returns a list of groups, which are each a list of notes and buttons, to go after the "No" and "Yes" buttons.
/decl/special_role/proc/get_panel_tools(datum/mind/antagonist)
	RETURN_TYPE(/list)

	return list()

/decl/special_role/proc/get_panel_row(datum/mind/antagonist, mob/user)
	RETURN_TYPE(/alist)

	var/is_antagonist = antagonist.has_special_role(type)
	var/yes_status = null
	if(is_antagonist)
		yes_status = "selected"
	else if(!can_give_to(antagonist.current))
		yes_status = "disabled"

	var/list/groups = list(list(
		get_panel_button("No", "clear", is_antagonist ? null : "selected"),
		get_panel_button("Yes", "give", yes_status)
	))
	if(has_panel_tools(antagonist))
		groups += get_panel_tools(antagonist)
	if(is_antagonist && antagonist.get_uplink_role() == src) // They can only have one uplink, however many special roles use it.
		groups += list(antagonist.get_panel_uplink_buttons(user))
	return get_antagonist_panel_row(name, groups, is_antagonist)

// Returns a button which calls handle_panel_action() with the provided action.
/decl/special_role/proc/get_panel_button(text, action, status = null, icon = null)
	RETURN_TYPE(/alist)

	return get_antagonist_panel_button(text, alist("special_role" = "[type]", "role_action" = action), status, icon)

// Called when an admin clicks on one of the buttons for this special role.
/decl/special_role/proc/handle_panel_action(datum/mind/antagonist, mob/user, action)
	var/mob/living/body = antagonist.current
	switch(action)
		if("give")
			if(antagonist.has_special_role(type) || !can_give_to(body))
				return
			if(!setup_by_admin(body))
				to_chat(user, SPAN_WARNING("Making [body] \a [lowertext(name)] failed!"))
				return
			log_admin("[key_name_admin(user)] has [role_type]'ed [body].")

		if("clear")
			if(!remove_antagonist(antagonist))
				return
			take_unused_uplink(antagonist)
			to_chat(body, SPAN_DANGER("<font size=3>[removal_text || "You have been brainwashed! You are no longer \a [lowertext(name)]!"]</font>"))
			log_admin("[key_name_admin(user)] has de-[role_type]'ed [body].")

		if("autoobjectives")
			if(length(antagonist.objectives) || !antagonist.has_special_role(type) || CONFIG_GET(/decl/configuration_entry/objectives_disabled))
				return
			forge_objectives_by_admin(antagonist)
			to_chat(user, SPAN_INFO("The objectives for [lowertext(name)] [antagonist.key] have been generated. You can edit them and announce them manually."))

// Gives this special role to somebody who was chosen by an admin. Returns FALSE if it didn't work.
/decl/special_role/proc/setup_by_admin(mob/living/specialist)
	return setup(specialist)

// Gives new objectives to somebody who already has this special role.
/decl/special_role/proc/forge_objectives_by_admin(datum/mind/antagonist)
	return

// Takes the uplink away from somebody who has just lost this special role, unless another one still uses it.
/decl/special_role/proc/take_unused_uplink(datum/mind/antagonist)
	if(uses_uplink && isnull(antagonist.get_uplink_role()))
		antagonist.take_uplink()

// Returns every special role which has a value for the provided variable, ordered from lowest to highest.
/proc/get_ordered_special_roles(order_variable)
	RETURN_TYPE(/list/decl/special_role)

	var/list/decl/special_role/roles = list()
	for_no_type_check(var/decl/special_role/role, GET_DECL_SUBTYPE_INSTANCES(/decl/special_role))
		if(isnull(role.vars[order_variable]))
			continue

		var/index = 1
		for_no_type_check(var/decl/special_role/other, roles)
			if(other.vars[order_variable] > role.vars[order_variable])
				break
			index++
		roles.Insert(index, role)
	return roles

// Returns every special role without a place in the panel, in alphabetical order.
/proc/get_unordered_panel_roles()
	RETURN_TYPE(/list/decl/special_role)

	var/list/decl/special_role/roles = list()
	for_no_type_check(var/decl/special_role/role, GET_DECL_SUBTYPE_INSTANCES(/decl/special_role))
		if(isnotnull(role.panel_order))
			continue

		var/index = 1
		for_no_type_check(var/decl/special_role/other, roles)
			if(sorttext(role.name, other.name) == 1)
				break
			index++
		roles.Insert(index, role)
	return roles