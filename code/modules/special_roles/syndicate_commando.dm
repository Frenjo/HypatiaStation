/decl/special_role/syndicate_commando
	name = "Syndicate Commando"

	role_type = SPECIAL_ROLE_SYNDICATE_COMMANDO
	ban_name = "syndicate commando"

	create_order = 11
	create_label = "Make Deathsquad (Syndicate)"
	create_log_name = "a death squad"
	create_amount = 6
	create_prompt = "Do you wish to be considered for an elite Syndicate strike team being sent in?"

/decl/special_role/syndicate_commando/create_antagonists()
	. = FALSE
	if(GLOBL.sent_syndicate_strike_team)
		return

	var/list/mob/dead/ghost/candidates = get_creation_candidates()
	if(!length(candidates))
		return

	load_base(/datum/map_template/base/syndicate_mothership)
	var/mission = prob(10) ? "Save Runtime and any other cute things on the station." : "Purify the station."
	for_no_type_check(var/obj/effect/landmark/L, GLOBL.landmark_list.Copy())
		if(L.name == "Syndicate-Commando")
			if(!length(candidates))
				continue
			var/mob/dead/ghost/candidate = pick_n_take(candidates)
			var/is_leader = !. // The first one that's spawned is in charge.
			var/mob/living/carbon/human/commando = create_commando(L.loc, is_leader)
			commando.key = candidate.key
			commando.internal = commando.suit_store
			commando.update_internals_icon()

			to_chat(commando, SPAN_INFO("You are an Elite Syndicate [is_leader ? "<B>LEADER</B>" : "commando"] in the service of the Syndicate."))
			to_chat(commando, "Your current mission is: [SPAN_DANGER(mission)]")
			. = TRUE
		else if(L.name == "Syndicate-Commando-Bomb")
			new /obj/effect/spawner/newbomb/timer/syndicate(L.loc)
			qdel(L)

	if(.)
		GLOBL.sent_syndicate_strike_team = TRUE

/decl/special_role/syndicate_commando/proc/create_commando(turf/spawn_turf, is_leader = FALSE)
	RETURN_TYPE(/mob/living/carbon/human)

	var/mob/living/carbon/human/commando = new /mob/living/carbon/human(spawn_turf)
	var/leader_rank = pick("Lieutenant", "Captain", "Major")
	var/standard_rank = pick("Corporal", "Sergeant", "Staff Sergeant", "Sergeant 1st Class", "Master Sergeant", "Sergeant Major")
	var/surname = pick(GLOBL.last_names)

	commando.gender = pick(MALE, FEMALE)

	var/datum/preferences/appearance = new /datum/preferences() // Randomizes appearance for the commando.
	appearance.randomize_appearance_for(commando)

	commando.real_name = "[is_leader ? leader_rank : standard_rank] [surname]"
	commando.name = commando.real_name
	commando.age = is_leader ? rand(35, 45) : rand(23, 35)

	commando.dna.ready_dna(commando) // Creates DNA.

	// Creates mind stuff.
	commando.mind_initialize()
	add_antagonist(commando.mind)
	commando.equip_outfit(is_leader ? /decl/hierarchy/outfit/syndicate/commando/leader : /decl/hierarchy/outfit/syndicate/commando/standard)
	return commando