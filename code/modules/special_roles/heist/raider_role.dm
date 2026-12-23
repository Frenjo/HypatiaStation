/decl/special_role/raider
	name = "Vox Raider"

	role_type = SPECIAL_ROLE_VOX_RAIDER
	ban_name = "vox raider"
	role_flag = BE_RAIDER

	report_name = "vox raiders"

	can_give_in_panel = TRUE

	create_order = 7
	create_label = "Make Vox Raiders"
	create_log_name = "vox raiders"
	create_amount = 1
	create_prompt = "Do you wish to be considered for a vox raiding party arriving on the station?"

	roundstart_amount = 6
	roundstart_minimum = 4
	keeps_job = FALSE

	var/list/turf/raider_spawns = list()
	var/list/datum/objective/raider_objectives = null // The raiders all share the same list of these.

	var/list/cortical_stacks = list() // Each raider's cortical stack, for the 'leave nobody behind' objective.

/decl/special_role/raider/on_gain(datum/mind/raider)
	. = ..()
	if(ishuman(raider.current))
		register_cortical_stack(raider.current)

/decl/special_role/raider/on_removal(datum/mind/raider)
	. = ..()
	cortical_stacks.Remove(raider)

/decl/special_role/raider/get_fate(datum/mind/raider)
	if((raider in cortical_stacks) && !is_safe(raider))
		return "left behind"
	return ..()

/decl/special_role/raider/is_alive(datum/mind/raider)
	return ishuman(raider.current) && ..()

// Returns TRUE if the provided raider's cortical stack has made it back to their ship, whether they're alive or not.
/decl/special_role/raider/proc/is_safe(datum/mind/raider)
	return GET_AREA(cortical_stacks[raider]) == locate(/area/shuttle/vox/start)

// Returns TRUE if none of the raiders have been left behind.
/decl/special_role/raider/proc/is_everybody_safe()
	if(!length(cortical_stacks))
		return FALSE

	for_no_type_check(var/datum/mind/raider, cortical_stacks)
		if(!is_safe(raider))
			return FALSE
	return TRUE

// Tracks the cortical stack of the provided raider, replacing any that they had before.
/decl/special_role/raider/proc/register_cortical_stack(mob/living/carbon/human/raider)
	cortical_stacks.Remove(raider.mind)
	var/obj/item/implant/cortical/stack = locate() in raider
	if(isnotnull(stack))
		cortical_stacks[raider.mind] = stack

/decl/special_role/raider/can_start_round()
	if(!length(raider_spawns))
		find_raider_spawns()
	if(length(raider_spawns))
		return TRUE

	message_admins(SPAN_DANGER("A starting location for the vox raiders could not be found, please report this bug!"))
	return FALSE

// Loads the skipjack if it hasn't been already, then finds where the raiders start.
/decl/special_role/raider/proc/find_raider_spawns()
	load_base(/datum/map_template/base/vox_skipjack)
	for_no_type_check(var/obj/effect/landmark/L, GLOBL.landmark_list)
		if(L.name == "voxstart")
			raider_spawns += GET_TURF(L)
			qdel(L)
			continue

