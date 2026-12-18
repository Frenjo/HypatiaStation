/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT AI>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The AI stored in the suit, its hologram and taking control.
*/

//=======//REMOVING THE AI//=======//

/obj/item/clothing/suit/space/ninja/proc/killai(mob/living/silicon/ai/A = AI)
	if(isnull(A))
		return
	if(A.client)
		to_chat(A, SPAN_WARNING("Self-erase protocol dete-- *bzzzzz*"))
		CLOSE_BROWSER(A, "window=spideros")
	AI = null
	A.death(1)//Kill, deleting mob.
	qdel(A)
	return

//=======//SPECIAL AI FUNCTIONS//=======//

/obj/item/clothing/suit/space/ninja/proc/ai_holo(turf/T in oview(3, affecting))//To have an internal AI display a hologram to the AI and ninja only.
	set name = "Display Hologram"
	set desc = "Channel a holographic image directly to the user's field of vision. Others will not see it."
	set category = null
	set src = usr.loc

	if(is_suit_initialized && affecting && affecting.client && isturf(affecting.loc))//If the host exists and they are playing, and their location is a turf.
		if(!hologram)//If there is not already a hologram.
			hologram = new(T)//Spawn a blank effect at the location.
			hologram.invisibility = INVISIBILITY_MAXIMUM//So that it doesn't show up, ever. This also means one could attach a number of images to a single obj and display them differently to differnet people.
			hologram.anchored = TRUE//So it cannot be dragged by space wind and the like.
			hologram.set_dir(get_dir(T, affecting.loc))
			var/image/I = image(AI.holo_icon, hologram)//Attach an image to object.
			hologram.i_attached = I//To attach the image in order to later reference.
			AI << I
			affecting << I
			to_chat(affecting, "<i>An image flicks to life nearby. It appears visible to you only.</i>")

			verbs += /obj/item/clothing/suit/space/ninja/proc/ai_holo_clear

			ai_holo_process()//Move to initialize
		else
			to_chat(AI, "\red ERROR: \black Image feed in progress.")
	else
		to_chat(AI, "\red ERROR: \black Unable to project image.")
	return

/obj/item/clothing/suit/space/ninja/proc/ai_holo_process()
	set background = BACKGROUND_ENABLED

	spawn while(isnotnull(hologram))
		// Once the suit is de-initialized, the AI is gone or the hologram is out of bounds.
		if(!is_suit_initialized || isnull(AI) || get_dist(affecting, hologram.loc) > 3)
			clear_hologram()
			return
		sleep(10)//Checks every second.

/obj/item/clothing/suit/space/ninja/proc/ai_instruction()//Let's the AI know what they can do.
	set name = "Instructions"
	set desc = "Displays a list of helpful information."
	set category = "AI Ninja Equip"
	set src = usr.loc

	to_chat(AI, "The menu you are seeing will contain other commands if they become available.<br>Right click a nearby turf to display an AI Hologram. It will only be visible to you and your host. It will disappear if your host moves too far away from it.")

/obj/item/clothing/suit/space/ninja/proc/ai_holo_clear()
	set name = "Clear Hologram"
	set desc = "Stops projecting the current holographic image."
	set category = "AI Ninja Equip"
	set src = usr.loc

	clear_hologram()

// Deletes the AI's hologram and its image, if there is one.
/obj/item/clothing/suit/space/ninja/proc/clear_hologram()
	if(isnull(hologram))
		return
	qdel(hologram.i_attached)
	hologram.i_attached = null
	QDEL_NULL(hologram)
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ai_holo_clear

/obj/item/clothing/suit/space/ninja/proc/ai_hack_ninja()
	set name = "Hack SpiderOS"
	set desc = "Hack directly into the Black Widow(tm) neuro-interface."
	set category = "AI Ninja Equip"
	set src = usr.loc

	display_spideros()
	return

/obj/item/clothing/suit/space/ninja/proc/ai_return_control()
	set name = "Relinquish Control"
	set desc = "Return control to the user."
	set category = "AI Ninja Equip"
	set src = usr.loc

	CLOSE_BROWSER(AI, "window=spideros") // Close window
	to_chat(AI, "You have seized your hacking attempt. [affecting.real_name] has regained control.")
	to_chat(affecting, "<b>UPDATE</b>: [AI.real_name] has ceased hacking attempt. All systems clear.")

	remove_AI_verbs()
	return

//=======//AI VERBS//=======//

/obj/item/clothing/suit/space/ninja/proc/grant_AI_verbs()
	verbs += /obj/item/clothing/suit/space/ninja/proc/ai_hack_ninja
	verbs += /obj/item/clothing/suit/space/ninja/proc/ai_return_control

	suit_busy = FALSE
	controller = NINJA_AI_CONTROL

/obj/item/clothing/suit/space/ninja/proc/remove_AI_verbs()
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ai_hack_ninja
	verbs -= /obj/item/clothing/suit/space/ninja/proc/ai_return_control

	controller = NINJA_WEARER_CONTROL