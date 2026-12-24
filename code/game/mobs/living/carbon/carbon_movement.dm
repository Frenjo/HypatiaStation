/mob/living/carbon/movement_delay()
	. = ..()
	if(IS_RUNNING(src))
		if(is_drowsy())
			. += 6