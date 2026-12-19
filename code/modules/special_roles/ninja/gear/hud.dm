/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA HUD>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/obj/item/clothing/glasses/hud/ninja
	name = "ninja scanner HUD"
	desc = "Assesses targets."
	body_parts_covered = 0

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
	var/decl/special_role/role = GET_DECL_INSTANCE(pick(target.mind.special_roles))
	return role.ninja_hud_icon_state