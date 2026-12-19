
/mob/living/Login()
	. = ..()
	update_action_buttons() // The HUD has just been rebuilt.

	//Mind updates
	mind_initialize()	//updates the mind (or creates and initializes one if one doesn't exist)
	mind.active = TRUE	//indicates that the mind is currently synced with a client

	// The client's images have just been cleared, so this shows them who their team are again.
	for(var/role_path in mind.special_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		role.update_team_icons()