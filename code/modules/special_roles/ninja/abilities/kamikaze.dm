/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<KAMIKAZE MODE>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Or otherwise known as anime mode. Which also happens to be ridiculously powerful.
*/

//=======//KAMIKAZE VERBS//=======//

/obj/item/clothing/suit/space/ninja/proc/grant_kamikaze(mob/living/carbon/U)
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjashift
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjanet
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjaslayer
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjawalk
	verbs += /obj/item/clothing/suit/space/ninja/proc/ninjamirage

	verbs -= /obj/item/clothing/suit/space/ninja/proc/stealth

	kamikaze = TRUE

	icon_state = U.gender == FEMALE ? "s-ninjakf" : "s-ninjak"
	if(n_gloves)
		n_gloves.icon_state = "s-ninjak"
		n_gloves.item_state = "s-ninjak"
		n_gloves.candrain = 0
		n_gloves.draining = 0
		n_gloves.verbs -= /obj/item/clothing/gloves/ninja/proc/toggled

	cancel_stealth()

	CLOSE_BROWSER(U, "window=spideros")
	to_chat(U, SPAN_WARNING("Do or Die, <b>LET'S ROCK!!</b>"))

/obj/item/clothing/suit/space/ninja/proc/remove_kamikaze(mob/living/carbon/U)
	if(kamikaze)
		verbs += /obj/item/clothing/suit/space/ninja/proc/ninjashift
		verbs += /obj/item/clothing/suit/space/ninja/proc/ninjapulse
		verbs += /obj/item/clothing/suit/space/ninja/proc/ninjastar
		verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjaslayer
		verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjawalk
		verbs -= /obj/item/clothing/suit/space/ninja/proc/ninjamirage

		verbs += /obj/item/clothing/suit/space/ninja/proc/stealth
		if(n_gloves)
			n_gloves.verbs -= /obj/item/clothing/gloves/ninja/proc/toggled

		U.incorporeal_move = 0
		kamikaze = FALSE
		kamikaze_unlock_tracker = 0
		to_chat(U, SPAN_INFO("Disengaging mode...<br>\black<b>CODE NAME</b>: \red <b>KAMIKAZE</b>"))