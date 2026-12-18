/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE MODE>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Or otherwise known as anime mode. Which also happens to be ridiculously powerful.
This swaps some of the ninja's actions for others, see get_action_types().
*/

/obj/item/clothing/suit/space/ninja/proc/grant_kamikaze(mob/living/carbon/U)
	kamikaze = TRUE

	update_worn_icon()
	if(isnotnull(n_gloves))
		n_gloves.candrain = FALSE
		n_gloves.draining = FALSE
	cancel_stealth()
	grant_actions(U)

	global.PCnanoui.close_user_uis(U, src)
	to_chat(U, SPAN_WARNING("Do or Die, <b>LET'S ROCK!!</b>"))

/obj/item/clothing/suit/space/ninja/proc/remove_kamikaze(mob/living/carbon/U)
	if(!kamikaze)
		return

	kamikaze = FALSE
	kamikaze_unlock_tracker = 0
	U.incorporeal_move = 0
	grant_actions(U)
	to_chat(U, SPAN_INFO("Disengaging mode...<br>\black<b>CODE NAME</b>: \red <b>KAMIKAZE</b>"))

//=======//UNLOCKING IT//=======//

// Called with the page that's being opened each time that the wearer uses SpiderOS, or null for anything else.
/obj/item/clothing/suit/space/ninja/proc/update_kamikaze_unlock(page)
	if(kamikaze_unlock_tracker == NINJA_KAMIKAZE_UNLOCK)
		return
	if(page && abs(kamikaze_unlock_tracker - page) == 2)
		kamikaze_unlock_tracker++
	else
		kamikaze_unlock_tracker = 0
	if(kamikaze_unlock_tracker == NINJA_KAMIKAZE_UNLOCK)
		to_chat(affecting, "Anonymous Messenger blinks.")

// Returns the text for SpiderOS's hidden page.
/obj/item/clothing/suit/space/ninja/proc/get_hidden_page_text()
	RETURN_TYPE(/alist)

	if(controller == NINJA_WEARER_CONTROL)
		return alist(
			"title" = "Hidden Menu:",
			"prompt" = "Please input password: ",
			"text" = "Remember, you will not be able to recharge energy during this function. If energy runs out, the suit will auto self-destruct.<br>Use with caution. De-initialize the suit when energy is low."
		)
	// Only leaving this in for funnays. CAN'T LET YOU DO THAT STAR FOX
	return alist(
		"title" = "Hidden Menu:",
		"prompt" = null,
		"text" = "<b>WARNING</b>: Hostile runtime intrusion detected: operation locked. The Spider Clan is watching you, <b>INTRUDER</b>.<br><b>ERROR</b>: TARANTULA.v.4.77.12 encryption algorithm detected. Unable to decrypt archive."
	)

/obj/item/clothing/suit/space/ninja/proc/unlock_kamikaze(mob/living/carbon/human/user)
	set waitfor = FALSE

	var/password = input(user)
	if(!can_use_spideros(user) || kamikaze)
		return
	if(password != "Divine Wind")
		to_chat(user, SPAN_WARNING("ERROR: WRONG PASSWORD!"))
		kamikaze_unlock_tracker = 0
		spideros_page = SPIDEROS_PAGE_MEDICAL
		global.PCnanoui.update_uis(src)
		return
	if(cell.charge <= 1 || suit_busy)
		to_chat(user, SPAN_WARNING("<b>ERROR</b>: Unable to initiate mode."))
		return

	suit_busy = TRUE
	if(!show_messages(user, suit_action_delay, list(
		SPAN_INFO("Engaging mode...<br><b>CODE NAME</b>: <font color='red'><b>KAMIKAZE</b></font>"),
		SPAN_INFO("Re-routing power nodes... <br>Unlocking limiter..."),
		SPAN_INFO("Power nodes re-routed. <br>Limiter unlocked.")
	)))
		return
	suit_busy = FALSE
	if(!can_use_spideros(user))
		return

	grant_kamikaze(user)
	user.regenerate_icons()
	var/datum/action/ninja/ability/energy_blade/kamikaze/blades = locate() in actions
	blades?.activate() // Summon two energy blades.
	message_admins(SPAN_INFO("[key_name_admin(user)] used KAMIKAZE mode.")) // Let the admins know.