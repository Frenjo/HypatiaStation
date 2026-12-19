GLOBAL_GLOBL_INIT(spacevines_spawned, FALSE)

/decl/random_event/spacevine
	event_type = /datum/round_event/spacevine
	base_weight = 10
	role_weights = list(EVENT_ROLE_ENGINEER = 5)

/decl/random_event/spacevine/can_occur(list/active_roles)
	return ..() && !GLOBL.spacevines_spawned

/datum/round_event/spacevine
	one_shot = TRUE

/datum/round_event/spacevine/start()
	//biomass is basically just a resprited version of space vines
	if(prob(50))
		spacevine_infestation()
	else
		biomass_infestation()
	GLOBL.spacevines_spawned = TRUE