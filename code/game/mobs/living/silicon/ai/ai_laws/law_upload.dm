//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/obj/machinery/computer/law_upload/attack_hand(mob/user)
	if(stat & NOPOWER)
		to_chat(user, SPAN_WARNING("\The [src] has no power!"))
		return FALSE
	if(stat & BROKEN)
		to_chat(user, SPAN_WARNING("\The [src] is broken!"))
		return FALSE
	var/area/current_area = GET_AREA(src)
	if(!HAS_AREA_FLAGS(current_area, AREA_FLAG_HAS_SECURE_NETWORK_ACCESS))
		to_chat(user, "[SPAN_DANGER("Unable to establish a connection")][SPAN_WARNING(":")] There is no silicon upload link in this area!")
		return FALSE

/obj/machinery/computer/law_upload/attack_by(obj/item/I, mob/user)
	if(isnotcontactlevel(user.z))
		to_chat(user, "[SPAN_DANGER("Unable to establish a connection")][SPAN_WARNING(":")] You're too far away from the station!")
		return TRUE
	var/area/current_area = GET_AREA(src)
	if(!HAS_AREA_FLAGS(current_area, AREA_FLAG_HAS_SECURE_NETWORK_ACCESS))
		to_chat(user, "[SPAN_DANGER("Unable to establish a connection")][SPAN_WARNING(":")] There is no silicon upload link in this area!")
		return TRUE

	if(istype(I, /obj/item/ai_module))
		if(stat & NOPOWER)
			to_chat(user, SPAN_WARNING("The upload computer has no power!"))
		else if(stat & BROKEN)
			to_chat(user, SPAN_WARNING("The upload computer is broken!"))
		else
			upload_laws(I, user)
		return TRUE
	return ..()

// Installs the provided module on whoever's been selected.
/obj/machinery/computer/law_upload/proc/upload_laws(obj/item/ai_module/module, mob/user)
	return

/obj/machinery/computer/law_upload/ai
	name = "\improper AI upload console"
	desc = "Used to upload laws to the AI. It will only function in areas with secure network access."
	icon_state = "command"
	board_path = /obj/item/circuitboard/ai_upload

	var/mob/living/silicon/ai/current = null

/obj/machinery/computer/law_upload/ai/attack_hand(mob/user)
	. = ..()
	if(!.)
		return FALSE

	current = select_active_ai(user)
	if(isnull(current))
		to_chat(user, SPAN_WARNING("No active AIs detected."))
	else
		to_chat(user, SPAN_INFO("[current.name] selected for law changes."))

/obj/machinery/computer/law_upload/ai/upload_laws(obj/item/ai_module/module, mob/user)
	if(isnull(current))
		to_chat(user, SPAN_WARNING("You haven't selected an AI to transmit laws to!"))
		return
	//if(IS_GAME_MODE(/datum/game_mode/blob))
	if(global.PCticker?.mode?.name == "blob")
		to_chat(user, SPAN_WARNING("Law uploads have been disabled by NanoTrasen!"))
		return
	if(current.stat == DEAD || current.control_disabled)
		to_chat(user, SPAN_WARNING("Upload failed. No signal is being detected from the AI."))
		return
	if(current.see_in_dark == 0)
		to_chat(user, SPAN_WARNING("Upload failed. Only a faint signal is being detected from the AI, and it is not responding to our requests. It may be low on power."))
		return
	if(!module.install(current, user))
		return

	for(var/mob/living/silicon/robot/robo in GLOBL.mob_list)
		if(robo.lawupdate && robo.connected_ai == current && robo != current.deployed_shell) // The AI has already been told.
			to_chat(robo, SPAN_INFO("These are your laws now:"))
			robo.show_laws()
	to_chat(user, SPAN_INFO("Upload complete. The AI's laws have been modified."))

/obj/machinery/computer/law_upload/robot
	name = "robot upload console"
	desc = "Used to upload laws to Robots. It will only function in areas with secure network access."
	icon_state = "command"
	board_path = /obj/item/circuitboard/robot_upload

	var/mob/living/silicon/robot/current = null

/obj/machinery/computer/law_upload/robot/attack_hand(mob/user)
	. = ..()
	if(!.)
		return FALSE

	current = freeborg(user)
	if(isnull(current))
		to_chat(user, SPAN_WARNING("No free cyborgs detected."))
	else
		to_chat(user, SPAN_INFO("[current.name] selected for law changes."))

/obj/machinery/computer/law_upload/robot/upload_laws(obj/item/ai_module/module, mob/user)
	if(isnull(current))
		to_chat(user, SPAN_WARNING("You haven't selected a robot to transmit laws to!"))
		return
	if(current.stat == DEAD || current.emagged)
		to_chat(user, SPAN_WARNING("Upload failed. No signal is being detected from the robot."))
		return
	if(isnotnull(current.connected_ai))
		to_chat(user, SPAN_WARNING("Upload failed. The robot is slaved to an AI."))
		return
	if(module.install(current, user))
		to_chat(user, SPAN_INFO("Upload complete. The robot's laws have been modified."))