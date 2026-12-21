/mob/living/silicon/decoy/death(gibbed)
	if(stat == DEAD)
		return
	icon_state = "ai-crash"
	spawn(10)
		explosion(loc, 3, 6, 12, 15)

	update_status_displays("ai_emotion", "BSOD")
	return ..(gibbed)