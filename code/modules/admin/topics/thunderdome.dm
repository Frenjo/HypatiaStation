/*
 * Thunderdome
 */
/decl/admin_topic/thunderdome
	required_rights = R_FUN
	target_type = /mob

	// Who they're being sent as, for the logs.
	var/description = null
	// Whether they drop everything they're carrying first.
	var/drops_items = TRUE

/decl/admin_topic/thunderdome/execute(mob/user, datum/admins/admin, list/href_list, mob/M)
	if(alert(user, "Confirm?", "Message", "Yes", "No") != "Yes")
		return

	if(GC_DESTROYED(M)) // They could be gone by the time the admin answers.
		return
	if(isAI(M))
		to_chat(user, SPAN_WARNING("This cannot be used on instances of type /mob/living/silicon/ai."))
		return

	if(drops_items)
		for(var/obj/item/I in M)
			if(M.is_own_organ(I))
				continue
			M.u_equip(I)
			if(I)
				I.forceMove(M.loc)
				I.reset_plane_and_layer()
				I.dropped(M)
	equip(M)

	M.Paralyse(5)
	sleep(5)
	M.forceMove(pick(get_destinations()))
	spawn(50)
		to_chat(M, SPAN_INFO("You have been sent to the Thunderdome."))
	log_admin("[key_name(user)] has sent [key_name(M)] to the thunderdome. ([description])")
	message_admins("[key_name_admin(user)] has sent [key_name_admin(M)] to the thunderdome. ([description])")

// Returns the list of places they could be sent to.
/decl/admin_topic/thunderdome/proc/get_destinations()
	return list()

// Gives them anything they need before they're sent.
/decl/admin_topic/thunderdome/proc/equip(mob/M)
	return

/decl/admin_topic/thunderdome/team_one
	href_key = "tdome1"
	description = "Team 1"

/decl/admin_topic/thunderdome/team_one/get_destinations()
	return GLOBL.tdome1

/decl/admin_topic/thunderdome/team_two
	href_key = "tdome2"
	description = "Team 2"

/decl/admin_topic/thunderdome/team_two/get_destinations()
	return GLOBL.tdome2

/decl/admin_topic/thunderdome/admin
	href_key = "tdomeadmin"
	description = "Admin."
	drops_items = FALSE

/decl/admin_topic/thunderdome/admin/get_destinations()
	return GLOBL.tdomeadmin

/decl/admin_topic/thunderdome/observer
	href_key = "tdomeobserve"
	description = "Observer."

/decl/admin_topic/thunderdome/observer/get_destinations()
	return GLOBL.tdomeobserve

/decl/admin_topic/thunderdome/observer/equip(mob/M)
	if(!ishuman(M))
		return
	var/mob/living/carbon/human/observer = M
	observer.equip_to_slot_or_del(new /obj/item/clothing/under/suit_jacket(observer), SLOT_ID_WEAR_UNIFORM)
	observer.equip_to_slot_or_del(new /obj/item/clothing/shoes/black(observer), SLOT_ID_SHOES)