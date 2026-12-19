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

/decl/special_role/traitor/setup(mob/living/traitor, traitor_type = TRAITOR_NORMAL)
	. = ..()
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		forge_traitor_objectives(traitor, traitor_type)
	finalise_traitor(traitor, traitor_type)
	greet_traitor(traitor, traitor_type)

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
		global.PCticker.mode.add_law_zero(traitor)
		return

	if(traitor_type == TRAITOR_NORMAL)
		global.PCticker.mode.equip_traitor(traitor)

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

/decl/special_role/traitor/proc/greet_traitor(mob/living/traitor, traitor_type)
	switch(traitor_type)
		if(TRAITOR_NORMAL, TRAITOR_HIGHLANDER)
			to_chat(traitor, SPAN_DANGER("<font size=3>You are a traitor.</font>"))
		if(TRAITOR_SURVIVOR)
			to_chat(traitor, SPAN_DANGER("<font size=3>You are a survivor.</font>"))
			to_chat(traitor, SPAN_DANGER("Your own safety matters above all else, trust no one and kill anyone who gets in your way. However, armed as you are, now would be the perfect time to settle that score or grab that pair of yellow gloves you've been eyeing..."))

	show_objectives(traitor)