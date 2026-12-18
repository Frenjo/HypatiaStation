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
		SPECIAL_ROLE_ALIEN = "hudalien",
		SPECIAL_ROLE_CHANGELING = "hudchangeling",
		SPECIAL_ROLE_CULTIST = "hudcultist",
		SPECIAL_ROLE_DEATH_COMMANDO = "huddeathsquad",
		SPECIAL_ROLE_HEAD_REVOLUTIONARY = "hudrevolutionary",
		SPECIAL_ROLE_LARVA = "hudalien",
		SPECIAL_ROLE_NINJA = "hudninja",
		SPECIAL_ROLE_NUCLEAR_OPERATIVE = "hudoperative",
		SPECIAL_ROLE_REVOLUTIONARY = "hudrevolutionary",
		SPECIAL_ROLE_TRAITOR = "hudtraitor",
		SPECIAL_ROLE_WIZARD = "hudwizard"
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