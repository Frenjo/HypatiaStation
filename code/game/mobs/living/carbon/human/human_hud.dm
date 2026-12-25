/mob/living/carbon/human/handle_regular_hud_updates()
	//Update our name based on whether our face is obscured/disfigured
	name = get_visible_name() // This is also used by the HUD icons.

	if(hud_updateflag)
		handle_hud_list()

	if(isnull(client))
		return FALSE

	for_no_type_check(var/image/hud, client.images)
		if(copytext(hud.icon_state, 1, 4) == "hud") //ugly, but icon comparison is worse, I believe
			client.images.Remove(hud)

	client.screen.Remove(
		GLOBL.global_hud.blurry, GLOBL.global_hud.druggy, GLOBL.global_hud.vimpaired,
		GLOBL.global_hud.darkMask, GLOBL.global_hud.nvg, GLOBL.global_hud.science,
		GLOBL.global_hud.thermal, GLOBL.global_hud.meson
	)

	hud_used?.update_elements()

	if(stat == DEAD)
		sight |= (SEE_TURFS | SEE_MOBS | SEE_OBJS)
		see_in_dark = 8
		if(!is_druggy())
			see_invisible = SEE_INVISIBLE_LEVEL_TWO
		if(isnotnull(client))
			if(client.view != world.view)
				if(locate(/obj/item/gun/energy/sniperrifle, src))
					var/obj/item/gun/energy/sniperrifle/s = locate() in src
					if(s.zoom)
						s.zoom()

	else
		sight &= ~(SEE_TURFS | SEE_MOBS | SEE_OBJS)
		see_in_dark = get_darksight()
		see_invisible = see_in_dark > 2 ? SEE_INVISIBLE_LEVEL_ONE : SEE_INVISIBLE_LIVING

		if(MUTATION_XRAY in mutations)
			sight |= SEE_TURFS|SEE_MOBS|SEE_OBJS
			see_in_dark = 8
			if(!is_druggy())
				see_invisible = SEE_INVISIBLE_LEVEL_TWO

		if(seer)
			var/obj/effect/rune/blood/R = locate() in loc
			if(istype(R?.rune, /decl/blood_rune/see_invisible))
				see_invisible = SEE_INVISIBLE_OBSERVER
			else
				see_invisible = SEE_INVISIBLE_LIVING
				seer = FALSE

		var/obj/item/clothing/mask/gas/voice/ninja/ninja_mask = wear_mask
		if(istype(ninja_mask))
			process_glasses(ninja_mask.vision.glasses)

		if(isnotnull(glasses))
			process_glasses(glasses)

		if(has_trait(/decl/trait/nearsighted))	//this looks meh but saves a lot of memory by not requiring to add var/prescription
			if(isnotnull(glasses))		//to every /obj/item
				var/obj/item/clothing/glasses/G = glasses
				if(!G.prescription)
					client.screen.Add(GLOBL.global_hud.vimpaired)
			else
				client.screen.Add(GLOBL.global_hud.vimpaired)

		if(has_blurry_eyes())
			client.screen.Add(GLOBL.global_hud.blurry)
		if(is_druggy())
			client.screen.Add(GLOBL.global_hud.druggy)

		var/masked = FALSE

		if(istype(head, /obj/item/clothing/head/welding) || istype(head, /obj/item/clothing/head/helmet/space/soghun))
			var/obj/item/clothing/head/welding/O = head
			if(!O.up && CONFIG_GET(/decl/configuration_entry/welding_protection_tint))
				client.screen.Add(GLOBL.global_hud.darkMask)
				masked = TRUE

		if(!masked && istype(glasses, /obj/item/clothing/glasses/welding))
			var/obj/item/clothing/glasses/welding/O = glasses
			if(!O.up && CONFIG_GET(/decl/configuration_entry/welding_protection_tint))
				client.screen.Add(GLOBL.global_hud.darkMask)

		if(isnotnull(machine))
			if(!machine.check_eye(src))
				reset_view(null)
		else
			var/isRemoteObserve = FALSE
			if((MUTATION_REMOTE_VIEW in mutations) && remoteview_target)
				if(remoteview_target.stat == CONSCIOUS)
					isRemoteObserve = TRUE
			if(!isRemoteObserve && isnotnull(client) && !client.adminobs)
				remoteview_target = null
				reset_view(null)
	return TRUE

// Returns how many tiles away we can see in the dark, which depends on our eyes if our species has any.
/mob/living/carbon/human/proc/get_darksight()
	if(!species.needs_organ_function(/decl/organ_function/sight))
		return species.darksight
	var/obj/item/organ/internal/eyes/our_eyes = get_working_organ(/decl/organ_function/sight)
	return our_eyes?.darksight || 0

/mob/living/carbon/human/proc/process_glasses(obj/item/clothing/glasses/G)
	if(G?.active)
		see_in_dark += G.darkness_view
		if(isnotnull(G.overlay))
			client.screen |= G.overlay
		if(G.vision_flags)
			sight |= G.vision_flags
			if(!is_druggy())
				see_invisible = SEE_INVISIBLE_MINIMUM
		if(istype(G, /obj/item/clothing/glasses/night))
			see_invisible = SEE_INVISIBLE_MINIMUM
/* HUD shit goes here, as long as it doesn't modify sight flags */
// The purpose of this is to stop xray and w/e from preventing you from using huds -- Love, Doohl
		if(istype(G, /obj/item/clothing/glasses/sunglasses/sechud))
			var/obj/item/clothing/glasses/sunglasses/sechud/O = G
			O.hud?.process_hud(src)
			if(!is_druggy())
				see_invisible = SEE_INVISIBLE_LIVING
		else if(istype(G, /obj/item/clothing/glasses/hud))
			var/obj/item/clothing/glasses/hud/O = G
			O.process_hud(src)
			if(!is_druggy())
				see_invisible = SEE_INVISIBLE_LIVING

