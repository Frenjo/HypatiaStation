// Only an MMI can beep, and nobody outside of it could see a message that came from us.
/mob/living/brain/show_death_message()
	if(!isMMI(container))
		return
	var/turf/T = GET_TURF(container)
	T?.visible_message("<b>\The [name]</b> [get_death_message()]")

/mob/living/brain/death(gibbed)
	. = ..()
	if(!.)
		return

	if(!isMMI(container))
		if(timeofhostdeath) // Taking us out of a body doesn't restart our wait to respawn.
			timeofdeath = timeofhostdeath
	else if(!gibbed)
		container.icon_state = "mmi_dead"

/mob/living/brain/gib()
	if(isMMI(container))
		qdel(container)//Gets rid of the MMI if there is one
	if(loc)
		if(istype(loc, /obj/item/organ/internal/brain))
			qdel(loc)//Gets rid of the brain item

	..(null, 1)