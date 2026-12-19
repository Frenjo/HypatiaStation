
/mob/living/Login()
	. = ..()
	update_action_buttons() // The HUD has just been rebuilt.

	//Mind updates
	mind_initialize()	//updates the mind (or creates and initializes one if one doesn't exist)
	mind.active = TRUE	//indicates that the mind is currently synced with a client

	//Round specific stuff like hud updates
	if(isnotnull(global.PCticker?.mode))
		switch(global.PCticker.mode.type)
			if(/datum/game_mode/revolution)
				var/datum/game_mode/revolution/revolution = global.PCticker.mode
				if(mind.has_special_role(/decl/special_role/revolutionary) || mind.has_special_role(/decl/special_role/revolutionary/head))
					revolution.update_rev_icons_added(mind)
			if(/datum/game_mode/cult)
				var/datum/game_mode/cult/cult = global.PCticker.mode
				if(mind.has_special_role(/decl/special_role/cultist))
					cult.update_cult_icons_added(mind)
			if(/datum/game_mode/nuclear)
				var/datum/game_mode/nuclear/nuclear = global.PCticker.mode
				if(mind.has_special_role(/decl/special_role/operative))
					nuclear.update_all_synd_icons()

//This stuff needs to be merged from cloning.dm but I'm not in the mood to be shouted at for breaking all the things :< ~Carn
	/* clones
	switch(ticker.mode.name)
		if("revolution")
			if(src.occupant.mind in ticker.mode:revolutionaries)
				ticker.mode:update_all_rev_icons() //So the icon actually appears
			if(src.occupant.mind in ticker.mode:head_revolutionaries)
				ticker.mode:update_all_rev_icons()
		if("nuclear emergency")
			if (src.occupant.mind in ticker.mode:syndicates)
				ticker.mode:update_all_synd_icons()
		if("cult")
			if (src.occupant.mind in ticker.mode:cult)
				ticker.mode:add_cultist(src.occupant.mind)
				ticker.mode:update_all_cult_icons() //So the icon actually appears
	*/

	/*	Plantpeople
	switch(ticker.mode.name)
		if ("revolution")
			if (podman.mind in ticker.mode:revolutionaries)
				ticker.mode:add_revolutionary(podman.mind)
				ticker.mode:update_all_rev_icons() //So the icon actually appears
			if (podman.mind in ticker.mode:head_revolutionaries)
				ticker.mode:update_all_rev_icons()
		if ("nuclear emergency")
			if (podman.mind in ticker.mode:syndicates)
				ticker.mode:update_all_synd_icons()
		if ("cult")
			if (podman.mind in ticker.mode:cult)
				ticker.mode:add_cultist(podman.mind)
				ticker.mode:update_all_cult_icons() //So the icon actually appears
		if ("changeling")
			if (podman.mind in ticker.mode:changelings)
				podman.make_changeling()
	*/