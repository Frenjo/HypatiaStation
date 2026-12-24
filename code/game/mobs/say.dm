/mob/proc/say()
	return

/mob/verb/whisper()
	set category = null
	set name = "whisper"

/mob/verb/say_verb(message as text)
	set category = null
	set name = "say"

	if(say_disabled)
		FEEDBACK_SPEECH_ADMIN_DISABLED(usr) // This is here to try to identify lag problems.
		return
	usr.say(message)

/mob/verb/me_verb(message as text)
	set category = null
	set name = "me"

	if(say_disabled)
		FEEDBACK_SPEECH_ADMIN_DISABLED(usr) // This is here to try to identify lag problems.
		return

	message = trim(copytext(sanitize(message), 1, MAX_MESSAGE_LEN))

	if(use_me)
		usr.emote("me", usr.emote_type, message)
	else
		usr.emote(message)

/mob/proc/say_dead(message)
	var/name = src.real_name
	var/alt_name = ""

	if(say_disabled)
		FEEDBACK_SPEECH_ADMIN_DISABLED(usr) // This is here to try to identify lag problems.
		return

	if(isnull(client.holder))
		if(!CONFIG_GET(/decl/configuration_entry/dsay_allowed))
			to_chat(src, SPAN_WARNING("Deadchat is globally muted."))
			return

	if(isnotnull(client) && !(client.prefs.toggles & CHAT_DEAD))
		to_chat(usr, SPAN_WARNING("You have deadchat muted."))
		return

	if(mind?.name)
		name = "[mind.name]"
	else
		name = real_name
	if(name != real_name)
		alt_name = " (died as [real_name])"

	message = src.say_quote(message)
	var/rendered = "<span class='game deadsay'><span class='name'>[name]</span>[alt_name] <span class='message'>[message]</span></span>"

	for_no_type_check(var/mob/M, GLOBL.player_list)
		if(isnewplayer(M))
			continue
		if(isnull(M.client))
			continue
		var/chat_tag = create_chat_tag_icon("dead", M.client)
		if((M.client.holder?.rights & R_ADMIN|R_MOD) && (M.client.prefs.toggles & CHAT_DEAD)) // Show the message to admins/mods with deadchat toggled on
			to_chat(M, "[chat_tag] [rendered]")	//Admins can hear deadchat, if they choose to, no matter if they're blind/deaf or not.
		else if(M.stat == DEAD && (M.client.prefs.toggles & CHAT_DEAD)) // Show the message to regular ghosts with deadchat toggled on.
			M.show_message("[chat_tag] [rendered]", 2) //Takes into account blindness and such.

/mob/proc/say_understands_language(mob/other, decl/language/speaking = null)
	if(isnotnull(speaking)) // Language check.
		return universal_speak || (speaking in languages)

/mob/proc/say_understands(mob/other, decl/language/speaking = null)
	if(stat == DEAD) //Dead
		return TRUE

	//Universal speak makes everything understandable, for obvious reasons.
	else if(src.universal_speak || src.universal_understand)
		return TRUE

	//Languages are handled after.
	if(!speaking)
		if(!other)
			return TRUE
		if(other.universal_speak)
			return TRUE
		if(isAI(src) && ispAI(other))
			return TRUE
		if(speaks_like(other))
			return TRUE
		return FALSE

	//Language check.
	if(!(speaking in languages))
		return FALSE
	if(HAS_LANGUAGE_FLAGS(speaking, LANGUAGE_FLAG_NONVERBAL))
		if((has_trait(/decl/trait/blind) || blinded || stat) || !(other in view(src)))
			return FALSE
	return TRUE

// Returns TRUE if the other mob is similar enough to us that we can understand each other without a language.
/mob/proc/speaks_like(mob/other)
	return istype(other, type) || istype(src, other.type)

/mob/proc/say_quote(text, decl/language/speaking)
	if(!text)
		return "says, \"...\"";	//not the best solution, but it will stop a large number of runtimes. The cause is somewhere in the Tcomms code
		//tcomms code is still runtiming somewhere here
	var/ending = copytext(text, length(text))

	var/speech_verb = "says"
	var/speech_style = "body"

	if(isnotnull(speaking))
		speech_verb = speaking.get_speech_verb(src)
		speech_style = speaking.colour
	else if(length(speak_emote))
		speech_verb = pick(speak_emote)
	else if(is_stuttering())
		speech_verb = "stammers"
	else if(is_slurring())
		speech_verb = "slurrs"
	else if(ending == "?")
		speech_verb = "asks"
	else if(ending == "!")
		speech_verb = "exclaims"
	else if(isliving(src))
		var/mob/living/L = src
		if(L.getBrainLoss() >= 60)
			speech_verb = "gibbers"

	return "<span class='say_quote'>[speech_verb],</span> \"<span class='[speech_style]'>[text]</span>\""

/mob/proc/get_ear()
	// returns an atom representing a location on the map from which this
	// mob can hear things

	// should be overloaded for all mobs whose "ear" is separate from their "mob"

	return GET_TURF(src)

/mob/proc/say_test(text)
	var/ending = copytext(text, length(text))
	if(ending == "?")
		return "1"
	else if(ending == "!")
		return "2"
	return "0"

//parses the message mode code (e.g. :h, :w) from text, such as that supplied to say.
//returns the message mode string or null for no message mode.
//standard mode is the mode returned for the special ';' radio code.
/mob/proc/parse_message_mode(message, standard_mode = "headset")
	if(length(message) >= 1 && copytext(message, 1, 2) == ";")
		return standard_mode

	if(length(message) >= 2)
		var/channel_prefix = copytext_char(message, 1, 3) // Russian letters are more than one byte.
		return GLOBL.department_radio_keys[channel_prefix]

	return null

//parses the language code (e.g. :j) from text, such as that supplied to say.
//returns the language object only if the code corresponds to a language that src can speak, otherwise null.
/mob/proc/parse_language(message)
	if(length(message) >= 2)
		var/language_prefix = lowertext(copytext(message, 1, 3))
		var/language_type = GLOBL.language_keys[language_prefix]
		if(isnull(language_type))
			return null
		var/decl/language/L = GET_DECL_INSTANCE(language_type)
		if(can_speak(L))
			return L
	return null