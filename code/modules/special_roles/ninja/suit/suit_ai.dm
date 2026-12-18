/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT AI>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The AI stored in the suit, its hologram and taking control.
*/

//=======//REMOVING THE AI//=======//

// Kills and deletes the AI in the suit, if there is one.
/obj/item/clothing/suit/space/ninja/proc/killai()
	if(isnull(AI))
		return
	var/mob/living/silicon/ai/dying_ai = AI
	AI = null
	to_chat(dying_ai, SPAN_WARNING("Self-erase protocol dete-- *bzzzzz*"))
	CLOSE_BROWSER(dying_ai, "window=spideros")
	dying_ai.death(TRUE)
	qdel(dying_ai)

//=======//MOVING THE AI//=======//

// Moves an AI between the suit and whatever the gloves touched, see transfer_ai() for the choices.
/obj/item/clothing/suit/space/ninja/proc/move_ai(choice, atom/target, mob/living/carbon/human/ninja)
	if(controller != NINJA_WEARER_CONTROL)
		to_chat(ninja, SPAN_WARNING("<b>ERROR</b>: Remote access channel disabled."))
		return FALSE
	target.add_fingerprint(ninja)
	transfer_ai(choice, "NINJASUIT", target, ninja)
	return TRUE

//=======//SPECIAL AI FUNCTIONS//=======//

// Has an internal AI display a hologram to the AI and ninja only.
/obj/item/clothing/suit/space/ninja/proc/ai_holo(turf/T in oview(3, affecting))
	set name = "Display Hologram"
	set desc = "Channel a holographic image directly to the user's field of vision. Others will not see it."
	set category = null
	set src = usr.loc

	if(!is_suit_initialized || isnull(affecting?.client) || !isturf(affecting.loc))
		to_chat(AI, SPAN_WARNING("ERROR: Unable to project image."))
		return
	if(isnotnull(hologram))
		to_chat(AI, SPAN_WARNING("ERROR: Image feed in progress."))
		return

	// The overlay itself can never be seen, only the image that's attached to it.
	hologram = new /obj/effect/overlay(T)
	hologram.invisibility = INVISIBILITY_MAXIMUM
	hologram.anchored = TRUE // So it cannot be dragged by space wind and the like.
	hologram.set_dir(get_dir(T, affecting.loc))
	var/image/holo_image = image(AI.holo_icon, hologram)
	hologram.i_attached = holo_image
	AI << holo_image
	affecting << holo_image
	to_chat(affecting, "<i>An image flicks to life nearby. It appears visible to you only.</i>")

	verbs += /obj/item/clothing/suit/space/ninja/proc/ai_holo_clear

// Lets the AI know what they can do.
/obj/item/clothing/suit/space/ninja/proc/ai_instruction()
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

/obj/item/clothing/suit/space/ninja/proc/ai_return_control()
	set name = "Relinquish Control"
	set desc = "Return control to the user."
	set category = "AI Ninja Equip"
	set src = usr.loc

	CLOSE_BROWSER(AI, "window=spideros") // Close window
	to_chat(AI, "You have seized your hacking attempt. [affecting.real_name] has regained control.")
	to_chat(affecting, "<b>UPDATE</b>: [AI.real_name] has ceased hacking attempt. All systems clear.")

	remove_AI_verbs()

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