/decl/special_role/changeling
	name = "Changeling"

	role_type = SPECIAL_ROLE_CHANGELING
	role_flag = BE_CHANGELING

	restricted_jobs = list(/datum/job/ai, /datum/job/robot)
	protected_jobs = list(
		/datum/job/officer, /datum/job/warden, /datum/job/detective,
		/datum/job/hos, /datum/job/captain
	)

	report_name = "changelings"
	report_objectives = TRUE
	report_failure_text = "has failed."
	feedback_name = "changeling"

	antag_hud_icon_state = "hudchangeling"
	ninja_hud_icon_state = "hudchangeling"

/decl/special_role/changeling/setup(mob/living/carbon/changeling)
	. = ..()
	grant_changeling_powers(changeling)
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		forge_changeling_objectives(changeling)
	greet_changeling(changeling)

/decl/special_role/changeling/on_removal(datum/mind/changeling)
	. = ..()
	if(isnotnull(changeling.current))
		changeling.current.remove_changeling_powers(changeling.changeling)
		changeling.current.verbs.Remove(/datum/changeling/proc/EvolutionMenu)
	QDEL_NULL(changeling.changeling)

/decl/special_role/changeling/on_body_transfer(datum/mind/changeling, mob/living/old_body, mob/living/new_body)
	. = ..()
	if(isnull(changeling.changeling))
		return

	if(isnotnull(old_body))
		old_body.remove_changeling_powers(changeling.changeling)
		old_body.verbs.Remove(/datum/changeling/proc/EvolutionMenu)
	new_body.make_changeling()

/decl/special_role/changeling/get_report_details(datum/mind/changeling)
	// There's no check for whether this exists because we -want- a runtime to inform us that somebody isn't really a changeling.
	. = "<br><b>Changeling ID:</b> [changeling.changeling.changelingID]."
	. += "<br><b>Genomes Absorbed:</b> [changeling.changeling.absorbedcount]"

/decl/special_role/changeling/can_succeed(datum/mind/changeling)
	return isnotnull(changeling.current)

/decl/special_role/changeling/proc/grant_changeling_powers(mob/living/carbon/changeling)
	if(!istype(changeling))
		return
	changeling.make_changeling()

/decl/special_role/changeling/proc/forge_changeling_objectives(mob/living/carbon/changeling)
	//OBJECTIVES - Always absorb 5 genomes, plus random traitor objectives.
	//If they have two objectives as well as absorb, they must survive rather than escape
	//No escape alone because changelings aren't suited for it and it'd probably just lead to rampant robusting
	//If it seems like they'd be able to do it in play, add a 10% chance to have to escape alone
	var/datum/mind/changeling_mind = changeling.mind

	var/datum/objective/absorb/absorb_objective = add_objective(changeling_mind, /datum/objective/absorb)
	absorb_objective.gen_amount_goal(2, 3)

	add_targeted_objective(changeling_mind, /datum/objective/assassinate)
	add_targeted_objective(changeling_mind, /datum/objective/steal)

	switch(rand(1, 100))
		if(1 to 80)
			add_unique_objective(changeling_mind, /datum/objective/escape)
		else
			add_unique_objective(changeling_mind, /datum/objective/survive)

/decl/special_role/changeling/proc/greet_changeling(mob/living/carbon/changeling)
	to_chat(changeling, SPAN_DANGER("<font size=3>You are a changeling!</font>"))
	to_chat(changeling, SPAN_DANGER("Use say \":g message\" to communicate with your fellow changelings. Remember: you get all of their absorbed DNA if you absorb them."))

	if(istype(changeling.mind.assigned_job, /datum/job/clown))
		to_chat(changeling, "You have evolved beyond your clownish nature, allowing you to wield weapons without harming yourself.")
		changeling.mutations.Remove(MUTATION_CLUMSY)

	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		to_chat(changeling, "<B>You must complete the following tasks:</B>")
		show_objectives(changeling)