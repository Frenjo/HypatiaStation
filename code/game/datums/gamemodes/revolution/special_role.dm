/decl/special_role/revolutionary
	name = "Revolutionary"

	role_type = SPECIAL_ROLE_REVOLUTIONARY
	role_flag = BE_REV

	restricted_jobs = list(
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/ai, /datum/job/robot, /datum/job/captain,
		/datum/job/hop, /datum/job/hos, /datum/job/chief_engineer,
		/datum/job/rd, /datum/job/cmo
	)

	report_name = "revolutionaries"
	report_game_mode = /datum/game_mode/revolution

	antag_hud_icon_state = "hudrevolutionary"
	ninja_hud_icon_state = "hudrevolutionary"

	team_icon_state = "rev"
	team_roles = list(/decl/special_role/revolutionary, /decl/special_role/revolutionary/head)

	loyalty_implant_text = "The nanobots in the loyalty implant remove all thoughts about being a revolutionary. Get back to work!"

	create_order = 3
	create_label = "Make Revs"
	create_log_name = "revolutionaries"

// The leaders are listed first, and the heads of staff are listed last.
/decl/special_role/revolutionary/declare_report()
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/leaders_text = head_role.get_report()
	var/followers_text = get_report()
	if(isnotnull(leaders_text))
		to_world(leaders_text)
	if(isnotnull(followers_text))
		to_world(followers_text)
	if(isnotnull(leaders_text) || isnotnull(followers_text))
		to_world(get_heads_of_staff_report())

/decl/special_role/revolutionary/get_body_fate(mob/living/body)
	if(body.stat == DEAD)
		return "died"
	return isnotstationlevel(body.z) ? "fled the station" : "survived the revolution"

// Returns the list of every head of staff, with the revolution's targets in red.
/decl/special_role/revolutionary/proc/get_heads_of_staff_report()
	var/list/datum/mind/targets = list()
	for_no_type_check(var/datum/mind/leader, get_antagonists(/decl/special_role/revolutionary/head))
		for(var/datum/objective/mutiny/objective in leader.objectives)
			targets |= objective.target

	. = "<FONT size = 2><B>The heads of staff were:</B></FONT>"
	for(var/datum/mind/head_of_staff in global.PCticker.mode.get_all_heads())
		var/entry = get_report_entry(head_of_staff)
		. += (head_of_staff in targets) ? "<font color='red'>[entry]</font>" : entry

// Returns TRUE if the provided mind is able to join the revolution.
/decl/special_role/revolutionary/proc/can_convert(datum/mind/convert)
	if(!ishuman(convert?.current) || is_implanted(convert.current))
		return FALSE
	// Even the heads of staff can be convinced by a less violent revolution.
	return IS_GAME_MODE(/datum/game_mode/revolution/rp_revolution) || !convert.assigned_job?.head_position

// Returns TRUE if the provided human has an implant which protects them from the revolution.
/decl/special_role/revolutionary/proc/is_implanted(mob/living/carbon/human/convert)
	return convert.is_mindshield_implanted() || convert.is_loyalty_implanted()

// Brings the provided mind into the revolution. Returns FALSE if they can't join it.
/decl/special_role/revolutionary/proc/convert(datum/mind/convert)
	if(!can_convert(convert) || convert.has_special_role(/decl/special_role/revolutionary/head) || !add_antagonist(convert))
		return FALSE

	if(IS_GAME_MODE(/datum/game_mode/revolution/rp_revolution))
		to_chat(convert.current, SPAN_WARNING("<FONT size = 3>You are now a revolutionary! Help your cause. Do not harm your fellow freedom fighters. You can identify your comrades by the red \"R\" icons, and your leaders by the blue \"R\" icons. Help them kill, capture or convert the heads to win the revolution!</FONT>"))
	else
		to_chat(convert.current, SPAN_WARNING("<FONT size = 3> You are now a revolutionary! Help your cause. Do not harm your fellow freedom fighters. You can identify your comrades by the red \"R\" icons, and your leaders by the blue \"R\" icons. Help them kill the heads to win the revolution!</FONT>"))
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		FEEDBACK_ANTAGONIST_GREETING_GUIDE(convert.current)
	return TRUE

