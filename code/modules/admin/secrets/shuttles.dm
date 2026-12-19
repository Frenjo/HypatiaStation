/*
 * Shuttle Secrets
 */
/decl/hierarchy/admin_secret/shuttle
	var/shuttle_name = null // The name of the shuttle to move, as used by the shuttle controller.
	var/description = null // What to call the shuttle in messages.

/decl/hierarchy/admin_secret/shuttle/can_activate(mob/user)
	var/datum/shuttle/ferry/shuttle = global.PCshuttle.shuttles[shuttle_name]
	return shuttle.can_launch()

/decl/hierarchy/admin_secret/shuttle/execute(mob/user, datum/admins/admin)
	var/datum/shuttle/ferry/shuttle = global.PCshuttle.shuttles[shuttle_name]
	message_admins(SPAN_INFO("[key_name_admin(user)] moved the [description]"))
	log_admin("[key_name(user)] moved the [description]")
	shuttle.launch()
	return TRUE

/decl/hierarchy/admin_secret/shuttle/administration
	name = "Move Administration Shuttle"
	feedback_code = "ShA"
	shuttle_name = "Administration"
	description = "centcom administration shuttle"

/decl/hierarchy/admin_secret/shuttle/centcom_ferry
	name = "Move CentCom Ferry"
	feedback_code = "ShF"
	shuttle_name = "CentCom"
	description = "centcom ferry"

/decl/hierarchy/admin_secret/shuttle/alien_dinghy
	name = "Move Alien Dinghy"
	feedback_code = "ShX"
	shuttle_name = "Alien"
	description = "alien dinghy"

/decl/hierarchy/admin_secret/shuttle/mining
	name = "Move Mining Shuttle"
	feedback_code = "ShM"
	shuttle_name = "Mining"
	description = "mining shuttle"

/decl/hierarchy/admin_secret/shuttle/research
	name = "Move Research Shuttle"
	feedback_code = "ShR"
	shuttle_name = "Research"
	description = "research shuttle"

/*
 * Prison Shuttle
 *
 * These are from before secrets were decls and haven't been used for a long time.
 * Their buttons were "Toggle Prison Shuttle Status(Use with S/R)", "Send Prison Shuttle", "Return Prison Shuttle" and "Warp all Players to Prison".
 */
//if("activateprison")
//	feedback_inc("admin_secrets_fun_used",1)
//	feedback_add_details("admin_secrets_fun_used","AP")
//	to_world("\blue <B>Transit signature detected.</B>")
//	to_world("\blue <B>Incoming shuttle.</B>")
//	/*
//	var/A = locate(/area/shuttle_prison)
//	for(var/atom/movable/AM as mob|obj in A)
//		AM.z = 1
//		AM.Move()
//	*/
//	message_admins("\blue [key_name_admin(usr)] sent the prison shuttle to the station.", 1)
//if("deactivateprison")
//	/*
//	feedback_inc("admin_secrets_fun_used",1)
//	feedback_add_details("admin_secrets_fun_used","DP")
//	var/A = locate(/area/shuttle_prison)
//	for(var/atom/movable/AM as mob|obj in A)
//		AM.z = 2
//		AM.Move()
//	*/
//	message_admins("\blue [key_name_admin(usr)] sent the prison shuttle back.", 1)
//if("toggleprisonstatus")
//	feedback_inc("admin_secrets_fun_used",1)
//	feedback_add_details("admin_secrets_fun_used","TPS")
//	for(var/obj/machinery/computer/prison_shuttle/PS in GLOBL.machines)
//		PS.allowedtocall = !(PS.allowedtocall)
//		message_admins("\blue [key_name_admin(usr)] toggled status of prison shuttle to [PS.allowedtocall].", 1)
//if("prisonwarp")
//	if(!ticker)
//		alert("The game hasn't started yet!", null, null, null, null, null)
//		return
//	feedback_inc("admin_secrets_fun_used",1)
//	feedback_add_details("admin_secrets_fun_used","PW")
//	message_admins("\blue [key_name_admin(usr)] teleported all players to the prison station.", 1)
//	for(var/mob/living/carbon/human/H in mob_list)
//		var/turf/loc = find_loc(H)
//		var/security = 0
//		if(loc.z > 1 || prisonwarped.Find(H))
//			//don't warp them if they aren't ready or are already there
//			continue
//		H.Paralyse(5)
//		if(H.id_store)
//			var/obj/item/card/id/id = H.get_idcard()
//			for(var/A in id.access)
//				if(A == access_security)
//					security++
//		if(!security)
//			//strip their stuff before they teleport into a cell :downs:
//			for(var/obj/item/W in H)
//				if(isorgan(W))
//					continue
//					//don't strip organs
//				H.u_equip(W)
//				if (H.client)
//					H.client.screen -= W
//				if (W)
//					W.forceMove(H.loc)
//					W.dropped(H)
//					W.reset_plane_and_layer()
//			//teleport person to cell
//			H.forceMove(pick(prisonwarp))
//			H.equip_to_slot_or_del(new /obj/item/clothing/under/color/orange(H), SLOT_ID_WEAR_UNIFORM)
//			H.equip_to_slot_or_del(new /obj/item/clothing/shoes/orange(H), SLOT_ID_SHOES)
//		else
//			//teleport security person
//			H.forceMove(pick(prisonsecuritywarp))
//		prisonwarped += H