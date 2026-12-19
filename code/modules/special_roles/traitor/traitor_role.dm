/decl/special_role/traitor
	name = "Traitor"

	role_type = SPECIAL_ROLE_TRAITOR
	role_flag = BE_TRAITOR

	restricted_jobs = list(/datum/job/robot) // They are part of the AI if he is traitor so are they, they use to get double chances
	protected_jobs = list(
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/hos, /datum/job/captain
	) // AI is currently out of the list as malf does not work for shit.

	report_name = "traitors"
	report_objectives = TRUE
	extra_reported_roles = list(
		/decl/special_role/death_commando,
		/decl/special_role/syndicate_commando,
		/decl/special_role/wish_granter_avatar
	)

	antag_hud_icon_state = "hudsyndicate"
	ninja_hud_icon_state = "hudtraitor"

	panel_key = "traitor"
	panel_title = "traitor"
	panel_order = 6
	loyalty_implant_text = "The nanobots in the loyalty implant remove all thoughts about being a traitor to NanoTrasen. Have a nice day!"

	create_order = 1
	create_label = "Make Traitors"
	create_log_name = "a traitor"

/decl/special_role/traitor/setup(mob/living/traitor, traitor_type = TRAITOR_NORMAL)
	. = ..()
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		forge_traitor_objectives(traitor, traitor_type)
	finalise_traitor(traitor, traitor_type)
	greet_traitor(traitor, traitor_type)

// Objectives which can be completed partway through the round have to be checked regularly.
/decl/special_role/traitor/process_role()
	for_no_type_check(var/datum/mind/traitor, get_reported_antagonists())
		for_no_type_check(var/datum/objective/objective, traitor.objectives)
			objective.check_completion()

/decl/special_role/traitor/on_removal(datum/mind/traitor)
	. = ..()
	if(isAI(traitor.current))
		var/mob/living/silicon/ai/ai = traitor.current
		ai.set_zeroth_law("")
		ai.show_laws()

/decl/special_role/traitor/proc/forge_traitor_objectives(mob/living/traitor, traitor_type)
	var/datum/mind/traitor_mind = traitor.mind
	switch(traitor_type)
		if(TRAITOR_NORMAL)
			if(issilicon(traitor))
				forge_silicon_objectives(traitor_mind)
			else
				forge_normal_objectives(traitor_mind)

		if(TRAITOR_SURVIVOR)
			add_objective(traitor_mind, /datum/objective/survive)

		if(TRAITOR_HIGHLANDER)
			forge_highlander_objectives(traitor_mind)

		if(TRAITOR_BEACON)
			forge_beacon_objectives(traitor_mind)

/decl/special_role/traitor/proc/forge_silicon_objectives(datum/mind/traitor_mind)
	add_targeted_objective(traitor_mind, /datum/objective/assassinate)
	add_objective(traitor_mind, /datum/objective/survive)
	if(prob(10))
		add_objective(traitor_mind, /datum/objective/block)

/decl/special_role/traitor/proc/forge_normal_objectives(datum/mind/traitor_mind)
	switch(rand(1, 100))
		if(1 to 33)
			add_targeted_objective(traitor_mind, /datum/objective/assassinate)
		if(34 to 50)
			add_targeted_objective(traitor_mind, /datum/objective/brig)
		if(51 to 66)
			add_targeted_objective(traitor_mind, /datum/objective/harm)
		else
			add_targeted_objective(traitor_mind, /datum/objective/steal)

	switch(rand(1, 100))
		if(1 to 100)
			add_unique_objective(traitor_mind, /datum/objective/escape)
		else
			add_unique_objective(traitor_mind, /datum/objective/hijack)

/decl/special_role/traitor/proc/forge_highlander_objectives(datum/mind/traitor_mind)
	var/datum/objective/steal/steal_objective = add_objective(traitor_mind, /datum/objective/steal)
	steal_objective.set_target("nuclear authentication disk")
	add_objective(traitor_mind, /datum/objective/hijack)

/decl/special_role/traitor/proc/forge_beacon_objectives(datum/mind/traitor_mind)
	var/objective = "Free Objective"
	switch(rand(1, 100))
		if(1 to 50)
			objective = "Steal [pick("a hand teleporter", "the Captain's antique laser gun", "a jetpack", "the Captain's ID", "the Captain's jumpsuit")]."
		if(51 to 60)
			objective = "Destroy 70% or more of the station's plasma tanks."
		if(61 to 70)
			objective = "Cut power to 80% or more of the station's tiles."
		if(71 to 80)
			objective = "Destroy the AI."
		if(81 to 90)
			objective = "Kill all monkeys aboard the station."
		else
			objective = "Make certain at least 80% of the station evacuates on the shuttle."

	add_objective(traitor_mind, new /datum/objective(objective))
	add_objective(traitor_mind, /datum/objective/escape)

