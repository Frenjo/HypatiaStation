/*
 * Objectives
 *
 * Each objective remembers which special role it came from, so that losing the role takes them away again.
 */

// Gives the provided mind an objective, which can either be a typepath or one which already exists.
/decl/special_role/proc/add_objective(datum/mind/antagonist, datum/objective/objective)
	RETURN_TYPE(/datum/objective)

	if(ispath(objective))
		objective = new objective()

	objective.owner = antagonist
	objective.special_role = type
	antagonist.objectives.Add(objective)
	return objective

// Gives the provided mind an objective and picks a random target for it.
/decl/special_role/proc/add_targeted_objective(datum/mind/antagonist, objective_path)
	RETURN_TYPE(/datum/objective)

	var/datum/objective/objective = add_objective(antagonist, objective_path)
	objective.find_target()
	return objective

// Gives the provided mind an objective, unless this special role already gave them one like it.
/decl/special_role/proc/add_unique_objective(datum/mind/antagonist, objective_path)
	for_no_type_check(var/datum/objective/objective, antagonist.objectives)
		if(objective.special_role == type && istype(objective, objective_path))
			return
	add_objective(antagonist, objective_path)

// Takes away every objective that this special role gave the provided mind.
/decl/special_role/proc/remove_objectives(datum/mind/antagonist)
	var/list/datum/objective/remaining = list() // Teams can share the same list, so the old one is left alone.
	for(var/datum/objective/objective in antagonist.objectives)
		if(objective.special_role != type)
			remaining += objective
		else if(objective.owner == antagonist) // Shared objectives don't have an owner.
			qdel(objective)
	antagonist.objectives = remaining