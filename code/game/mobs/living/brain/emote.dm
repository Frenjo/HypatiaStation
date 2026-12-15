/mob/living/brain/get_emote_paths()
	return ..() + list(
		/decl/emote/blink, /decl/emote/brain/alarm, /decl/emote/brain/alert,
		/decl/emote/brain/beep, /decl/emote/brain/boop, /decl/emote/brain/flash,
		/decl/emote/brain/notice, /decl/emote/brain/whistle
	)

/mob/living/brain/emote(act, message_type = EMOTE_VISIBLE, message = null)
	if(!istype(container, /obj/item/mmi)) // No MMI, no emotes.
		return FALSE
	return ..()
