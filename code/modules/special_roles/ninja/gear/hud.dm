/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA HUD>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/obj/item/clothing/glasses/hud/ninja
	name = "Ninja Scanner HUD"
	desc = "Assesses targets"
	body_parts_covered = 0

/obj/item/clothing/glasses/hud/ninja/process_hud(mob/M)
	var/list/target_list = list()
	for(var/mob/living/target in oview(M))
		if(target.mind?.has_special_role() || issilicon(target)) //They need to have a mind.
			target_list += target
	if(length(target_list))
		assess_targets(target_list, M)
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		if(!C.druggy)
			M.see_invisible = SEE_INVISIBLE_LIVING

/obj/item/clothing/glasses/hud/ninja/proc/assess_targets(list/target_list, mob/living/carbon/U)
	var/icon/tempHud = 'icons/hud/hud.dmi'
	for(var/mob/living/target in target_list)
		if(iscarbon(target))
			var/special_role = pick(target.mind.special_roles)
			switch(special_role)
				if(SPECIAL_ROLE_TRAITOR)
					U.client.images += image(tempHud,target,"hudtraitor")
				if(SPECIAL_ROLE_REVOLUTIONARY, SPECIAL_ROLE_HEAD_REVOLUTIONARY)
					U.client.images += image(tempHud,target,"hudrevolutionary")
				if(SPECIAL_ROLE_CULTIST)
					U.client.images += image(tempHud,target,"hudcultist")
				if(SPECIAL_ROLE_CHANGELING)
					U.client.images += image(tempHud,target,"hudchangeling")
				if(SPECIAL_ROLE_WIZARD, "Fake Wizard")
					U.client.images += image(tempHud,target,"hudwizard")
				if("Hunter","Sentinel","Drone","Queen")
					U.client.images += image(tempHud,target,"hudalien")
				if(SPECIAL_ROLE_NUCLEAR_OPERATIVE)
					U.client.images += image(tempHud,target,"hudoperative")
				if(SPECIAL_ROLE_DEATH_COMMANDO)
					U.client.images += image(tempHud,target,"huddeathsquad")
				if(SPECIAL_ROLE_NINJA)
					U.client.images += image(tempHud,target,"hudninja")
				else//If we don't know what role they have but they have one.
					U.client.images += image(tempHud,target,"hudunknown1")
		else//If the silicon mob has no law datum, no inherent laws, or a law zero, add them to the hud.
			var/mob/living/silicon/silicon_target = target
			if(!silicon_target.laws || (silicon_target.laws && (silicon_target.laws.zeroth || !length(silicon_target.laws.inherent))))
				if(isrobot(silicon_target))//Different icons for robutts and AI.
					U.client.images += image(tempHud,silicon_target, "hudmalborg")
				else
					U.client.images += image(tempHud,silicon_target, "hudmalai")
	return 1