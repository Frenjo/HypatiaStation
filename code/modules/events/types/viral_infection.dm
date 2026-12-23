/decl/random_event/viral_infection
	event_type = /datum/round_event/viral_infection
	base_weight = 25
	role_weights = list(EVENT_ROLE_MEDICAL = 20)

// The base weight is only used when there's nobody in medical.
/decl/random_event/viral_infection/get_weight(list/active_roles)
	. = ..()
	if(active_roles[EVENT_ROLE_MEDICAL])
		. -= base_weight

/datum/round_event/viral_infection
	var/severity = 1

/datum/round_event/viral_infection/setup()
	announce_when = rand(0, 3000)
	end_when = announce_when + 1
	severity = rand(1, 3)

/datum/round_event/viral_infection/announce()
	priority_announce(
		"Confirmed outbreak of level five biohazard aboard [station_name()]. All personnel must contain the outbreak.",
		"Biohazard Alert", 'sound/AI/outbreak5.ogg'
	)

/datum/round_event/viral_infection/start()
	var/list/mob/living/carbon/human/candidates = list()	//list of candidate keys
	for(var/mob/living/carbon/human/G in GLOBL.player_list)
		if(G.is_lesser_form())
			continue
		if(isnotnull(G.client) && G.stat != DEAD)
			candidates.Add(G)
	if(!length(candidates))
		return
	candidates = shuffle(candidates)//Incorporating Donkie's list shuffle

	while(severity > 0 && length(candidates))
		infect_mob_random_lesser(candidates[1])
		candidates.Remove(candidates[1])
		severity--