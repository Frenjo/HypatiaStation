/decl/random_event/organ_failure
	event_type = /datum/round_event/organ_failure
	role_weights = list(EVENT_ROLE_MEDICAL = 50)

/datum/round_event/organ_failure
	var/severity = 1

/datum/round_event/organ_failure/setup()
	announce_when = rand(0, 300)
	end_when = announce_when + 1
	severity = rand(1, 3)

/datum/round_event/organ_failure/announce()
	priority_announce(
		"Confirmed outbreak of level [rand(3, 7)] biohazard aboard [station_name()]. All personnel must contain the outbreak.",
		"Biohazard Alert", 'sound/AI/outbreak5.ogg'
	)

/datum/round_event/organ_failure/start()
	var/list/candidates = list()	//list of candidate keys
	for(var/mob/living/carbon/human/G in GLOBL.player_list)
		if(G.is_lesser_form())
			continue
		if(isnotnull(G.mind) && isnotnull(G.mind.current) && G.mind.current.stat != DEAD && G.health > 70)
			candidates.Add(G)
	if(!length(candidates))
		return
	candidates = shuffle(candidates)//Incorporating Donkie's list shuffle

	while(severity > 0 && length(candidates))
		var/mob/living/carbon/human/C = candidates[1]

		var/acute = prob(15)
		if(prob(75) && length(C.internal_organs))
			//internal organ infection
			var/obj/item/organ/internal/I = pick(C.internal_organs)

			if(acute)
				I.germ_level = max(INFECTION_LEVEL_TWO, I.germ_level)
			else
				I.germ_level = max(rand(INFECTION_LEVEL_ONE,INFECTION_LEVEL_ONE * 2), I.germ_level)
		else
			//external organ infection
			var/obj/item/organ/external/O = pick(C.organs)

			if(acute)
				O.germ_level = max(INFECTION_LEVEL_TWO, O.germ_level)
			else
				O.germ_level = max(rand(INFECTION_LEVEL_ONE,INFECTION_LEVEL_ONE * 2), O.germ_level)

			C.bad_external_organs |= O

		severity--