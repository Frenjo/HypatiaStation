/decl/special_role
	var/name

	var/role_type
	var/role_flag

	// Jobs that can't be this special role at roundstart.
	var/list/restricted_jobs = list()
	var/list/protected_jobs = list()

/decl/special_role/New()
	. = ..()
	if(CONFIG_GET(/decl/configuration_entry/protect_roles_from_antagonist))
		restricted_jobs |= protected_jobs

// Removes candidates who want to be antagonist but have a job that precludes it.
/decl/special_role/proc/get_candidates(list/datum/mind/candidates)
	RETURN_TYPE(/list/datum/mind)

	. = list()
	for_no_type_check(var/datum/mind/candidate, candidates)
		if(!has_restricted_job(candidate))
			. += candidate

// Returns TRUE if the provided mind has a job that can't be this special role.
/decl/special_role/proc/has_restricted_job(datum/mind/candidate)
	// These are typepaths so the variable can't be typed, as that would filter them all out.
	for(var/job_type in restricted_jobs)
		if(istype(candidate.assigned_job, job_type))
			return TRUE
	return FALSE

// Deletes everything that the provided human is wearing or holding, so their new equipment has somewhere to go.
/decl/special_role/proc/strip_equipment(mob/living/carbon/human/specialist)
	for(var/obj/item/I in specialist)
		if(istype(I, /obj/item/implant))
			continue
		qdel(I)

/decl/special_role/proc/setup(mob/living/specialist)
	SHOULD_CALL_PARENT(TRUE)

	specialist.mind_initialize()
	specialist.mind.assign_special_role(role_type)
	BITSET(specialist.hud_updateflag, SPECIALROLE_HUD)
	return TRUE

/decl/special_role/proc/show_objectives(mob/living/specialist)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		FEEDBACK_ANTAGONIST_GREETING_GUIDE(specialist)
		return

	var/obj_count = 1
	for_no_type_check(var/datum/objective/objective, specialist.mind.objectives)
		to_chat(specialist, "<B>Objective #[obj_count]</B>: [objective.explanation_text]")
		obj_count++