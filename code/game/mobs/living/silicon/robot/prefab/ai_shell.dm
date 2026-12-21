// AI Shell
/mob/living/silicon/robot/ai_shell
	name = "AI shell"
	real_name = "AI shell"
	braintype = "AI Shell"

	is_shell = TRUE

	var/obj/item/shell_interface/shell_interface = null // What we have instead of an MMI.

/mob/living/silicon/robot/ai_shell/New()
	. = ..()
	shell_interface = new /obj/item/shell_interface(src)
	verbs.Remove(/mob/living/silicon/robot/verb/namepick)

	alert_ais(SPAN_NOTICE("NOTICE - New shell detected: [name]."))

/mob/living/silicon/robot/ai_shell/Destroy()
	var/turf/location = GET_TURF(src)
	if(isnotnull(location))
		shell_interface?.forceMove(location)
	shell_interface = null
	return ..()

/mob/living/silicon/robot/ai_shell/dust()
	QDEL_NULL(shell_interface)
	..()

// The first AI to control us becomes our owner.
/mob/living/silicon/robot/ai_shell/should_link_to_ai()
	return FALSE

/mob/living/silicon/robot/ai_shell/get_brain_item()
	return shell_interface

/mob/living/silicon/robot/ai_shell/get_control_problem(mob/living/silicon/controller)
	return isAI(controller) ? ..() : "Only an AI can control it."

/mob/living/silicon/robot/ai_shell/start_shell_control(mob/living/silicon/ai/controller)
	connected_ai?.connected_robots.Remove(src)
	connected_ai = controller
	connected_ai.connected_robots |= src
	lawupdate = TRUE
	. = ..()