// Takes the provided mind out of the revolution. This can be called on anybody, but it doesn't work on the leaders.
/decl/special_role/revolutionary/proc/deconvert(datum/mind/revolutionary, being_borged = FALSE)
	if(!remove_antagonist(revolutionary))
		return

	if(being_borged)
		to_chat(revolutionary.current, SPAN_DANGER("<FONT size = 3>The frame's firmware detects and deletes your neural reprogramming!  You remember nothing from the moment you were flashed until now.</FONT>"))
	else
		to_chat(revolutionary.current, SPAN_DANGER("<FONT size = 3>You have been brainwashed! You are no longer a revolutionary! Your memory is hazy from the time you were a rebel...the only thing you remember is the name of the one who brainwashed you...</FONT>"))

	for(var/mob/living/viewer in view(revolutionary.current))
		if(being_borged)
			to_chat(viewer, "The frame beeps contentedly, purging the hostile memory engram from the MMI before initalizing it.")
		else
			to_chat(viewer, "[revolutionary.current] looks like they just remembered their real allegiance!")

/decl/special_role/revolutionary/head
	name = "Head Revolutionary"

	role_type = SPECIAL_ROLE_HEAD_REVOLUTIONARY

	report_name = "head revolutionaries"

	antag_hud_icon_state = "hudheadrevolutionary"

	team_icon_state = "rev_head"

	panel_key = "revolution"
	panel_title = "revolution"
	panel_order = 1

	create_order = null // The revolutionaries' button already makes leaders.

// The revolutionaries' report already includes this.
/decl/special_role/revolutionary/head/declare_report()
	return

/decl/special_role/revolutionary/head/on_removal(datum/mind/leader)
	. = ..()
	leader.current?.verbs.Remove(/mob/living/carbon/human/proc/RevConvert)

// Gives the provided leader an objective for each living head of staff.
/decl/special_role/revolutionary/head/proc/forge_mutiny_objectives(datum/mind/leader)
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return

	for(var/datum/mind/head_of_staff in global.PCticker.mode.get_living_heads())
		add_mutiny_objective(leader, head_of_staff)

/decl/special_role/revolutionary/head/proc/add_mutiny_objective(datum/mind/leader, datum/mind/head_of_staff)
	var/is_rp_revolution = IS_GAME_MODE(/datum/game_mode/revolution/rp_revolution)
	var/datum/objective/mutiny/objective = add_objective(leader, is_rp_revolution ? /datum/objective/mutiny/rp : /datum/objective/mutiny)
	objective.target = head_of_staff
	objective.explanation_text = "[is_rp_revolution ? "Assassinate, convert or capture" : "Assassinate"] [head_of_staff.name], the [head_of_staff.assigned_job.title]."

/*
 * promote()
 *
 * Makes the provided mind a leader of the revolution.
 */
/decl/special_role/revolutionary/head/proc/promote(datum/mind/revolutionary)
	revolutionary.remove_special_role(/decl/special_role/revolutionary)
	revolutionary.current.verbs.Add(/mob/living/carbon/human/proc/RevConvert)
	add_antagonist(revolutionary)
	forge_mutiny_objectives(revolutionary)

/decl/special_role/revolutionary/head/proc/greet_leader(datum/mind/leader, is_new = TRUE)
	if(is_new)
		to_chat(leader.current, SPAN_INFO("You are a member of the revolutionaries' leadership!"))
	show_objectives(leader.current)
	if(IS_GAME_MODE(/datum/game_mode/revolution/rp_revolution))
		suggest_collaborators(leader)

// Tells the provided leader about people that they might want to contact.
/decl/special_role/revolutionary/head/proc/suggest_collaborators(datum/mind/leader)
	var/mob/leader_body = leader.current
	var/list/mob/already_considered = list(leader_body)
	for(var/i in 1 to 2)
		var/mob/living/carbon/human/collaborator = get_nt_opposed()
		if(isnull(collaborator) || (collaborator in already_considered) || collaborator.mind?.has_special_role(/decl/special_role/revolutionary/head))
			continue
		already_considered += collaborator
		to_chat(leader_body, "We have received credible reports that [collaborator.real_name] might be willing to help our cause. If you need assistance, consider contacting them.")
		leader.store_memory("<b>Potential Collaborator</b>: [collaborator.real_name]")

