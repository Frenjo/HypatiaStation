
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

	if(has_trait(/decl/trait/ventcrawler))
		var/decl/trait/ventcrawler/ventcrawler = GET_DECL_INSTANCE(/decl/trait/ventcrawler)
		ventcrawler.explain(src)

// Moves a ghost into us, along with their mind. Whoever was here before doesn't leave theirs behind.
/mob/living/proc/take_over_from(mob/dead/ghost/ghost)
	var/ghost_ckey = ghost.ckey // Moving their mind usually moves them too.
	if(isnotnull(ghost.mind)) // This is first so that they already have it when they log in, or they'd be given a new one.
		ghost.mind.transfer_to(src)
	else
		mind?.current = null
		mind = null
	if(ckey != ghost_ckey)
		ckey = ghost_ckey