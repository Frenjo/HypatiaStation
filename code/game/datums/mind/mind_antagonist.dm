// Gives this mind the special role with the provided typepath. Returns FALSE if they already had it.
/datum/mind/proc/assign_special_role(role_path)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
	return role.add_antagonist(src)

// Returns TRUE if this mind has the special role with the provided typepath, or any special role at all if there isn't one.
/datum/mind/proc/has_special_role(role_path = null)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(isnull(role_path))
		return !isemptylist(special_roles)
	return (role_path in special_roles)

// Takes the special role with the provided typepath away from this mind. Returns FALSE if they didn't have it.
/datum/mind/proc/remove_special_role(role_path)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
	return role.remove_antagonist(src)

/datum/mind/proc/clear_special_roles()
	SHOULD_NOT_OVERRIDE(TRUE)

	for(var/role_path in special_roles.Copy())
		remove_special_role(role_path)

// Returns the names of all of this mind's special roles.
/datum/mind/proc/get_special_role_names()
	RETURN_TYPE(/list)
	SHOULD_NOT_OVERRIDE(TRUE)

	. = list()
	for(var/role_path in special_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		. += role.role_type

// Returns the name of this mind's first special role, or null if they don't have any.
/datum/mind/proc/get_special_role_name()
	SHOULD_NOT_OVERRIDE(TRUE)

	var/list/role_names = get_special_role_names()
	return length(role_names) ? role_names[1] : null

/datum/mind/proc/find_syndicate_uplink()
	var/list/L = current.get_contents()
	for(var/obj/item/I in L)
		if(I.hidden_uplink)
			return I.hidden_uplink
	return null

/datum/mind/proc/take_uplink()
	var/obj/item/uplink/H = find_syndicate_uplink()
	if(isnotnull(H))
		if(H.memory_text)
			memory = replacetext(memory, "[H.memory_text]<BR>", "")
		qdel(H)

// check whether this mind's mob has been brigged for the given duration
// have to call this periodically for the duration to work properly
/datum/mind/proc/is_brigged(duration)
	var/turf/T = current.loc
	if(!istype(T))
		brigged_since = -1
		return FALSE

	var/is_currently_brigged = FALSE

	if(istype(T.loc, /area/station/security/brig) || istype(T.loc, /area/external/prison))
		is_currently_brigged = TRUE
		for(var/obj/item/card/id/card in current)
			is_currently_brigged = FALSE
			break // if they still have ID they're not brigged
		for(var/obj/item/pda/P in current)
			if(isnotnull(P.id))
				is_currently_brigged = FALSE
				break // if they still have ID they're not brigged

	if(!is_currently_brigged)
		brigged_since = -1
		return FALSE

	if(brigged_since == -1)
		brigged_since = world.time

	return (duration <= world.time - brigged_since)