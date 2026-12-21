/decl/special_role/cultist
	name = "Cultist"

	role_type = SPECIAL_ROLE_CULTIST
	ban_name = "cultist"
	role_flag = BE_CULTIST

	restricted_jobs = list(
		/datum/job/chaplain, /datum/job/ai, /datum/job/robot,
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/hos, /datum/job/captain
	)

	report_name = "cultists"
	report_game_mode = /datum/game_mode/cult

	antag_hud_icon_state = "hudcultist"
	ninja_hud_icon_state = "hudcultist"

	team_icon_state = "cult"
	team_roles = list(/decl/special_role/cultist)

	panel_order = 3
	can_give_in_panel = TRUE
	loyalty_implant_text = "The nanobots in the loyalty implant remove all thoughts about being in a cult. Have a productive day!"

	create_order = 4
	create_label = "Make Cult"
	create_log_name = "cultists"
	create_amount = 4

	roundstart_amount = 4

	// The words which spell out the most important runes. Each of the first few cultists learns a different one.
	var/list/starting_words = list("blood", "join", "self", "hell")

	var/list/cult_objectives = null // Which objectives the cult has, or null until there's a cult to need them.
	var/acolytes_needed = 5 // How many cultists have to escape for the survive objective.
	var/acolytes_escaped = 0
	var/narsie_summoned = FALSE
	var/datum/mind/sacrifice_target = null
	var/list/datum/mind/sacrificed = list()

// The cult's objectives need to wait until everybody has joined.
/decl/special_role/cultist/setup_pending()
	. = ..()
	forge_cult_objectives()
	for_no_type_check(var/datum/mind/cultist, current_antagonists)
		equip_cultist(cultist.current)
		grant_runeword(cultist.current)
		to_chat(cultist.current, SPAN_INFO("You are a member of the cult!"))
		if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
			memoize_cult_objectives(cultist)
		else
			FEEDBACK_ANTAGONIST_GREETING_GUIDE(cultist.current)

/decl/special_role/cultist/on_removal(datum/mind/cultist)
	. = ..()
	cultist.memory = ""

// Returns TRUE if the provided mind is able to join the cult.
/decl/special_role/cultist/proc/can_convert(datum/mind/convert)
	if(!istype(convert))
		return FALSE
	if(ishuman(convert.current) && (convert.assigned_job?.type in list(/datum/job/captain, /datum/job/chaplain)))
		return FALSE
	for(var/obj/item/implant/loyalty/implant in convert.current)
		if(implant.imp_in == convert.current) // Checks that the implant is actually inside of them.
			return FALSE
	return TRUE

// Brings the provided mind into the cult. Returns FALSE if they can't join it.
/decl/special_role/cultist/proc/convert(datum/mind/convert)
	if(!can_convert(convert) || !add_antagonist(convert))
		return FALSE

	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		memoize_cult_objectives(convert)
	return TRUE

// Returns the provided mind to their old faith. This can be called on anybody.
/decl/special_role/cultist/proc/deconvert(datum/mind/cultist)
	if(!remove_antagonist(cultist))
		return

	to_chat(cultist.current, SPAN_DANGER("<FONT size = 3>An unfamiliar white light flashes through your mind, cleansing the taint of the dark-one and the memories of your time as his servant with it.</FONT>"))
	cultist.current.visible_message("<FONT size = 3>[cultist.current] looks like they just reverted to their old faith!</FONT>")

/decl/special_role/cultist/proc/equip_cultist(mob/living/carbon/human/cultist)
	if(!istype(cultist))
		return FALSE

	if(istype(cultist.mind?.assigned_job, /datum/job/clown))
		to_chat(cultist, "Your training has allowed you to overcome your clownish nature, allowing you to wield weapons without harming yourself.")
		cultist.mutations.Remove(MUTATION_CLUMSY)

	var/obj/item/paper/talisman/supply/talisman = new /obj/item/paper/talisman/supply(cultist)
	var/list/slots = list(
		"backpack" = SLOT_ID_IN_BACKPACK,
		"left pocket" = SLOT_ID_L_POCKET,
		"right pocket" = SLOT_ID_R_POCKET,
		"left hand" = SLOT_ID_L_HAND,
		"right hand" = SLOT_ID_R_HAND,
	)
	var/where = cultist.equip_in_one_of_slots(talisman, slots)
	if(!where)
		to_chat(cultist, "Unfortunately, you weren't able to get a talisman. This is very bad and you should adminhelp immediately.")
		return FALSE

	to_chat(cultist, "You have a talisman in your [where], one that will help you start the cult on this station. Use it well and remember - there are others.")
	cultist.update_icons()
	return TRUE

