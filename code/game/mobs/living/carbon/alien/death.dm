/mob/living/carbon/alien/death(gibbed)
	if(stat == DEAD)
		return
	hud_used?.health_icon?.icon_state = "health6"
	stat = DEAD

	if(dead_icon)
		icon_state = dead_icon

	if(!gibbed)
		update_canmove()
		if(client)
			hud_used?.blind?.layer = 0

	return ..(gibbed)