/decl/special_role/raider/setup(mob/living/carbon/human/vox)
	. = ..()
	if(!length(raider_spawns))
		find_raider_spawns()

	// Generates objectives for the group, which has to wait until there's a crew to target.
	if(isnull(raider_objectives) && !CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		raider_objectives = forge_vox_objectives()

	var/static/index = 1
	if(index > length(raider_spawns))
		index = 1

	vox.forceMove(raider_spawns[index])
	index++

	var/sounds = rand(2, 8)
	var/i = 0
	var/newname = ""

	while(i <= sounds)
		i++
		newname += pick(list("ti", "hi", "ki", "ya", "ta", "ha", "ka", "ya", "chi", "cha", "kah"))

	vox.real_name = capitalize(newname)
	vox.name = vox.real_name
	vox.mind.name = vox.name
	vox.age = rand(12, 20)
	vox.set_species(/decl/species/vox, TRUE)
	register_cortical_stack(vox)
	vox.languages = list() // Removing language from chargen.
	vox.flavor_text = ""
	vox.add_language(/decl/language/vox)
	vox.h_style = "Short Vox Quills"
	vox.f_style = "Shaved"
	for(var/datum/organ/external/limb in vox.organs)
		limb.status &= ~(ORGAN_DESTROYED | ORGAN_ROBOT)
	strip_equipment(vox)
	equip_vox_raider(vox)
	vox.internal = vox.back
	vox.regenerate_icons()

	if(isnotnull(raider_objectives))
		vox.mind.objectives = raider_objectives
	greet_vox_raider(vox)

/decl/special_role/raider/proc/forge_vox_objectives()
	RETURN_TYPE(/list/datum/objective)

	. = list()

	var/i = 1
	var/max_objectives = pick(2, 2, 2, 2, 3, 3, 3, 4)
	while(i <= max_objectives)
		var/list/goals = list("kidnap", "loot", "salvage")
		var/goal = pick(goals)
		var/datum/objective/heist/O

		if(goal == "kidnap")
			goals -= "kidnap"
			O = new /datum/objective/heist/kidnap()
		else if(goal == "loot")
			O = new /datum/objective/heist/loot()
		else
			O = new /datum/objective/heist/salvage()
		O.choose_target()
		. += O

		i++

	// -All- vox raids have these two objectives. Failing them loses the game.
	. += new /datum/objective/heist/inviolate_crew()
	. += new /datum/objective/heist/inviolate_death()

	for(var/datum/objective/objective in .)
		objective.special_role = type

/decl/special_role/raider/proc/equip_vox_raider(mob/living/carbon/human/raider)
	var/static/vox_tick = 1
	switch(vox_tick)
		if(1) // Vox raider!
			raider.equip_outfit(/decl/hierarchy/outfit/vox/raider)
		if(2) // Vox engineer!
			raider.equip_outfit(/decl/hierarchy/outfit/vox/engineer)
		if(3) // Vox saboteur!
			raider.equip_outfit(/decl/hierarchy/outfit/vox/saboteur)
		if(4) // Vox medic!
			raider.equip_outfit(/decl/hierarchy/outfit/vox/medic)

	var/obj/item/card/id/syndicate/C = new /obj/item/card/id/syndicate(src)
	C.name = "[raider.real_name]'s Legitimate Human ID Card"
	C.icon_state = "id"
	C.access = list(ACCESS_SYNDICATE)
	C.assignment = "Trader"
	C.registered_name = raider.real_name
	C.registered_user = src

	var/obj/item/wallet/W = new /obj/item/wallet(src)
	W.storage.handle_item_insertion(C)
	spawn_money(rand(50, 150) * 10, W)
	raider.equip_to_slot_or_del(W, SLOT_ID_ID_STORE)

	vox_tick++
	if(vox_tick > 4)
		vox_tick = 1

/decl/special_role/raider/proc/greet_vox_raider(mob/living/carbon/human/raider)
	to_chat(raider, SPAN_DANGER("<font size=3>You are a Vox Raider, fresh from the Shoal!</font>"))
	to_chat(raider, SPAN_INFO("The Vox are a race of cunning, sharp-eyed nomadic raiders and traders endemic to Tau Ceti and much of the unexplored galaxy. You and the crew have come to the [GLOBL.current_map.short_name] for plunder, trade or both."))
	to_chat(raider, SPAN_INFO("Vox are cowardly and will flee from larger groups, but corner one or find them en masse and they are vicious."))
	to_chat(raider, SPAN_INFO("Use :V to voxtalk, :H to talk on your encrypted channel, and don't forget to turn on your nitrogen internals!"))
	to_chat(raider, SPAN_WARNING("IF YOU HAVE NOT PLAYED A VOX BEFORE, REVIEW THIS THREAD: http://baystation12.net/forums/viewtopic.php?f=6&t=8657.")) // TODO: Do some research into this, maybe use the wayback machine or just talk to Loaf?
	show_objectives(raider)

/*
 * Round Ending
 */
/decl/special_role/raider/declare_result()
	if(!length(raider_objectives))
		return

	var/win_type = "Major"
	var/win_group = "Crew"
	var/win_msg = ""

	var/success = length(raider_objectives)

	//Decrease success for failed objectives.
	for(var/datum/objective/O in raider_objectives)
		if(!(O.check_completion()))
			success--

	//Set result by objectives.
	if(success == length(raider_objectives))
		win_type = "Major"
		win_group = "Vox"
	else if(success > 2)
		win_type = "Minor"
		win_group = "Vox"
	else
		win_type = "Minor"
		win_group = "Crew"

	//Now we modify that result by the state of the vox crew.
	if(!is_anybody_alive())
		win_type = "Major"
		win_group = "Crew"
		win_msg += "<B>The Vox Raiders have been wiped out!</B>"

	else if(!is_everybody_safe())
		if(win_group == "Crew" && win_type == "Minor")
			win_type = "Major"

		win_group = "Crew"
		win_msg += "<B>The Vox Raiders have left someone behind!</B>"

	else
		if(win_group == "Vox")
			if(win_type == "Minor")

				win_type = "Major"
			win_msg += "<B>The Vox Raiders escaped the station!</B>"
		else
			win_msg += "<B>The Vox Raiders were repelled!</B>"

	to_world("\red <FONT size = 3><B>[win_type] [win_group] victory!</B></FONT>")
	to_world("[win_msg]")
	feedback_set_details("round_end_result","heist - [win_type] [win_group]")

	var/count = 1
	for(var/datum/objective/objective in raider_objectives)
		to_world(get_objective_report(objective, count, objective.check_completion()))
		count++

/*
 * Admin Panel
 */
/decl/special_role/raider/setup_by_admin(mob/living/carbon/human/vox)
	if(!length(raider_spawns))
		find_raider_spawns()
	return length(raider_spawns) && ..()

/*
 * Antagonist Creation
 */
/decl/special_role/raider/create_antagonist(mob/dead/ghost/candidate)
	if(!length(raider_spawns))
		find_raider_spawns()
	if(!length(raider_spawns))
		return FALSE

	var/mob/living/carbon/human/new_vox = create_vox_raider(raider_spawns[1])
	new_vox.key = candidate.key
	to_chat(new_vox, SPAN_INFO("You are a Vox Primalis, fresh out of the Shoal. Your ship has arrived at the Tau Ceti system hosting the NSV Exodus... or was it the Luna? NSS? Utopia? Nobody is really sure, but everyone is raring to start pillaging!"))
	to_chat(new_vox, "Your current goal is: [SPAN_DANGER("Disregard shinies, acquire hardware.")]")
	to_chat(new_vox, SPAN_WARNING("Don't forget to turn on your nitrogen internals!"))
	return TRUE

/decl/special_role/raider/proc/create_vox_raider(turf/spawn_turf)
	var/mob/living/carbon/human/new_vox = new /mob/living/carbon/human(spawn_turf, /decl/species/vox)

	new_vox.gender = pick(MALE, FEMALE)
	new_vox.h_style = "Short Vox Quills"
	new_vox.regenerate_icons()

	var/sounds = rand(2, 10)
	var/i = 0
	var/newname = ""

	while(i <= sounds)
		i++
		newname += pick(list("ti","hi","ki","ya","ta","ha","ka","ya","chi","cha","kah"))

	new_vox.real_name = capitalize(newname)
	new_vox.name = new_vox.real_name
	new_vox.age = rand(12, 20)

	new_vox.dna.ready_dna(new_vox) // Creates DNA.
	new_vox.mind_initialize()
	add_antagonist(new_vox.mind)
	new_vox.mutations |= MUTATION_NO_CLONE //Stops the station crew from messing around with their DNA.

	strip_equipment(new_vox) // New vox come with a nitrogen tank in their hand.
	equip_vox_raider(new_vox)
	new_vox.internal = new_vox.back

	return new_vox