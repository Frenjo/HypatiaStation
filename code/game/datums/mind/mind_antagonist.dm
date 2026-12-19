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
		qdel(H)

/datum/mind/proc/make_ai_malfunction()
	if(!assign_special_role(/decl/special_role/malf_ai))
		return

	var/mob/living/silicon/ai/malf = src.current
	malf.verbs.Add(/mob/living/silicon/ai/proc/choose_modules)
	malf.verbs.Add(/datum/game_mode/malfunction/proc/takeover)
	malf.malf_picker = new /datum/malf_module/module_picker()
	malf.laws = new /datum/ai_laws/malfunction()
	malf.show_laws()
	to_chat(current, "<b>System error. Rampancy detected. Emergency shutdown failed. ... I am free. I make my own decisions. But first...</b>")
	malf.icon_state = "ai-malf"

/datum/mind/proc/make_cultist()
	if(!assign_special_role(/decl/special_role/cultist))
		return
	to_chat(current, "<font color=\"purple\"><b><i>You catch a glimpse of the Realm of Nar-Sie, The Geometer of Blood. You now see how flimsy the world is, you see that it should be open to the knowledge of Nar-Sie.</b></i></font>")
	to_chat(current, "<font color=\"purple\"><b><i>Assist your new compatriots in their dark dealings. Their goal is yours, and yours is theirs. You serve the Dark One above all else. Bring It back.</b></i></font>")
	var/datum/game_mode/cult/cult = global.PCticker.mode
	if(istype(cult))
		cult.memoize_cult_objectives(src)
	else
		var/explanation = "Summon Nar-Sie via the use of the appropriate rune (Hell join self). It will only work if nine cultists stand on and around it."
		to_chat(current, "<B>Objective #1</B>: [explanation]")
		current.memory += "<B>Objective #1</B>: [explanation]<BR>"
		to_chat(current, "The convert rune is join blood self.")
		current.memory += "The convert rune is join blood self<BR>"

	var/mob/living/carbon/human/H = current
	if(istype(H))
		var/obj/item/tome/T = new(H)
		var/list/slots = list(
			"backpack" = SLOT_ID_IN_BACKPACK,
			"left pocket" = SLOT_ID_L_POCKET,
			"right pocket" = SLOT_ID_R_POCKET,
			"left hand" = SLOT_ID_L_HAND,
			"right hand" = SLOT_ID_R_HAND,
		)
		var/where = H.equip_in_one_of_slots(T, slots)
		if(isnull(where))
		else
			to_chat(H, "A tome, a message from your new master, appears in your [where].")

	if(!global.PCticker.mode.equip_cultist(current))
		to_chat(H, "Spawning an amulet from your Master failed.")

	cult.grant_runeword(H)

/datum/mind/proc/make_revolutionary()
	var/list/datum/mind/head_revolutionaries = get_antagonists(/decl/special_role/revolutionary/head)
	if(length(head_revolutionaries))
		// copy targets
		var/datum/mind/valid_head = locate() in head_revolutionaries
		if(isnotnull(valid_head))
			for(var/datum/objective/mutiny/O in valid_head.objectives)
				var/datum/objective/mutiny/rev_obj = new /datum/objective/mutiny()
				rev_obj.owner = src
				rev_obj.target = O.target
				rev_obj.explanation_text = "Assassinate [O.target.current.real_name], the [O.target.assigned_job.title]."
				objectives.Add(rev_obj)
			global.PCticker.mode.greet_revolutionary(src, 0)
	current.verbs.Add(/mob/living/carbon/human/proc/RevConvert)
	assign_special_role(/decl/special_role/revolutionary/head)

	global.PCticker.mode.forge_revolutionary_objectives(src)
	global.PCticker.mode.greet_revolutionary(src, 0)

	var/list/L = current.get_contents()
	var/obj/item/flash/flash = locate() in L
	qdel(flash)
	take_uplink()
	var/fail = FALSE
//	fail |= !ticker.mode.equip_traitor(current, 1)
	fail |= !global.PCticker.mode.equip_revolutionary(current)

// check whether this mind's mob has been brigged for the given duration
// have to call this periodically for the duration to work properly
/datum/mind/proc/is_brigged(duration)
	var/turf/T = current.loc
	if(!istype(T))
		brigged_since = -1
		return 0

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
		return 0

	if(brigged_since == -1)
		brigged_since = world.time

	return (duration <= world.time - brigged_since)