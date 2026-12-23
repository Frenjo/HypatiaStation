// DRONE ABILITIES
/mob/living/silicon/robot/drone/verb/set_mail_tag()
	set name = "Set Mail Tag"
	set desc = "Tag yourself for delivery through the disposals system."
	set category = "Drone"

	var/tag = input(src, "Select the desired destination.", "Set Mail Tag", null) as null|anything in GLOBL.tagger_locations
	if(isnull(tag) || GLOBL.tagger_locations[tag])
		mail_destination = 0
		return

	to_chat(src, SPAN_INFO("You configure your internal beacon, tagging yourself for delivery to '[tag]'."))
	mail_destination = GLOBL.tagger_locations.Find(tag)

	//Auto flush if we use this verb inside a disposal chute.
	var/obj/machinery/disposal/D = src.loc
	if(istype(D))
		to_chat(src, SPAN_INFO("\The [D] acknowledges your signal."))
		D.flush_count = D.flush_every_ticks