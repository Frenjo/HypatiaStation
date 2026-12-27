/datum/action/spell/targeted/turf_teleport
	name = "Turf Teleport"
	desc = "This spell teleports the target to the turf in range."

	var/inner_tele_radius = 1
	var/outer_tele_radius = 2

	var/include_space = FALSE //whether it includes space tiles in possible teleport locations
	var/include_dense = FALSE //whether it includes dense tiles in possible teleport locations

/datum/action/spell/targeted/turf_teleport/cast(list/targets, mob/living/user)
	for(var/mob/living/subject in targets)
		var/list/turf/nearby = RANGE_TURFS(subject, outer_tele_radius) - RANGE_TURFS(subject, inner_tele_radius)
		var/list/turf/suitable = list()
		for_no_type_check(var/turf/T, nearby)
			if(isspace(T) && !include_space)
				continue
			if(T.density && !include_dense)
				continue
			if(T.x > world.maxx - outer_tele_radius || T.x < outer_tele_radius)
				continue	//putting them at the edge is dumb
			if(T.y > world.maxy - outer_tele_radius || T.y < outer_tele_radius)
				continue
			suitable.Add(T)

		subject.forceMove(pick(length(suitable) ? suitable : nearby))