// Gives the provided leader their gear, and makes clowns not clumsy.
/decl/special_role/revolutionary/head/proc/equip_leader(mob/living/carbon/human/leader)
	if(!istype(leader))
		return FALSE

	if(istype(leader.mind?.assigned_job, /datum/job/clown))
		to_chat(leader, "Your training has allowed you to overcome your clownish nature, allowing you to wield weapons without harming yourself.")
		leader.mutations.Remove(MUTATION_CLUMSY)

	var/obj/item/flash/flash = new /obj/item/flash(leader)
	var/list/slots = list(
		"backpack" = SLOT_ID_IN_BACKPACK,
		"left pocket" = SLOT_ID_L_POCKET,
		"right pocket" = SLOT_ID_R_POCKET,
		"left hand" = SLOT_ID_L_HAND,
		"right hand" = SLOT_ID_R_HAND,
	)
	var/where = leader.equip_in_one_of_slots(flash, slots)
	if(!where)
		to_chat(leader, "The Syndicate were unfortunately unable to get you a flash.")
		return FALSE

	to_chat(leader, "The flash in your [where] will help you to persuade the crew to join your cause.")
	leader.update_icons()
	return TRUE

// Returns TRUE if every leader has dealt with all of the heads of staff.
/decl/special_role/revolutionary/head/proc/has_won()
	// There's nothing to say whether they've won without any objectives.
	if(!length(current_antagonists) || CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return FALSE

	for_no_type_check(var/datum/mind/leader, current_antagonists)
		for(var/datum/objective/objective in leader.objectives)
			// Any objectives from their other special roles aren't the revolution's problem.
			if(isnotnull(objective.special_role) && objective.special_role != type)
				continue
			if(!objective.check_completion())
				return FALSE
	return TRUE

// Returns TRUE if the heads of staff have dealt with every leader.
/decl/special_role/revolutionary/head/proc/has_lost()
	for_no_type_check(var/datum/mind/leader, current_antagonists)
		if(is_still_leading(leader.current))
			return FALSE
	return TRUE

/decl/special_role/revolutionary/head/proc/is_still_leading(mob/living/carbon/leader)
	if(isnull(leader) || leader.stat == DEAD || !isstationlevel(GET_TURF_Z(leader)))
		return FALSE
	if(IS_GAME_MODE(/datum/game_mode/revolution/rp_revolution)) // It's enough to arrest them in a less violent revolution.
		return istype(leader) && isnull(leader.handcuffed)
	return ishuman(leader)

/*
 * Admin Panel
 */
/decl/special_role/revolutionary/is_creation_candidate(mob/living/carbon/human/applicant)
	return ..() && !applicant.mind.has_special_role(/decl/special_role/revolutionary/head)

// Admins always make new leaders, as there might not be a revolution to join yet.
/decl/special_role/revolutionary/setup_by_admin(mob/living/specialist)
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	specialist.mind_initialize()
	var/datum/mind/leader = specialist.mind
	head_role.promote(leader)
	head_role.greet_leader(leader, FALSE)

	qdel(head_role.find_flash(leader))
	leader.take_uplink()
	head_role.equip_leader(specialist)
	return TRUE

/decl/special_role/revolutionary/head/proc/find_flash(datum/mind/leader)
	RETURN_TYPE(/obj/item/flash)

	return locate(/obj/item/flash) in leader.current.get_contents()

/decl/special_role/revolutionary/head/get_panel_content(datum/mind/leader)
	var/mob/living/carbon/human/body = leader.current
	if(ismonkey(body) || body.is_loyalty_implanted())
		return "<b>LOYAL EMPLOYEE</b>|headrev|rev"

	if(leader.has_special_role(type))
		. = "[get_panel_link(leader, "clear", "employee")]|<b>HEADREV</b>|[get_panel_link(leader, "rev", "rev")]"
		. += "<br>Flash: [get_panel_link(leader, "flash", "give")]"

		var/obj/item/flash/flash = find_flash(leader)
		if(isnotnull(flash))
			. += "|[get_panel_link(leader, "takeflash", "take")]"
			if(flash.broken)
				. += "|[get_panel_link(leader, "repairflash", "repair")]"
		. += "."

		. += " [get_panel_link(leader, "reequip", "Reequip")] (gives traitor uplink)."
		if(!length(leader.objectives))
			. += "<br>Objectives are empty! [get_panel_link(leader, "autoobjectives", "Set to kill all heads")]."
	else if(leader.has_special_role(/decl/special_role/revolutionary))
		. = "[get_panel_link(leader, "clear", "employee")]|[get_panel_link(leader, "headrev", "headrev")]|<b>REV</b>"
	else
		. = "<b>EMPLOYEE</b>|[get_panel_link(leader, "headrev", "headrev")]|[get_panel_link(leader, "rev", "rev")]"

/decl/special_role/revolutionary/head/handle_panel_action(datum/mind/leader, mob/user, action)
	var/mob/living/body = leader.current
	var/is_follower = leader.has_special_role(/decl/special_role/revolutionary)
	var/is_leader = leader.has_special_role(type)
	switch(action)
		if("clear")
			if(is_follower)
				to_chat(body, SPAN_DANGER("<font size=3>You have been brainwashed! You are no longer a revolutionary!</font>"))
				leader.remove_special_role(/decl/special_role/revolutionary)
			if(is_leader)
				to_chat(body, SPAN_DANGER("<font size=3>You have been brainwashed! You are no longer a head revolutionary!</font>"))
				remove_antagonist(leader)
			log_admin("[key_name_admin(user)] has de-rev'ed [body].")

		if("rev")
			if(is_leader)
				remove_antagonist(leader)
				to_chat(body, SPAN_DANGER("<font size=3>Revolution has been disappointed of your leader traits! You are a regular revolutionary now!</font>"))
			else if(!is_follower)
				to_chat(body, SPAN_WARNING("<font size=3>You are now a revolutionary! Help your cause. Do not harm your fellow freedom fighters. You can identify your comrades by the red \"R\" icons, and your leaders by the blue \"R\" icons. Help them kill the heads to win the revolution!</font>"))
				FEEDBACK_ANTAGONIST_GREETING_GUIDE(body)
			else
				return
			leader.assign_special_role(/decl/special_role/revolutionary)
			log_admin("[key_name(user)] has rev'ed [body].")

		if("headrev")
			if(is_follower)
				leader.remove_special_role(/decl/special_role/revolutionary)
				to_chat(body, SPAN_DANGER("<font size=3>You have proved your devotion to revoltion! You are a head revolutionary now!</font>"))
				FEEDBACK_ANTAGONIST_GREETING_GUIDE(body)
			else if(!is_leader)
				to_chat(body, SPAN_INFO("You are a member of the revolutionaries' leadership now!"))
			else
				return
			setup_by_admin(body)
			log_admin("[key_name_admin(user)] has head-rev'ed [body].")

		if("autoobjectives")
			forge_mutiny_objectives(leader)
			greet_leader(leader, FALSE)
			to_chat(user, SPAN_INFO("The objectives for revolution have been generated and shown to [leader.key]."))

		if("flash")
			if(!equip_leader(body))
				to_chat(user, SPAN_WARNING("Spawning flash failed!"))

		if("takeflash")
			var/obj/item/flash/flash = find_flash(leader)
			if(isnull(flash))
				to_chat(user, SPAN_WARNING("Deleting flash failed!"))
			qdel(flash)

		if("repairflash")
			var/obj/item/flash/flash = find_flash(leader)
			if(isnull(flash))
				to_chat(user, SPAN_WARNING("Repairing flash failed!"))
			else
				flash.broken = 0

		if("reequip")
			qdel(find_flash(leader))
			leader.take_uplink()
			var/fail = FALSE
			var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			fail |= !traitor_role.equip_traitor(body, TRUE)
			fail |= !equip_leader(body)
			if(fail)
				to_chat(user, SPAN_WARNING("Re-equipping revolutionary goes wrong!"))