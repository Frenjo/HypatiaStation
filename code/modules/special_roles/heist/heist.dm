/*
VOX HEIST ROUNDTYPE
*/
/datum/game_mode/
	var/list/datum/mind/raiders = list() // Antags.

/datum/game_mode/heist
	name = "heist"
	config_tag = "heist"
	required_players = 15
	required_players_secret = 25
	required_enemies = 4
	recommended_enemies = 6

	var/list/datum/mind/possible_raiders = list()

	var/list/raid_objectives = list()	//Raid objectives.
	var/list/obj/item/implant/cortical/cortical_stacks = list()	//Stacks for 'leave nobody behind' objective.

/datum/game_mode/heist/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Heist!</B>"
	. += "<B>An unidentified bluespace signature has slipped past the Icarus and is approaching [station_name()]!</B>"
	. += "Whoever they are, they're likely up to no good. Protect the crew and station resources against this dastardly threat!"
	. += "<B>Raiders:</B> Loot [station_name()] for anything and everything you need."
	. += "<B>Personnel:</B> Repel the raiders and their low, low prices and/or crossbows."

/datum/game_mode/heist/pre_setup()
	. = ..()
	var/list/candidates = get_players_for_role(/decl/special_role/raider)
	var/raider_num = 0

	// Check that we have enough vox.
	if(length(candidates) < required_enemies)
		return 0
	else if(length(candidates) < recommended_enemies)
		raider_num = length(candidates)
	else
		raider_num = recommended_enemies

	// Grab candidates randomly until we have enough.
	while(raider_num > 0)
		var/datum/mind/new_raider = pick(candidates)
		possible_raiders.Add(new_raider)
		new_raider.assigned_job = null // They're not part of the crew.
		candidates.Remove(new_raider)
		raider_num--

/datum/game_mode/heist/post_setup()
	. = ..()
	var/decl/special_role/raider/raider_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	for_no_type_check(var/datum/mind/raider, possible_raiders)
		raider_role.setup(raider.current)
	raid_objectives = raider_role.raider_objectives

// Tracks the cortical stack of the provided raider, replacing any that they had before.
/datum/game_mode/heist/proc/register_cortical_stack(mob/living/carbon/human/raider)
	cortical_stacks.Remove(raiders[raider.mind])
	var/obj/item/implant/cortical/stack = locate() in raider
	raiders[raider.mind] = stack
	if(isnotnull(stack))
		cortical_stacks.Add(stack)

/datum/game_mode/heist/proc/is_raider_crew_safe()
	if(!length(cortical_stacks))
		return 0

	for_no_type_check(var/obj/item/implant/cortical/stack, cortical_stacks)
		if(GET_AREA(stack) != locate(/area/shuttle/vox/start))
			return 0
	return 1

/datum/game_mode/heist/proc/is_raider_crew_alive()
	for_no_type_check(var/datum/mind/raider, raiders)
		if(raider.current)
			if(ishuman(raider.current) && raider.current.stat != DEAD)
				return 1
	return 0

/datum/game_mode/heist/declare_completion()
	//No objectives, go straight to the feedback.
	if(!length(raid_objectives))
		return ..()

	var/win_type = "Major"
	var/win_group = "Crew"
	var/win_msg = ""

	var/success = length(raid_objectives)

	//Decrease success for failed objectives.
	for(var/datum/objective/O in raid_objectives)
		if(!(O.check_completion()))
			success--

	//Set result by objectives.
	if(success == length(raid_objectives))
		win_type = "Major"
		win_group = "Vox"
	else if(success > 2)
		win_type = "Minor"
		win_group = "Vox"
	else
		win_type = "Minor"
		win_group = "Crew"

	//Now we modify that result by the state of the vox crew.
	if(!is_raider_crew_alive())
		win_type = "Major"
		win_group = "Crew"
		win_msg += "<B>The Vox Raiders have been wiped out!</B>"

	else if(!is_raider_crew_safe())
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
	for(var/datum/objective/objective in raid_objectives)
		if(objective.check_completion())
			to_world("<br><B>Objective #[count]</B>: [objective.explanation_text] <font color='green'><B>Success!</B></font>")
			feedback_add_details("traitor_objective","[objective.type]|SUCCESS")
		else
			to_world("<br><B>Objective #[count]</B>: [objective.explanation_text] <font color='red'>Fail.</font>")
			feedback_add_details("traitor_objective","[objective.type]|FAIL")
		count++

	..()

/datum/game_mode/proc/auto_declare_completion_heist()
	if(!length(raiders))
		return

	var/check_return = FALSE
	if(IS_GAME_MODE(/datum/game_mode/heist))
		check_return = TRUE

	var/text = "<FONT size = 2><B>The vox raiders were:</B></FONT>"
	for_no_type_check(var/datum/mind/vox, raiders)
		text += "<br>[vox.key] was [vox.name] ("
		if(check_return)
			var/obj/stack = raiders[vox]
			if(GET_AREA(stack) != locate(/area/shuttle/vox/start))
				text += "left behind)"
				continue
		if(isnotnull(vox.current))
			if(vox.current.stat == DEAD)
				text += "died"
			else
				text += "survived"
			if(vox.current.real_name != vox.name)
				text += " as [vox.current.real_name]"
		else
			text += "body destroyed"
		text += ")"
	to_world(text)

/datum/game_mode/heist/check_finished()
	var/datum/shuttle/multi_shuttle/vox_shuttle = global.PCshuttle.shuttles["Vox Skipjack"]
	if(!is_raider_crew_alive() || vox_shuttle?.returned_home)
		return TRUE
	return ..()