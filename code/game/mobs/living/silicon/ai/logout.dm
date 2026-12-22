/mob/living/silicon/ai/Logout()
	. = ..()
	if(isnull(deployed_shell)) // We're still active if our player is only controlling a shell.
		update_status_displays("ai_emotion", "Blank")
	if(!isturf(loc))
		client?.set_eye(loc, EYE_PERSPECTIVE)
	view_core()