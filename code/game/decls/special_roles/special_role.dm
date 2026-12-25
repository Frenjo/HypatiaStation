/decl/special_role
	var/name

	var/role_type // The role's name in text.
	var/role_flag
	var/ban_name = null // What somebody is banned as to keep them out of this role, or null if only a ban from every antagonist does. Existing bans are stored under these, so they can't be changed.

	// What clowns are told when this special role stops them from being clumsy.
	var/clown_text = "Your training has allowed you to overcome your clownish nature, allowing you to wield weapons without harming yourself."

	// Jobs that can't be this special role at roundstart.
	var/list/restricted_jobs = list()
	var/list/protected_jobs = list()
	// Species that can't be chosen for this special role, but admins can still give it to them.
	var/list/restricted_species = list()

	// Everybody who has this special role. Only add_antagonist() and remove_antagonist() should change this.
	var/list/datum/mind/current_antagonists = list()
	// Everybody who has been chosen to get this special role once the round starts.
	var/list/datum/mind/pending_antagonists = list()

/decl/special_role/New()
	. = ..()
	if(CONFIG_GET(/decl/configuration_entry/protect_roles_from_antagonist))
		restricted_jobs |= protected_jobs

/*
 * add_antagonist()
 *
 * Gives this special role to the provided mind.
 * Returns FALSE if they already had it.
 */
/decl/special_role/proc/add_antagonist(datum/mind/antagonist)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(isnull(antagonist) || antagonist.has_special_role(type))
		return FALSE

	antagonist.special_roles.Add(type)
	current_antagonists.Add(antagonist)
	on_gain(antagonist)
	return TRUE

/*
 * remove_antagonist()
 *
 * Takes this special role away from the provided mind.
 * Returns FALSE if they didn't have it.
 */
/decl/special_role/proc/remove_antagonist(datum/mind/antagonist)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(isnull(antagonist) || !antagonist.has_special_role(type))
		return FALSE

	antagonist.special_roles.Remove(type)
	current_antagonists.Remove(antagonist)
	on_removal(antagonist)
	return TRUE

// Called after the provided mind is given this special role.
/decl/special_role/proc/on_gain(datum/mind/antagonist)
	SHOULD_CALL_PARENT(TRUE)

	update_role_hud(antagonist.current)
	update_team_icons()

// Called after this special role is taken away from the provided mind.
/decl/special_role/proc/on_removal(datum/mind/antagonist)
	SHOULD_CALL_PARENT(TRUE)

	remove_objectives(antagonist)
	antagonist.current?.unblock_trait(/decl/trait/clumsy, type)
	update_role_hud(antagonist.current)
	remove_team_icons(antagonist.current?.client)
	update_team_icons()

// Called after somebody with this special role moves to a new body, but before their client follows them.
/decl/special_role/proc/on_body_transfer(datum/mind/antagonist, mob/living/old_body, mob/living/new_body)
	SHOULD_CALL_PARENT(TRUE)

	if(old_body?.is_trait_blocked_by(/decl/trait/clumsy, type))
		old_body.unblock_trait(/decl/trait/clumsy, type)
		new_body.block_trait(/decl/trait/clumsy, type)
	update_role_hud(old_body)
	update_role_hud(new_body)
	update_team_icons()

// Stops the provided body from being clumsy for as long as they have this special role, if they're a clown.
/decl/special_role/proc/overcome_clumsiness(mob/living/body)
	if(!istype(body.mind?.assigned_job, /datum/job/clown))
		return
	if(!body.mind.has_special_role(type)) // Some modes give people another role's equipment, but it'd never be unblocked.
		return

	to_chat(body, clown_text)
	body.block_trait(/decl/trait/clumsy, type)

/decl/special_role/proc/update_role_hud(mob/living/body)
	if(isliving(body)) // Minds can still be in the lobby.
		BITSET(body.hud_updateflag, SPECIALROLE_HUD)

// Called regularly while the round is being played, whether or not anybody has this special role.
/decl/special_role/proc/process_role()
	return

// Returns TRUE if the provided mind's body is still alive and able to act as this special role.
/decl/special_role/proc/is_alive(datum/mind/antagonist)
	return isnotnull(antagonist.current) && antagonist.current.stat != DEAD

// Returns TRUE if at least one person with this special role is still alive.
/decl/special_role/proc/is_anybody_alive()
	for_no_type_check(var/datum/mind/antagonist, current_antagonists)
		if(is_alive(antagonist))
			return TRUE
	return FALSE

// Returns TRUE if the provided mind has this special role, or has been chosen to get it.
/decl/special_role/proc/is_chosen(datum/mind/candidate)
	return (candidate in current_antagonists) || (candidate in pending_antagonists)

// Removes candidates who want to be antagonist but have a job or species that precludes it.
/decl/special_role/proc/get_candidates(list/datum/mind/candidates)
	RETURN_TYPE(/list/datum/mind)

	. = list()
	for_no_type_check(var/datum/mind/candidate, candidates)
		if(!has_restricted_job(candidate) && !has_restricted_species(candidate))
			. += candidate

// Returns TRUE if the provided mind has a job that can't be this special role.
/decl/special_role/proc/has_restricted_job(datum/mind/candidate)
	// These are typepaths so the variable can't be typed, as that would filter them all out.
	for(var/job_type in restricted_jobs)
		if(istype(candidate.assigned_job, job_type))
			return TRUE
	return FALSE

// Returns TRUE if the provided mind's species can't be this special role.
/decl/special_role/proc/has_restricted_species(datum/mind/candidate)
	var/mob/body = candidate.current
	if(ishuman(body))
		var/mob/living/carbon/human/human_body = body
		return human_body.species.type in restricted_species
	return body?.client?.prefs.species in restricted_species // They're still in the lobby, so this is what they'll be.

// Deletes everything that the provided human is wearing or holding, so their new equipment has somewhere to go.
/decl/special_role/proc/strip_equipment(mob/living/carbon/human/specialist)
	for(var/obj/item/I in specialist)
		if(istype(I, /obj/item/implant))
			continue
		qdel(I)

/decl/special_role/proc/setup(mob/living/specialist)
	SHOULD_CALL_PARENT(TRUE)

	specialist.mind_initialize()
	add_antagonist(specialist.mind)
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

// Returns everybody who has the special role with the provided typepath.
/proc/get_antagonists(role_path)
	RETURN_TYPE(/list/datum/mind)

	var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
	return role.current_antagonists