// Teaches the provided cultist what a random rune word means.
/decl/special_role/cultist/proc/grant_runeword(mob/living/carbon/human/cultist)
	if(!cultwords["travel"])
		runerandom()

	var/word = length(starting_words) ? pick_n_take(starting_words) : pick(engwords)
	var/meaning = "[cultwords[word]] is [word]..."
	to_chat(cultist, SPAN_WARNING("You remember one thing from the dark teachings of your master... [meaning]"))
	cultist.mind.store_memory("<B>You remember that</B> [meaning]", 0, 0)

/*
 * Cult Objectives
 *
 * The whole cult shares these.
 */

// Decides what the cult has to do, if that hasn't happened already.
/decl/special_role/cultist/proc/forge_cult_objectives()
	if(isnotnull(cult_objectives) || CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return

	if(!IS_GAME_MODE(/datum/game_mode/cult)) // A cult that wasn't planned just gets the main one.
		cult_objectives = list("eldergod")
		return

	cult_objectives = list(pick("survive", "eldergod"), "sacrifice")
	sacrifice_target = find_sacrifice_target()

// Returns somebody who can't be converted, or anybody outside of the cult if there's nobody like that.
/decl/special_role/cultist/proc/find_sacrifice_target()
	var/list/datum/mind/possible_targets = list()
	for(var/mob/living/carbon/human/player in GLOBL.mob_list)
		if(isnotnull(player.mind) && !can_convert(player.mind))
			possible_targets += player.mind

	if(!length(possible_targets))
		for(var/mob/living/carbon/human/player in GLOBL.player_list)
			if(isnotnull(player.mind) && !iscultist(player))
				possible_targets += player.mind

	return length(possible_targets) ? pick(possible_targets) : null

// Returns TRUE if the provided mind is who the cult has to sacrifice.
/decl/special_role/cultist/proc/is_sacrifice_target(datum/mind/victim)
	return isnotnull(victim) && victim == sacrifice_target

// Tells the provided cultist what the cult has to do.
/decl/special_role/cultist/proc/memoize_cult_objectives(datum/mind/cultist)
	forge_cult_objectives()

	for(var/obj_count in 1 to length(cult_objectives))
		var/explanation
		switch(cult_objectives[obj_count])
			if("survive")
				explanation = "Our knowledge must live on. Make sure at least [acolytes_needed] acolytes escape on the shuttle to spread their work on an another station."
			if("sacrifice")
				if(isnotnull(sacrifice_target))
					explanation = "Sacrifice [sacrifice_target.name], the [sacrifice_target.assigned_job.title]. You will need the sacrifice rune (Hell blood join) and three acolytes to do so."
				else
					explanation = "Free objective."
			if("eldergod")
				explanation = "Summon Nar-Sie via the use of the appropriate rune (Hell join self). It will only work if nine cultists stand on and around it."
		to_chat(cultist.current, "<B>Objective #[obj_count]</B>: [explanation]")
		cultist.memory += "<B>Objective #[obj_count]</B>: [explanation]<BR>"

	to_chat(cultist.current, "The convert rune is join blood self")
	cultist.memory += "The convert rune is join blood self<BR>"

// Returns TRUE if the cult has done the provided objective.
/decl/special_role/cultist/proc/check_cult_objective(cult_objective)
	switch(cult_objective)
		if("survive")
			acolytes_escaped = 0
			for_no_type_check(var/datum/mind/cultist, current_antagonists)
				if(isnull(cultist.current) || cultist.current.stat == DEAD)
					continue
				var/area/cultist_area = GET_AREA(cultist.current)
				if(HAS_AREA_FLAGS(cultist_area, AREA_FLAG_IS_CENTCOM))
					acolytes_escaped++
			return acolytes_escaped >= acolytes_needed
		if("sacrifice")
			return isnull(sacrifice_target) || (sacrifice_target in sacrificed)
		if("eldergod")
			return narsie_summoned

// Returns TRUE if the cult has done all of its objectives.
/decl/special_role/cultist/proc/has_won()
	. = TRUE
	for(var/cult_objective in cult_objectives)
		if(!check_cult_objective(cult_objective))
			. = FALSE

/decl/special_role/cultist/declare_result()
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return

	if(has_won())
		feedback_set_details("round_end_result", "win - cult win")
		feedback_set("round_end_result", acolytes_escaped)
		to_world(SPAN_DANGER("<FONT size = 3>The cult wins! It has succeeded in serving its dark masters!"))
	else
		feedback_set_details("round_end_result", "loss - staff stopped the cult")
		feedback_set("round_end_result", acolytes_escaped)
		to_world(SPAN_DANGER("<FONT size = 3>The staff managed to stop the cult!</FONT>"))

	to_world(get_cult_objectives_report())

// Returns the list of the cult's objectives and how each of them went.
/decl/special_role/cultist/proc/get_cult_objectives_report()
	. = "<b>Cultists escaped:</b> [acolytes_escaped]"
	if(!length(cult_objectives))
		return

	. += "<br><b>The cultists' objectives were:</b>"
	for(var/obj_count in 1 to length(cult_objectives))
		var/cult_objective = cult_objectives[obj_count]
		var/completed = check_cult_objective(cult_objective)
		var/result = completed ? "SUCCESS" : "FAIL"
		var/failure_text = "Fail."
		var/explanation
		switch(cult_objective)
			if("survive")
				explanation = "Make sure at least [acolytes_needed] acolytes escape on the shuttle."
				feedback_add_details("cult_objective", "cult_survive|[result]|[acolytes_needed]")
			if("sacrifice")
				if(isnull(sacrifice_target))
					explanation = "Free objective."
				else
					explanation = "Sacrifice [sacrifice_target.name], the [sacrifice_target.assigned_job.title]."
					if(!completed && isnull(sacrifice_target.current))
						failure_text = "Fail (Gibbed)."
						result = "FAIL|GIBBED"
				feedback_add_details("cult_objective", "cult_sacrifice|[result]")
			if("eldergod")
				explanation = "Summon Nar-Sie."
				feedback_add_details("cult_objective", "cult_narsie|[result]")
		. += "<br><B>Objective #[obj_count]</B>: [explanation] [completed ? "<font color='green'><B>Success!</B></font>" : "<font color='red'>[failure_text]</font>"]"

/*
 * Admin Panel
 */
/decl/special_role/cultist/can_give_to(mob/living/carbon/human/body)
	return ..() && !body.is_loyalty_implanted()

/decl/special_role/cultist/get_panel_tools(datum/mind/cultist)
	return list(list(get_panel_button("Give Tome", "tome"), get_panel_button("Give Amulet", "amulet")))

/decl/special_role/cultist/handle_panel_action(datum/mind/cultist, mob/user, action)
	switch(action)
		if("tome")
			if(ishuman(cultist.current) && !give_tome(cultist.current))
				to_chat(user, SPAN_WARNING("Spawning tome failed!"))
		if("amulet")
			if(!equip_cultist(cultist.current))
				to_chat(user, SPAN_WARNING("Spawning amulet failed!"))
		else
			..()

/decl/special_role/cultist/setup_by_admin(mob/living/cultist)
	cultist.mind_initialize()
	if(!add_antagonist(cultist.mind))
		return FALSE

	to_chat(cultist, "<font color=\"purple\"><b><i>You catch a glimpse of the Realm of Nar-Sie, The Geometer of Blood. You now see how flimsy the world is, you see that it should be open to the knowledge of Nar-Sie.</b></i></font>")
	to_chat(cultist, "<font color=\"purple\"><b><i>Assist your new compatriots in their dark dealings. Their goal is yours, and yours is theirs. You serve the Dark One above all else. Bring It back.</b></i></font>")
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		memoize_cult_objectives(cultist.mind)
	else
		FEEDBACK_ANTAGONIST_GREETING_GUIDE(cultist)

	if(ishuman(cultist))
		give_tome(cultist)
	if(!equip_cultist(cultist))
		to_chat(cultist, "Spawning an amulet from your Master failed.")

	grant_runeword(cultist)
	return TRUE

// Gives the provided cultist a tome. Returns FALSE if they don't have anywhere to put it.
/decl/special_role/cultist/proc/give_tome(mob/living/carbon/human/cultist)
	var/list/slots = list(
		"backpack" = SLOT_ID_IN_BACKPACK,
		"left pocket" = SLOT_ID_L_POCKET,
		"right pocket" = SLOT_ID_R_POCKET,
		"left hand" = SLOT_ID_L_HAND,
		"right hand" = SLOT_ID_R_HAND,
	)
	var/where = cultist.equip_in_one_of_slots(new /obj/item/tome(cultist), slots)
	if(isnull(where))
		return FALSE

	to_chat(cultist, "A tome, a message from your new master, appears in your [where].")
	return TRUE