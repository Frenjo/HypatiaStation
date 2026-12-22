/mob/living/silicon/robot/handle_message_mode(message, message_mode, verbage, decl/language/speaking)
	if(!is_component_functioning(ROBOT_SLOT_RADIO))
		to_chat(src, SPAN_WARNING("Your radio isn't functional at this time."))
		return TRUE
	return ..()