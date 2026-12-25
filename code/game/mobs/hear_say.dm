// At minimum every mob has a hear_say proc.
/mob/proc/hear_say(message, verbage = "says", decl/language/language = null, alt_name = "", italics = 0, mob/speaker = null)
	if(!can_hear_message(message))
		return

	var/style = "body"
	message = get_understood_message(message, language, speaker)
	if(language)
		verbage = language.get_speech_verb(speaker)
		style = language.colour

	var/speaker_name = speaker.name
	if(ishuman(speaker))
		var/mob/living/carbon/human/H = speaker
		speaker_name = H.GetVoice()

	if(italics)
		message = "<i>[message]</i>"

	var/track = null
	if(isghost(src))
		if(italics && client.prefs.toggles & CHAT_GHOSTRADIO)
			return
		if(speaker_name != speaker.real_name && speaker.real_name)
			speaker_name = "[speaker.real_name] ([speaker_name])"
		track = "(<a href='byond://?src=\ref[src];track=\ref[speaker]'>follow</a>) "
		if(client.prefs.toggles & CHAT_GHOSTEARS && (speaker in view(src)))
			message = "<b>[message]</b>"

	if(is_deaf())
		if(speaker == src)
			to_chat(src, SPAN_WARNING("You cannot hear yourself speak!"))
		else
			to_chat(src, "<span class='name'>[speaker_name]</span>[alt_name] talks but you cannot hear \him.")
	else
		to_chat(src, "<span class='game say'><span class='name'>[speaker_name]</span>[alt_name] [track][verbage], <span class='message'><span class='[style]'>\"[message]\"</span></span></span>")


/mob/proc/hear_radio(message, verbage = "says", decl/language/language = null, part_a, part_b, mob/speaker = null, hard_to_hear = 0, vname = "")
	if(!can_hear_message(message))
		return

	var/track = null

	var/style = "body"
	message = get_understood_message(message, language, speaker)
	if(language)
		verbage = language.get_speech_verb(speaker)
		style = language.colour

	if(hard_to_hear)
		message = stars(message)

	var/speaker_name = vname ? vname : speaker.name

	if(ishuman(speaker))
		var/mob/living/carbon/human/H = speaker
		if(H.voice)
			speaker_name = H.voice

	if(hard_to_hear)
		speaker_name = "unknown"

	if(isAI(src) && !hard_to_hear)
		var/jobname // the mob's "job"
		if(ishuman(speaker))
			var/mob/living/carbon/human/H = speaker
			jobname = H.get_assignment()
		else if(iscarbon(speaker)) // Nonhuman carbon mob
			jobname = "No id"
		else if(isAI(speaker))
			jobname = "AI"
		else if(isrobot(speaker))
			jobname = "Robot"
		else if(ispAI(speaker))
			jobname = "Personal AI"
		else
			jobname = "Unknown"

		track = "<a href='byond://?src=\ref[src];track=\ref[speaker]'>[speaker_name] ([jobname])</a>"

	if(isghost(src))
		if(speaker_name != speaker.real_name && !isAI(speaker)) //Announce computer and various stuff that broadcasts doesn't use it's real name but AI's can't pretend to be other mobs.
			speaker_name = "[speaker.real_name] ([speaker_name])"
		track = "[speaker_name] (<a href='byond://?src=\ref[src];track=\ref[speaker]'>follow</a>)"

	if(is_deaf())
		if(prob(20))
			to_chat(src, SPAN_WARNING("You feel your headset vibrate but can hear nothing from it!"))
	else if(track)
		to_chat(src, "[part_a][track][part_b][verbage], <span class=\"[style]\">\"[message]\"</span></span></span>")
	else
		to_chat(src, "[part_a][speaker_name][part_b][verbage], <span class=\"[style]\">\"[message]\"</span></span></span>")

// Returns TRUE if we're awake enough to properly hear something. If we're asleep, then we might still hear parts of it.
/mob/proc/can_hear_message(message)
	if(!client)
		return FALSE

	if(is_sleeping() || stat == UNCONSCIOUS)
		hear_sleep(message)
		return FALSE

	return TRUE

// Returns what a message sounds like to us, which is garbled if we don't understand it.
/mob/proc/get_understood_message(message, decl/language/language, mob/speaker)
	if(say_understands(speaker, language))
		return message
	if(issimple(speaker))
		var/mob/living/simple/S = speaker
		return pick(S.speak)
	return language ? language.scramble(message) : stars(message)

/mob/proc/hear_sleep(message)
	var/heard = ""

	if(prob(15))
		var/list/punctuation = list(",", "!", ".", ";", "?")
		var/list/messages = splittext(message, " ")
		var/R = rand(1, length(messages))
		var/heardword = messages[R]
		if(copytext(heardword, 1, 1) in punctuation)
			heardword = copytext(heardword, 2)
		if(copytext(heardword, -1) in punctuation)
			heardword = copytext(heardword, 1, length(heardword))
		heard = "<span class = 'game_say'>...You hear something about...[heardword]</span>"

	else
		heard = "<span class = 'game_say'>...<i>You almost hear someone talking</i>...</span>"

	to_chat(src, heard)