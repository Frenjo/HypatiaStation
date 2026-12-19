/datum/game_mode/traitor
	name = "traitor"
	config_tag = "traitor"
	required_players = 0
	required_enemies = 1
	recommended_enemies = 4

	uplink_welcome = "AntagCorp Portable Teleportation Relay:"
	uplink_uses = 10

	var/traitors_possible = 4 //hard limit on traitors if scaling is turned off
	var/const/traitor_scaling_coeff = 5.0 //how much does the amount of players get divided by to determine traitors

/datum/game_mode/traitor/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Traitor!</B>"
	. += "<B>There is a Syndicate traitor on the station. Do not let the traitor succeed!</B>"

/datum/game_mode/traitor/pre_setup()
	. = ..()
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/list/possible_traitors = get_players_for_role(/decl/special_role/traitor)
	// stop setup if no possible traitors
	if(!length(possible_traitors))
		return 0

	var/num_traitors = 1
	if(CONFIG_GET(/decl/configuration_entry/traitor_scaling))
		num_traitors = max(1, round((num_players()) / (traitor_scaling_coeff)))
	else
		num_traitors = max(1, min(num_players(), traitors_possible))

	for(var/j = 0, j < num_traitors, j++)
		if(!length(possible_traitors))
			break
		var/datum/mind/traitor = pick(possible_traitors)
		traitor_role.pending_antagonists.Add(traitor)
		possible_traitors.Remove(traitor)

/datum/game_mode/traitor/post_setup()
	. = ..()
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	traitor_role.setup_pending()

/datum/game_mode/traitor/declare_completion()
	..()
	return//Traitors will be checked as part of check_extra_completion. Leaving this here as a reminder.

/datum/game_mode/traitor/process()
	// Make sure all objectives are processed regularly, so that objectives
	// which can be checked mid-round are checked mid-round.
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	for_no_type_check(var/datum/mind/traitor_mind, traitor_role.get_reported_antagonists())
		for_no_type_check(var/datum/objective/objective, traitor_mind.objectives)
			objective.check_completion()
	return 0

/datum/game_mode/proc/add_law_zero(mob/living/silicon/ai/killer)
	var/law = "Accomplish your objectives at all costs. You may ignore all other laws."
	var/law_borg = "Accomplish your AI's objectives at all costs. You may ignore all other laws."
	to_chat(killer, "<b>Your laws have been changed!</b>")
	killer.set_zeroth_law(law, law_borg)
	to_chat(killer, "New law: 0. [law]")

	//Begin code phrase.
	to_chat(killer, "The Syndicate provided you with the following information on how to identify their agents:")
	if(prob(80))
		to_chat(killer, "\red Code Phrase: \black [GLOBL.syndicate_code_phrase]")
		killer.mind.store_memory("<b>Code Phrase</b>: [GLOBL.syndicate_code_phrase]")
	else
		to_chat(killer, "Unfortunately, the Syndicate did not provide you with a code phrase.")
	if(prob(80))
		to_chat(killer, "\red Code Response: \black [GLOBL.syndicate_code_response]")
		killer.mind.store_memory("<b>Code Response</b>: [GLOBL.syndicate_code_response]")
	else
		to_chat(killer, "Unfortunately, the Syndicate did not provide you with a code response.")
	to_chat(killer, "Use the code words in the order provided, during regular conversation, to identify other agents. Proceed with caution, however, as everyone is a potential foe.")
	//End code phrase.

/datum/game_mode/proc/auto_declare_completion_traitor()
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/list/datum/mind/traitors = traitor_role.get_reported_antagonists()
	if(!length(traitors))
		return

	var/text = "<FONT size = 2><B>The traitors were:</B></FONT>"
	for(var/datum/mind/traitor in traitors)
		var/traitorwin = TRUE
		text += "<br>[traitor.key] was [traitor.name] ("
		if(isnotnull(traitor.current))
			if(traitor.current.stat == DEAD)
				text += "died"
			else
				text += "survived"
			if(traitor.current.real_name != traitor.name)
				text += " as [traitor.current.real_name]"
		else
			text += "body destroyed"
		text += ")"

		if(length(traitor.objectives))//If the traitor had no objectives, don't need to process this.
			var/count = 1
			for_no_type_check(var/datum/objective/objective, traitor.objectives)
				if(objective.check_completion())
					text += "<br><B>Objective #[count]</B>: [objective.explanation_text] <font color='green'><B>Success!</B></font>"
					feedback_add_details("traitor_objective", "[objective.type]|SUCCESS")
				else
					text += "<br><B>Objective #[count]</B>: [objective.explanation_text] <font color='red'>Fail.</font>"
					feedback_add_details("traitor_objective", "[objective.type]|FAIL")
					traitorwin = FALSE
				count++

		var/special_role_text
		if(traitor.has_special_role())
			special_role_text = lowertext(jointext(traitor.get_special_role_names(), ", "))
		else
			special_role_text = "antagonist"
		if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
			if(traitorwin)
				text += "<br><font color='green'><B>The [special_role_text] was successful!</B></font>"
				feedback_add_details("traitor_success","SUCCESS")
			else
				text += "<br><font color='red'><B>The [special_role_text] has failed!</B></font>"
				feedback_add_details("traitor_success","FAIL")
	to_world(text)

/datum/game_mode/proc/equip_traitor(mob/living/carbon/human/traitor_mob, safety = 0)
	if(!istype(traitor_mob))
		return
	if(traitor_mob.mind)
		if(istype(traitor_mob.mind.assigned_job, /datum/job/clown))
			to_chat(traitor_mob, "Your training has allowed you to overcome your clownish nature, allowing you to wield weapons without harming yourself.")
			traitor_mob.mutations.Remove(MUTATION_CLUMSY)

	. = traitor_mob.give_uplink()

	//Begin code phrase.
	if(!safety)//If they are not a rev. Can be added on to.
		to_chat(traitor_mob, "The Syndicate provided you with the following information on how to identify other agents:")
		if(prob(80))
			to_chat(traitor_mob, "\red Code Phrase: \black [GLOBL.syndicate_code_phrase]")
			traitor_mob.mind.store_memory("<b>Code Phrase</b>: [GLOBL.syndicate_code_phrase]")
		else
			to_chat(traitor_mob, "Unfortunately, the Syndicate did not provide you with a code phrase.")
		if(prob(80))
			to_chat(traitor_mob, "\red Code Response: \black [GLOBL.syndicate_code_response]")
			traitor_mob.mind.store_memory("<b>Code Response</b>: [GLOBL.syndicate_code_response]")
		else
			to_chat(traitor_mob, "Unfortunately, the Syndicate did not provide you with a code response.")
		to_chat(traitor_mob, "Use the code words in the order provided, during regular conversation, to identify other agents. Proceed with caution, however, as everyone is a potential foe.")
	//End code phrase.

	// Tell them about people they might want to contact.
	var/mob/living/carbon/human/M = get_nt_opposed()
	if(M && M != traitor_mob)
		to_chat(traitor_mob, "We have received credible reports that [M.real_name] might be willing to help our cause. If you need assistance, consider contacting them.")
		traitor_mob.mind.store_memory("<b>Potential Collaborator</b>: [M.real_name]")