/mob/living/silicon/ai/death(gibbed)
	if(stat == DEAD)
		return

	return_from_shell("Your connection to your shell has been lost due to critical system failure!")

	if(custom_sprite)//check for custom AI sprite, defaulting to blue screen if no.
		icon_state = "[ckey]-ai-crash"

	eyeobj?.setLoc(GET_TURF(src))

	global.PCemergency?.check_communications(src)

	if(explosive)
		spawn(10)
			explosion(src.loc, 3, 6, 12, 15)

	var/obj/machinery/computer/communications/comms = pick(GLOBL.communications_consoles) // Change status.
	comms?.post_status("ai_emotion", "BSOD")
	if(istype(loc, /obj/item/aicard))
		loc.icon_state = "aicard-404"

	tod = worldtime2text() //weasellos time of death patch
	mind?.store_memory("Time of death: [tod]", 0)

	return ..(gibbed)