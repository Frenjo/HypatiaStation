/*
 * HUD Icons
 */
/decl/special_role
	var/antag_hud_icon_state = "hudblank" // Shown to ghosts who are using the antagonist HUD.
	var/ninja_hud_icon_state = "hudunknown1" // Shown to ninjas who are using their mask's scanner.

/*
 * Team Icons
 *
 * These are only seen by people on the same team.
 */
/decl/special_role
	var/team_icon_state = null
	var/list/team_roles = null // The typepaths of every special role on the same team, if they can recognise each other.

// Shows everybody on this special role's team who the others are, replacing any icons that they already had.
/decl/special_role/proc/update_team_icons()
	var/list/image/team_icons = get_team_icons()
	for(var/role_path in team_roles)
		for_no_type_check(var/datum/mind/member, get_antagonists(role_path))
			var/client/viewer = member.current?.client
			if(isnull(viewer))
				continue
			remove_team_icons(viewer)
			viewer.images.Add(team_icons)

// Returns an icon for everybody on this special role's team.
/decl/special_role/proc/get_team_icons()
	RETURN_TYPE(/list/image)

	. = list()
	for(var/role_path in team_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		for_no_type_check(var/datum/mind/member, role.current_antagonists)
			if(isnotnull(member.current))
				. += image('icons/mob/mob.dmi', member.current, role.team_icon_state)

// Removes all of this special role's team icons from the provided client.
/decl/special_role/proc/remove_team_icons(client/viewer)
	if(isnull(viewer) || !length(team_roles))
		return

	var/list/icon_states = list()
	for(var/role_path in team_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		icon_states += role.team_icon_state

	var/list/image/old_icons = list()
	for(var/image/team_icon in viewer.images)
		if(team_icon.icon_state in icon_states)
			old_icons += team_icon
	viewer.images.Remove(old_icons)