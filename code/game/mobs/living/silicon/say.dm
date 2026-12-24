/mob/living/silicon/say_quote(text)
	var/ending = copytext(text, length(text))

	if(ending == "?")
		return "queries"
	else if(ending == "!")
		return "declares"

	return "states"

// We understand all of these, in almost any language.
/mob/living/silicon/say_understands(mob/other, decl/language/speaking = null)
	if(ishuman(other) && (isnull(speaking) ? !other.is_lesser_form() : speaking.machine_understands))
		return TRUE
	if(issilicon(other))
		return TRUE
	if(isbrain(other))
		return TRUE
	return ..()

/mob/living/silicon/say(message)
	if(!message)
		return

	if(isnotnull(client))
		if(client.prefs.muted & MUTE_IC)
			FEEDBACK_IC_MUTED(src)
			return
		if(client.handle_spam_prevention(message, MUTE_IC))
			return

	message = trim(copytext(sanitize(message), 1, MAX_MESSAGE_LEN))

	if(stat == DEAD)
		return say_dead(message)

	if(copytext(message, 1, 2) == "*")
		return emote(copytext(message, 2))

	//Must be concious to speak
	if(stat)
		return

	var/verbage = say_quote(message)

	//parse radio key and consume it
	var/message_mode = parse_message_mode(message, "general")
	if(message_mode)
		if(message_mode == "general")
			message = trim(copytext(message, 2))
		else
			message = trim(copytext_char(message, 3))

	//parse language key and consume it
	var/decl/language/speaking = parse_language(message)
	if(isnotnull(speaking))
		verbage = speaking.speech_verb
		message = copytext(message, 3)
		if(HAS_LANGUAGE_FLAGS(speaking, LANGUAGE_FLAG_HIVEMIND))
			speaking.broadcast(src, trim(message))
			return

	// Currently used by drones.
	if(local_transmit)
		var/list/listeners = hearers(5, src)
		listeners |= src

		for(var/mob/living/silicon/D in listeners)
			if(isnotnull(D.client) && istype(D, type))
				to_chat(D, "<b>[src]</b> transmits, \"[message]\"")

		for_no_type_check(var/mob/M, GLOBL.player_list)
			if(isnewplayer(M))
				continue
			else if(M.stat == DEAD && M.client.prefs.toggles & CHAT_GHOSTEARS)
				if(isnotnull(M.client))
					to_chat(M, "<b>[src]</b> transmits, \"[message]\"")
		return

	if(message_mode && handle_message_mode(message, message_mode, verbage, speaking))
		return

	return ..(message, speaking, verbage)

// Sends a message to wherever its radio key says that it should go.
// Returns TRUE if it's been handled, or FALSE if it should just be said out loud.
/mob/living/silicon/proc/handle_message_mode(message, message_mode, verbage, decl/language/speaking)
	if(message_mode != "general" && message_mode != "department" && !(message_mode in GLOBL.radio_channels))
		return FALSE

	if(isnotnull(radio))
		log_say("[key_name(src)] : [message]")
		radio.talk_into(src, message, message_mode == "general" ? null : message_mode, verbage, speaking)
	return TRUE