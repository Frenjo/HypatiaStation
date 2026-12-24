// We're a lot more fragile than a person is, so this is in proportion to our own health.
/mob/living/carbon/alien/get_death_health()
	return -maxHealth

/mob/living/carbon/alien/death(gibbed)
	if(stat == DEAD)
		return
	if(dead_icon)
		icon_state = dead_icon

	return ..(gibbed)