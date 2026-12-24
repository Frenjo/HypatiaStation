/*
 * Fun
 */
/decl/admin_topic/give_cookie
	href_key = "adminspawncookie"
	required_rights = R_ADMIN | R_FUN
	target_type = /mob/living/carbon/human

/decl/admin_topic/give_cookie/execute(mob/user, datum/admins/admin, list/href_list, mob/living/carbon/human/H)
	H.equip_to_slot_or_del(new /obj/item/reagent_holder/food/snacks/cookie(H), SLOT_ID_L_HAND)
	if(!(istype(H.l_hand, /obj/item/reagent_holder/food/snacks/cookie)))
		H.equip_to_slot_or_del(new /obj/item/reagent_holder/food/snacks/cookie(H), SLOT_ID_R_HAND)
		if(!(istype(H.r_hand, /obj/item/reagent_holder/food/snacks/cookie)))
			log_admin("[key_name(H)] has their hands full, so they did not receive their cookie, spawned by [key_name(admin.owner)].")
			message_admins("[key_name(H)] has their hands full, so they did not receive their cookie, spawned by [key_name(admin.owner)].")
			return
		else
			H.update_inv_r_hand()//To ensure the icon appears in the HUD
	else
		H.update_inv_l_hand()
	log_admin("[key_name(H)] got their cookie, spawned by [key_name(admin.owner)]")
	message_admins("[key_name(H)] got their cookie, spawned by [key_name(admin.owner)]")
	feedback_inc("admin_cookies_spawned",1)
	to_chat(H, SPAN_INFO("Your prayers have been answered! You received the <b>best cookie</b>!"))

/decl/admin_topic/bluespace_artillery
	href_key = "BlueSpaceArtillery"
	required_rights = R_ADMIN | R_FUN
	target_type = /mob/living

/decl/admin_topic/bluespace_artillery/execute(mob/user, datum/admins/admin, list/href_list, mob/living/M)
	if(alert(admin.owner, "Are you sure you wish to hit [key_name(M)] with Blue Space Artillery?",  "Confirm Firing?" , "Yes" , "No") != "Yes")
		return

	if(BSACooldown)
		to_chat(admin.owner, SPAN_WARNING("Standby! Reload cycle in progress! Gunnery crews ready in five seconds!"))
		return

	BSACooldown = 1
	spawn(50)
		BSACooldown = 0

	to_chat(M, SPAN_DANGER("You've been hit by bluespace artillery!"))
	log_admin("[key_name(M)] has been hit by Bluespace Artillery fired by [admin.owner]")
	message_admins("[key_name(M)] has been hit by Bluespace Artillery fired by [admin.owner]")

	var/obj/effect/stop/S
	S = new /obj/effect/stop
	S.victim = M
	S.forceMove(M.loc)
	QDEL_IN(S, 2 SECONDS)

	var/turf/open/floor/T = GET_TURF(M)
	if(istype(T))
		if(prob(80))
			T.break_tile_to_plating()
		else
			T.break_tile()

	if(M.health == 1)
		M.gib()
	else
		M.adjustBruteLoss( min( 99 , (M.health - 1) )    )
		M.Stun(20)
		M.Weaken(20)
		M.set_stuttering(20)