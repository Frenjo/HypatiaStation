// Special roles which only keep track of who has them for now.
/decl/special_role/alien
	name = "Alien"

	role_type = SPECIAL_ROLE_ALIEN
	ban_name = "alien candidate"

	ninja_hud_icon_state = "hudalien"

	create_order = 10
	create_label = "Make Aliens"
	create_log_name = "aliens"

// The event picks ghosts who have chosen to be aliens by itself, so they aren't asked.
/decl/special_role/alien/is_created_from_ghosts()
	return TRUE

/decl/special_role/alien/create_antagonists()
	if(!length(get_alien_candidates()))
		return FALSE
	new /datum/round_event/alien_infestation(create_amount)
	return TRUE

/decl/special_role/construct
	name = "Construct"

	role_type = SPECIAL_ROLE_CONSTRUCT

	ninja_hud_icon_state = "hudcultist"

/decl/special_role/cortical_borer
	name = "Cortical Borer"

	role_type = SPECIAL_ROLE_CORTICAL_BORER
	ban_name = "cortical borer"

/decl/special_role/death_commando
	name = "Death Commando"

	role_type = SPECIAL_ROLE_DEATH_COMMANDO

	antag_hud_icon_state = "huddeathsquad"
	ninja_hud_icon_state = "huddeathsquad"

/decl/special_role/larva
	name = "Larva"

	role_type = SPECIAL_ROLE_LARVA

	ninja_hud_icon_state = "hudalien"

/decl/special_role/response_team
	name = "Response Team"

	role_type = SPECIAL_ROLE_RESPONSE_TEAM
	ban_name = "Emergency Response Team"

/decl/special_role/wish_granter_avatar
	name = "Avatar of the Wish Granter"

	role_type = SPECIAL_ROLE_WISH_GRANTER_AVATAR