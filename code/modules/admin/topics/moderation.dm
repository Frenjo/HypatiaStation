/*
 * Moderation
 */
/decl/admin_topic/warn
	href_key = "warn"

/decl/admin_topic/warn/execute(mob/user, datum/admins/admin, list/href_list)
	user.client.warn(href_list["warn"])

/decl/admin_topic/kick
	href_key = "boot2"

/decl/admin_topic/kick/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["boot2"])
	if (ismob(M))
		if(!check_if_greater_rights_than(M.client))
			return
		var/reason = input(user, "Please enter reason")
		if(!reason)
			to_chat(M, SPAN_WARNING("You have been kicked from the server."))
		else
			to_chat(M, SPAN_WARNING("You have been kicked from the server: [reason]"))
		log_admin("[key_name(user)] booted [key_name(M)].")
		message_admins("\blue [key_name_admin(user)] booted [key_name_admin(M)].", 1)
		//M.client = null
		qdel(M.client)

/decl/admin_topic/mute
	href_key = "mute"
	required_rights = R_MOD | R_ADMIN

/decl/admin_topic/mute/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["mute"])
	if(!ismob(M))	return
	if(!M.client)	return

	var/mute_type = href_list["mute_type"]
	if(istext(mute_type))	mute_type = text2num(mute_type)
	if(!isnum(mute_type))	return

	cmd_admin_mute(M, mute_type)

/decl/admin_topic/send_to_prison
	href_key = "sendtoprison"
	required_rights = R_ADMIN
	target_type = /mob

/decl/admin_topic/send_to_prison/execute(mob/user, datum/admins/admin, list/href_list, mob/M)
	if(alert(user, "Send to admin prison for the round?", "Message", "Yes", "No") != "Yes")
		return

	if(GC_DESTROYED(M)) // They could be gone by the time the admin answers.
		return
	if(isAI(M))
		to_chat(user, SPAN_WARNING("This cannot be used on instances of type /mob/living/silicon/ai."))
		return

	var/turf/prison_cell = pick(GLOBL.prisonwarp)
	if(!prison_cell)	return

	var/obj/structure/closet/secure/brig/locker = new /obj/structure/closet/secure/brig(prison_cell)
	locker.opened = 0
	locker.locked = 1

	//strip their stuff and stick it in the crate
	for(var/obj/item/I in M)
		if(M.is_own_organ(I))
			continue
		M.u_equip(I)
		if(I)
			I.forceMove(locker)
			I.reset_plane_and_layer()
			I.dropped(M)
	M.update_icons()

	//so they black out before warping
	M.Paralyse(5)
	sleep(5)
	if(!M)	return

	M.forceMove(prison_cell)
	if(ishuman(M))
		var/mob/living/carbon/human/prisoner = M
		prisoner.equip_to_slot_or_del(new /obj/item/clothing/under/color/orange(prisoner), SLOT_ID_WEAR_UNIFORM)
		prisoner.equip_to_slot_or_del(new /obj/item/clothing/shoes/orange(prisoner), SLOT_ID_SHOES)

	to_chat(M, SPAN_WARNING("You have been sent to the prison station!"))
	log_admin("[key_name(user)] sent [key_name(M)] to the prison station.")
	message_admins("\blue [key_name_admin(user)] sent [key_name_admin(M)] to the prison station.", 1)