/decl/special_role/traitor/proc/finalise_traitor(mob/living/carbon/human/traitor, traitor_type)
	if(issilicon(traitor))
		add_law_zero(traitor)
		return

	if(traitor_type == TRAITOR_NORMAL)
		equip_traitor(traitor)

	else if(traitor_type == TRAITOR_HIGHLANDER)
		strip_equipment(traitor)
		traitor.equip_outfit(/decl/hierarchy/outfit/highlander)

		var/obj/item/card/id/W = new /obj/item/card/id(traitor)
		W.name = "[traitor.real_name]'s ID Card"
		W.icon_state = "centcom"
		W.access = get_all_station_access()
		W.access += get_all_centcom_access()
		W.assignment = "Highlander"
		W.registered_name = traitor.real_name
		traitor.equip_to_slot_or_del(W, SLOT_ID_ID_STORE)

/decl/special_role/traitor/proc/add_law_zero(mob/living/silicon/ai/killer)
	var/law = "Accomplish your objectives at all costs. You may ignore all other laws."
	var/law_borg = "Accomplish your AI's objectives at all costs. You may ignore all other laws."
	to_chat(killer, "<b>Your laws have been changed!</b>")
	killer.set_zeroth_law(law, law_borg)
	to_chat(killer, "New law: 0. [law]")

	give_code_phrases(killer, "their")

/decl/special_role/traitor/proc/equip_traitor(mob/living/carbon/human/traitor, has_code_phrases = FALSE)
	if(!istype(traitor))
		return
	if(istype(traitor.mind?.assigned_job, /datum/job/clown))
		to_chat(traitor, "Your training has allowed you to overcome your clownish nature, allowing you to wield weapons without harming yourself.")
		traitor.mutations.Remove(MUTATION_CLUMSY)

	. = traitor.give_uplink()

	if(!has_code_phrases)
		give_code_phrases(traitor, "other")

	// Tell them about people they might want to contact.
	var/mob/living/carbon/human/collaborator = get_nt_opposed()
	if(isnotnull(collaborator) && collaborator != traitor)
		to_chat(traitor, "We have received credible reports that [collaborator.real_name] might be willing to help our cause. If you need assistance, consider contacting them.")
		traitor.mind.store_memory("<b>Potential Collaborator</b>: [collaborator.real_name]")

// Tells the provided agent how to recognise the others.
/decl/special_role/traitor/proc/give_code_phrases(mob/living/agent, whose_agents)
	to_chat(agent, "The Syndicate provided you with the following information on how to identify [whose_agents] agents:")
	if(prob(80))
		to_chat(agent, "\red Code Phrase: \black [GLOBL.syndicate_code_phrase]")
		agent.mind.store_memory("<b>Code Phrase</b>: [GLOBL.syndicate_code_phrase]")
	else
		to_chat(agent, "Unfortunately, the Syndicate did not provide you with a code phrase.")
	if(prob(80))
		to_chat(agent, "\red Code Response: \black [GLOBL.syndicate_code_response]")
		agent.mind.store_memory("<b>Code Response</b>: [GLOBL.syndicate_code_response]")
	else
		to_chat(agent, "Unfortunately, the Syndicate did not provide you with a code response.")
	to_chat(agent, "Use the code words in the order provided, during regular conversation, to identify other agents. Proceed with caution, however, as everyone is a potential foe.")

/decl/special_role/traitor/proc/greet_traitor(mob/living/traitor, traitor_type)
	switch(traitor_type)
		if(TRAITOR_NORMAL, TRAITOR_HIGHLANDER)
			to_chat(traitor, SPAN_DANGER("<font size=3>You are a traitor.</font>"))
		if(TRAITOR_SURVIVOR)
			to_chat(traitor, SPAN_DANGER("<font size=3>You are a survivor.</font>"))
			to_chat(traitor, SPAN_DANGER("Your own safety matters above all else, trust no one and kill anyone who gets in your way. However, armed as you are, now would be the perfect time to settle that score or grab that pair of yellow gloves you've been eyeing..."))

	show_objectives(traitor)

/*
 * Admin Panel
 */
/decl/special_role/traitor/has_panel_section(mob/living/body)
	return TRUE

/decl/special_role/traitor/get_panel_content(datum/mind/traitor)
	var/mob/living/carbon/human/body = traitor.current
	if(!istype(body))
		return ""
	if(body.is_loyalty_implanted())
		return "traitor|<b>LOYAL EMPLOYEE</b>"
	if(!traitor.has_special_role(type))
		return "[get_panel_link(traitor, "traitor", "traitor")]|<b>Employee</b>"

	. = "<b>TRAITOR</b>|[get_panel_link(traitor, "clear", "Employee")]"
	if(!length(traitor.objectives))
		. += "<br>Objectives are empty! [get_panel_link(traitor, "autoobjectives", "Randomize")]!"

/decl/special_role/traitor/handle_panel_action(datum/mind/traitor, mob/user, action)
	var/mob/living/body = traitor.current
	switch(action)
		if("clear")
			if(traitor.has_special_role(type))
				to_chat(body, SPAN_DANGER("<font size=3>You have been brainwashed! You are no longer a traitor!</font>"))
				remove_antagonist(traitor)
				log_admin("[key_name_admin(user)] has de-traitor'ed [body].")
		if("traitor")
			if(!traitor.has_special_role(type) && setup_by_admin(body))
				log_admin("[key_name_admin(user)] has traitor'ed [body].")
		if("autoobjectives")
			if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
				forge_traitor_objectives(body)
				to_chat(user, SPAN_INFO("The objectives for traitor [traitor.key] have been generated. You can edit them and anounce manually."))