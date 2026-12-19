/*
 * View Variables Actions
 *
 * Each subtype is something that can be done to a datum from its View Variables window.
 * Those with a section are also listed in the window's dropdown menu, in the order that they're defined in.
 */
/decl/vv_action
	// The text of this action's dropdown option.
	var/name = null
	// The section of the dropdown menu that this is in. If this isn't set, then it won't be listed.
	var/section = null
	// The type of datum that this is listed for, if it's different from the target types.
	var/listed_type = null

	// The href key which uses this. Its value is a reference to the target.
	var/href_key = null
	// The admin rights needed to use this. Having any one of them is enough.
	var/required_rights = 0
	// The types of datum that this can be used on.
	var/list/target_types = list(/mob)
	// Whether the window is shown again afterwards.
	var/refreshes = FALSE

// Called when the link or dropdown option is pressed.
/decl/vv_action/proc/handle(client/user, list/href_list)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(!check_rights(required_rights))
		return

	var/datum/target = locate(href_list[href_key])
	if(!is_type_in_list(target, target_types))
		to_chat(user, "This can only be used on instances of type [english_list(target_types, and_text = " or ")].")
		return

	if(execute(user, target, href_list) && refreshes)
		user.debug_variables(target)

// Does whatever the action is for. Returns TRUE if it was done.
/decl/vv_action/proc/execute(client/user, datum/target, list/href_list)
	return FALSE

// Returns the HTML for this action's option in a datum's dropdown menu, or null if it isn't listed for it.
/decl/vv_action/proc/get_option(datum/target)
	if(!(isnotnull(listed_type) ? istype(target, listed_type) : is_type_in_list(target, target_types)))
		return null
	return "<option value='?_src_=vars;[href_key]=\ref[target]'>[name]</option>"

// Returns the HTML for a datum's dropdown menu.
/proc/get_vv_dropdown(datum/target)
	var/static/list/sections = list(VV_SECTION_GENERAL, VV_SECTION_MOB, VV_SECTION_HUMAN, VV_SECTION_DANGEROUS)

	var/list/options = list()
	for(var/section in sections)
		options[section] = ""
	for_no_type_check(var/decl/vv_action/action, GET_DECL_SUBTYPE_INSTANCES(/decl/vv_action))
		if(isnotnull(action.section))
			options[action.section] += action.get_option(target)

	. = "[options[VV_SECTION_GENERAL]]<option value>---</option>"
	var/list/other_sections = list()
	for(var/section in sections - VV_SECTION_GENERAL)
		if(options[section])
			other_sections.Add(options[section])
	. += jointext(other_sections, "<option value>---</option>")

// Returns a list of every View Variables action, indexed by href key.
/proc/get_vv_actions()
	var/static/list/actions = null
	if(isnull(actions))
		actions = list()
		for_no_type_check(var/decl/vv_action/action, GET_DECL_SUBTYPE_INSTANCES(/decl/vv_action))
			if(isnotnull(action.href_key))
				actions[action.href_key] = action
	return actions