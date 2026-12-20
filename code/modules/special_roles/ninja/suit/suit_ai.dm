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
	global.PCnanoui.close_user_uis(dying_ai, src)
	dying_ai.death(TRUE)
	qdel(dying_ai)

//=======//MOVING THE AI//=======//

/obj/item/clothing/suit/space/ninja/is_wiping_ai()
	return flush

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

	ui_interact(AI)

/obj/item/clothing/suit/space/ninja/proc/ai_return_control()
	set name = "Relinquish Control"
	set desc = "Return control to the user."
	set category = "AI Ninja Equip"
	set src = usr.loc

	global.PCnanoui.close_user_uis(AI, src)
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

//=======//AI STATUS PAGE//=======//

/obj/item/clothing/suit/space/ninja/proc/get_ai_data()
	RETURN_TYPE(/alist)

	. = alist(
		"name" = AI.name,
		"integrity" = round((AI.health + 100) / 2),
		"laws" = list(),
		"purging" = flush,
		"wireless" = !AI.control_disabled
	)
	// Law zero isn't shown because it can't be overridden.
	for(var/law in AI.laws.ion)
		if(length(law))
			.["laws"] += "[ionnum()]. [law]"
	var/number = 1
	for(var/law in AI.laws.inherent + AI.laws.supplied)
		if(length(law))
			.["laws"] += "[number++]: [law]"

// Replaces all of the AI's laws, other than law zero if there is one.
/obj/item/clothing/suit/space/ninja/proc/override_ai_laws()
	var/law_zero = AI.laws.zeroth
	AI.laws = new /datum/ai_laws/ninja_override()
	AI.set_zeroth_law(law_zero)
	AI.show_laws()
	to_chat(affecting, SPAN_INFO("Law Override: <b>SUCCESS</b>."))

/obj/item/clothing/suit/space/ninja/proc/purge_ai(mob/living/user)
	set waitfor = FALSE

	var/mob/living/silicon/ai/purged_ai = AI
	if(flush || suit_busy)
		return
	if(alert(user, "Are you sure you want to purge the AI? This cannot be undone once started.", "Confirm purge", "Yes", "No") != "Yes")
		return
	if(!can_use_spideros(user) || isnull(AI) || AI != purged_ai || flush || suit_busy)
		return
	if(purged_ai.laws.zeroth) // Gives a few seconds to re-upload the AI somewhere before it takes full control.
		hack_host(purged_ai)
		return

	flush = TRUE
	purged_ai.suiciding = TRUE
	to_chat(purged_ai, "Your core files are being purged! This is the end...")
	global.PCnanoui.update_uis(src)
	while(AI == purged_ai && purged_ai.stat != DEAD)
		purged_ai.adjustOxyLoss(2)
		purged_ai.updatehealth()
		sleep(1 SECOND)
		if(GC_DESTROYED(src))
			return
	if(AI == purged_ai)
		killai()
	flush = FALSE
	to_chat(affecting, "Artificial Intelligence was terminated. Rebooting...")
	global.PCnanoui.update_uis(src)

// Called when somebody tries to purge a malfunctioning AI, it takes control of the suit unless it's removed in time.
/obj/item/clothing/suit/space/ninja/proc/hack_host(mob/living/silicon/ai/hacker)
	var/list/hacker_messages = list(
		SPAN_WARNING("<b>WARNING</b>: purge procedure detected. <br>Now hacking host..."),
		"Disconnecting neural interface...",
		"Shutting down external protocol...",
		"Connecting to kernel...",
		"Connection established and secured. Menu updated."
	)
	var/list/host_messages = list(
		"<b>WARNING</b>: HACKING AT††TEMP† IN PR0GRESs!",
		"<b>WAR†NING</b>: þR†O0†GrÈ--S 2&3%",
		"<b>WARNING</b>: PþþþþRÖ†GrÈ5S 677^%",
		"<b>WARNING</b>: ÈR†rÖR_404",
		"<b>WÄr#nING</b>: #%@!!WÈ†|_4þ54@ <br>UnÄB88l3 TÖ LÖ-†o-LÖCaT2 ##$!ÈRNÈ0..%.."
	)

	suit_busy = TRUE
	spideros_page = SPIDEROS_PAGE_MEDICAL
	kamikaze_unlock_tracker = 0
	global.PCnanoui.close_user_uis(affecting, src)
	for(var/step in 1 to length(host_messages))
		to_chat(hacker, hacker_messages[step])
		to_chat(affecting, SPAN_WARNING(host_messages[step]))
		if(step == 3)
			cancel_stealth()
		else if(step == 4)
			hacker.control_disabled = FALSE
		if(step == length(host_messages))
			grant_AI_verbs()
			return

		sleep(suit_action_delay)
		if(GC_DESTROYED(src))
			return
		if(AI != hacker)
			suit_busy = FALSE
			to_chat(affecting, SPAN_INFO("Hacking attempt disconnected. Resuming normal operation."))
			return

// Called when an AI in control of the suit shocks its wearer.
/obj/item/clothing/suit/space/ninja/proc/shock_wearer()
	var/damage = min(cell.charge, rand(50, 150)) // Uses either the current energy left over or between 50 and 150.
	if(damage <= 1) // So they don't spam it when energy is a factor.
		to_chat(AI, SPAN_WARNING("<b>ERROR</b>: Not enough energy remaining."))
		return
	spark_system.start() // SPARKS THERE SHALL BE SPARKS
	affecting.electrocute_act(damage, src, 0.1, 1) // The last argument is a safety for the human proc that checks for gloves.
	cell.use(damage)