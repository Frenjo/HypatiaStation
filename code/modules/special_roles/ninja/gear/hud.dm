/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA HUD>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/obj/item/clothing/glasses/hud/ninja
	name = "ninja scanner HUD"
	desc = "Assesses targets."
	body_parts_covered = 0

	/// The icon which is shown over somebody with each special role.
	var/static/alist/role_icon_states = alist(
		/decl/special_role/alien = "hudalien",
		/decl/special_role/changeling = "hudchangeling",
		/decl/special_role/construct = "hudcultist",
		/decl/special_role/cultist = "hudcultist",
		/decl/special_role/death_commando = "huddeathsquad",
		/decl/special_role/revolutionary/head = "hudrevolutionary",
		/decl/special_role/larva = "hudalien",
		/decl/special_role/ninja = "hudninja",
		/decl/special_role/operative = "hudoperative",
		/decl/special_role/revolutionary = "hudrevolutionary",
		/decl/special_role/traitor = "hudtraitor",
		/decl/special_role/wizard = "hudwizard"
	)

/obj/item/clothing/glasses/hud/ninja/process_hud(mob/M)
	if(!can_process_hud(M))
		return

	for(var/mob/living/target in oview(M))
		var/target_icon_state = get_target_icon_state(target)
		if(isnotnull(target_icon_state))
			M.client.images.Add(image('icons/hud/hud.dmi', target, target_icon_state))

// Returns the icon which should be shown over a mob, or null if they aren't of interest.
/obj/item/clothing/glasses/hud/ninja/proc/get_target_icon_state(mob/living/target)
	if(issilicon(target))
		// Silicons are of interest if they have no laws, no inherent laws or a law zero.
		var/mob/living/silicon/silicon_target = target
		if(isnotnull(silicon_target.laws) && isnull(silicon_target.laws.zeroth) && length(silicon_target.laws.inherent))
			return null
		return isrobot(silicon_target) ? "hudmalborg" : "hudmalai"

	if(!target.mind?.has_special_role())
		return null
	// If we don't know what role they have but they have one.
	return role_icon_states[pick(target.mind.special_roles)] || "hudunknown1"