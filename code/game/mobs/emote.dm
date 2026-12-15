/mob/proc/emote(act, type, message)
	if(act == "me")
		return custom_emote(type, message)

// Logs an emote and shows it to distant ghosts with ghost sight enabled.
// This only happens for mobs with a player, otherwise both would be flooded by monkeys, slimes and simple mobs.
/mob/proc/relay_emote(message)
	if(isnull(client))
		return

	log_emote("[name]/[key] : [message]")
	var/list/nearby = viewers(src, null)
	for_no_type_check(var/mob/M, GLOBL.dead_mob_list)
		if(isnull(M.client) || isnewplayer(M))
			continue // Skip leavers and new players.
		if(M.stat == DEAD && (M.client.prefs.toggles & CHAT_GHOSTSIGHT) && !(M in nearby))
			to_chat(M, message)

// All mobs should have custom emote, really..
/mob/proc/custom_emote(m_type = EMOTE_VISIBLE, message = null)
	if(stat || !use_me && usr == src)
		if(usr == src)
			to_chat(src, "You are unable to emote.")
		return

	if(m_type == EMOTE_AUDIBLE && istype(wear_mask, /obj/item/clothing/mask/muzzle))
		return

	if(!message)
		message = copytext(sanitize(input(src, "Choose an emote to display.") as text | null), 1, MAX_MESSAGE_LEN)
		if(!message)
			return

	message = "<B>\The [src]</B> [message]"
	relay_emote(message)

	// Visible emotes are sent to anyone in view of the mob.
	if(m_type & EMOTE_VISIBLE)
		var/list/can_see = get_mobs_in_view(1, src) // Allows silicon & mmi mobs carried around to see the emotes of the person carrying them around.
		can_see |= viewers(src, null)
		for(var/mob/O in can_see)
			O.show_message(message, m_type)

	// Audible emotes are sent to anyone in hear range
	// of the *LOCATION* -- this is important for pAIs to be heard
	else if(m_type & EMOTE_AUDIBLE)
		for(var/mob/O in get_mobs_in_view(7, src))
			O.show_message(message, m_type)
