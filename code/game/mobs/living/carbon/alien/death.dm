/mob/living/carbon/alien/death(gibbed)
	if(stat == DEAD)
		return
	if(dead_icon)
		icon_state = dead_icon

	return ..(gibbed)