/mob/living/Logout()
	..()
	if(mind)
		if(!key)	//key and mind have become seperated.
			mind.active = FALSE	//This is to stop say, a mind.transfer_to call on a corpse causing a ghost to re-enter its body.
		if(!immune_to_ssd && mind.active)
			Sleeping(2)	//This causes instant sleep, but does not prolong it. See stays_asleep() for furthering SSD.