/*
	Called by life(), instead of having the individual hud items update icons each tick and check for status changes
	we only set those statuses and icons upon changes.  Then those HUD items will simply add those pre-made images.
	This proc below is only called when those HUD elements need to change as determined by the mobs hud_updateflag.
*/

/mob/living/carbon/human/proc/handle_hud_list()
	if(BITTEST(hud_updateflag, HEALTH_HUD))
		var/image/holder = hud_list[HEALTH_HUD]
		if(stat == DEAD)
			holder.icon_state = "hudhealth-100" 	// X_X
		else
			var/percentage_health = RoundHealth(((0.0 + health) / species.total_health) * 100)
			holder.icon_state = "hud[percentage_health]"

		hud_list[HEALTH_HUD] = holder

	if(BITTEST(hud_updateflag, STATUS_HUD))
		var/foundVirus = 0
		for(var/datum/disease/D in viruses)
			if(!D.hidden[DISEASE_INFO_SCANNER])
				foundVirus++
		for(var/ID in virus2)
			if(ID in virusDB)
				foundVirus = 1
				break

		var/image/holder = hud_list[STATUS_HUD]
		var/image/holder2 = hud_list[STATUS_HUD_OOC]
		if(stat == DEAD)
			holder.icon_state = "huddead"
			holder2.icon_state = "huddead"
		else if(has_trait(/decl/trait/alien_host))
			holder.icon_state = "hudxeno"
			holder2.icon_state = "hudxeno"
		else if(foundVirus)
			holder.icon_state = "hudill"
		else if(has_brain_worms())
			var/mob/living/simple/borer/B = has_brain_worms()
			if(B.controlling)
				holder.icon_state = "hudbrainworm"
			else
				holder.icon_state = "hudhealthy"
			holder2.icon_state = "hudbrainworm"
		else
			holder.icon_state = "hudhealthy"
			if(length(virus2))
				holder2.icon_state = "hudill"
			else
				holder2.icon_state = "hudhealthy"

		hud_list[STATUS_HUD] = holder
		hud_list[STATUS_HUD_OOC] = holder2

	if(BITTEST(hud_updateflag, ID_HUD))
		var/image/holder = hud_list[ID_HUD]
		if(isnotnull(id_store))
			var/obj/item/card/id/I = id_store.get_id()
			holder.icon_state = isnotnull(I) ? "hud[ckey(I.get_job_name())]" : "hudunknown"
		else
			holder.icon_state = "hudunknown"

		hud_list[ID_HUD] = holder

	if(BITTEST(hud_updateflag, WANTED_HUD))
		var/image/holder = hud_list[WANTED_HUD]
		holder.icon_state = "hudblank"
		var/perpname = name
		if(isnotnull(id_store))
			var/obj/item/card/id/I = id_store.get_id()
			if(isnotnull(I))
				perpname = I.registered_name

		for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
			if(E.fields["name"] == perpname)
				for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
					if((R.fields["id"] == E.fields["id"]) && (R.fields["criminal"] == "*Arrest*"))
						holder.icon_state = "hudwanted"
						break
					else if((R.fields["id"] == E.fields["id"]) && (R.fields["criminal"] == "Incarcerated"))
						holder.icon_state = "hudprisoner"
						break
					else if((R.fields["id"] == E.fields["id"]) && (R.fields["criminal"] == "Parolled"))
						holder.icon_state = "hudparolled"
						break
					else if((R.fields["id"] == E.fields["id"]) && (R.fields["criminal"] == "Released"))
						holder.icon_state = "hudreleased"
						break
		hud_list[WANTED_HUD] = holder

	if(BITTEST(hud_updateflag, IMPTRACK_HUD) || BITTEST(hud_updateflag, IMPSHIELD_HUD) \
	|| BITTEST(hud_updateflag, IMPLOYAL_HUD) || BITTEST(hud_updateflag, IMPCHEM_HUD))
		var/image/holder1 = hud_list[IMPTRACK_HUD]
		var/image/holder2 = hud_list[IMPSHIELD_HUD]
		var/image/holder3 = hud_list[IMPLOYAL_HUD]
		var/image/holder4 = hud_list[IMPCHEM_HUD]

		holder1.icon_state = "hudblank"
		holder2.icon_state = "hudblank"
		holder3.icon_state = "hudblank"
		holder4.icon_state = "hudblank"

		for(var/obj/item/implant/I in src)
			if(I.implanted)
				if(istype(I, /obj/item/implant/tracking))
					holder1.icon_state = "hud_imp_tracking"
				if(istype(I, /obj/item/implant/mindshield))
					holder2.icon_state = "hud_imp_mindshield"
				if(istype(I, /obj/item/implant/loyalty))
					holder3.icon_state = "hud_imp_loyal"
				if(istype(I, /obj/item/implant/chem))
					holder4.icon_state = "hud_imp_chem"

		hud_list[IMPTRACK_HUD] = holder1
		hud_list[IMPSHIELD_HUD] = holder2
		hud_list[IMPLOYAL_HUD] = holder3
		hud_list[IMPCHEM_HUD] = holder4

	if(BITTEST(hud_updateflag, SPECIALROLE_HUD))
		var/image/holder = hud_list[SPECIALROLE_HUD]
		holder.icon_state = "hudblank"
		if(mind?.has_special_role())
			var/decl/special_role/role = GET_DECL_INSTANCE(pick(mind.special_roles))
			holder.icon_state = role.antag_hud_icon_state

			hud_list[SPECIALROLE_HUD] = holder
	hud_updateflag = 0