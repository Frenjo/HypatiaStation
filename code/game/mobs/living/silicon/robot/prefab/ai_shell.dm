// AI Shell
/mob/living/silicon/robot/ai_shell
	name = "AI shell"
	real_name = "AI shell"
	braintype = "AI Shell"

	is_shell = TRUE

	var/obj/item/shell_interface/shell_interface = null // What we have instead of an MMI.

/mob/living/silicon/robot/ai_shell/New()
	. = ..()
	connected_ai = null // The first AI to control us becomes our owner.
	shell_interface = new /obj/item/shell_interface(src)
	verbs.Remove(/mob/living/silicon/robot/verb/namepick)

	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		to_chat(ai.get_active_body(), SPAN_NOTICE("NOTICE - New shell detected: [name]."))

/mob/living/silicon/robot/ai_shell/Destroy()
	shell_controller?.return_from_shell("The connection to your shell has been lost!")
	var/turf/location = GET_TURF(src)
	if(isnotnull(location))
		shell_interface?.forceMove(location)
	shell_interface = null
	return ..()

/mob/living/silicon/robot/ai_shell/dust()
	QDEL_NULL(shell_interface)
	..()

/mob/living/silicon/robot/ai_shell/should_link_to_ai()
	return FALSE

/mob/living/silicon/robot/ai_shell/get_brain_item()
	return shell_interface

/mob/living/silicon/robot/ai_shell/can_be_controlled_by(mob/living/silicon/controller)
	return isAI(controller) && ..()

/mob/living/silicon/robot/ai_shell/start_shell_control(mob/living/silicon/ai/controller)
	connected_ai?.connected_robots.Remove(src)
	connected_ai = controller
	connected_ai.connected_robots |= src
	lawupdate = TRUE
	. = ..()

// AIs can take control of us by clicking on us.
/mob/living/silicon/robot/ai_shell/attack_ai(mob/living/silicon/ai/user)
	if(!isAI(user))
		return ..()
	user.control_shell(src)