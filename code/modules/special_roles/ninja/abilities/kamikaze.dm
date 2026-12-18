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

	CLOSE_BROWSER(U, "window=spideros")
	to_chat(U, SPAN_WARNING("Do or Die, <b>LET'S ROCK!!</b>"))

/obj/item/clothing/suit/space/ninja/proc/remove_kamikaze(mob/living/carbon/U)
	if(!kamikaze)
		return

	kamikaze = FALSE
	kamikaze_unlock_tracker = 0
	U.incorporeal_move = 0
	grant_actions(U)
	to_chat(U, SPAN_INFO("Disengaging mode...<br>\black<b>CODE NAME</b>: \red <b>KAMIKAZE</b>"))