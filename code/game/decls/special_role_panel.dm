/*
 * Admin Panel
 *
 * Every special role with a panel_key has a section in the panel that admins use to edit somebody's special roles.
 */
/decl/special_role
	var/panel_key = null // The name that this special role's section uses in its links.
	var/panel_title = null
	var/panel_order = null // Where the section goes in the panel, from lowest to highest.

	var/loyalty_implant_text = null // What somebody is told when a loyalty implant takes this special role away, or null if it doesn't.

// Returns TRUE if the panel should include this special role's section for the provided body.
/decl/special_role/proc/has_panel_section(mob/living/body)
	return ishuman(body) || ismonkey(body)

/decl/special_role/proc/get_panel_section(datum/mind/antagonist)
	var/title = (type in global.PCticker.mode.antagonist_roles) ? uppertext(panel_title) : panel_title
	return "<i><b>[title]</b></i>: [get_panel_content(antagonist)]"

// Returns everything after the title of this special role's section.
/decl/special_role/proc/get_panel_content(datum/mind/antagonist)
	return ""

// Returns a link which calls handle_panel_action() with the provided action.
/decl/special_role/proc/get_panel_link(datum/mind/antagonist, action, text)
	return "<a href='byond://?src=\ref[antagonist];[panel_key]=[action]'>[text]</a>"

// Called when an admin clicks on one of the links in this special role's section.
/decl/special_role/proc/handle_panel_action(datum/mind/antagonist, mob/user, action)
	return

// Gives this special role to somebody who was chosen by an admin. Returns FALSE if it didn't work.
/decl/special_role/proc/setup_by_admin(mob/living/specialist)
	return setup(specialist)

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