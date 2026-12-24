/*
 * Broadcast languages.
 */
/decl/language/xenos
	name = "Hivemind"
	desc = "Xenomorphs have the strange ability to commune over a psychic hivemind."
	speech_verb = "hisses"
	colour = "alien"
	key = "a"
	flags = LANGUAGE_FLAG_RESTRICTED | LANGUAGE_FLAG_HIVEMIND

/decl/language/ling
	name = "Changeling"
	desc = "Although they are normally wary and suspicious of each other, changelings can commune over a distance."
	speech_verb = "says"
	colour = "changeling"
	key = "g"
	flags = LANGUAGE_FLAG_RESTRICTED | LANGUAGE_FLAG_HIVEMIND

/decl/language/ling/broadcast(mob/living/speaker, message, speaker_mask)
	if(speaker.mind?.changeling)
		..(speaker, message, speaker.mind.changeling.changelingID)
	else
		..(speaker, message)

/decl/language/binary
	name = "Robot Talk"
	desc = "Most human stations support free-use communications protocols and routing hubs for synthetic use."
	speech_verb = "transmits"
	colour = "say_quote"
	key = "b"
	flags = LANGUAGE_FLAG_RESTRICTED | LANGUAGE_FLAG_HIVEMIND

	var/drone_only

// Returns TRUE if the provided mob can speak on this channel.
/decl/language/binary/proc/can_transmit(mob/living/speaker)
	return speaker.binarycheck()

// Returns TRUE if the listener can hear the speaker on this channel.
/decl/language/binary/proc/can_receive(mob/living/listener, mob/living/speaker)
	return isAI(listener) || listener.binarycheck()

/decl/language/binary/broadcast(mob/living/speaker, message, speaker_mask)
	if(!can_transmit(speaker))
		to_chat(speaker, SPAN_WARNING("You can't reach anybody through [lowertext(name)] at the moment."))
		return
	if(isnull(message))
		return

	var/message_start = "<i><span class='game say'>[name], <span class='name'>[speaker.name]</span>"
	var/message_body = "<span class='message'>[speaker.say_quote(message)], \"[message]\"</span></span></i>"

	for_no_type_check(var/mob/M, GLOBL.dead_mob_list)
		if(!isnewplayer(M) && !isbrain(M)) //No meta-evesdropping
			M.show_message("[message_start] [message_body]", 2)

	for_no_type_check(var/mob/living/S, GLOBL.living_mob_list)
		if(drone_only && !isdrone(S))
			continue
		if(!can_receive(S, speaker))
			continue
		var/listener_message_start = message_start
		if(isAI(S))
			listener_message_start = "<i><span class='game say'>[name], <a href='byond://?src=\ref[S];track2=\ref[S];track=\ref[speaker];trackname=[html_encode(speaker.name)]'><span class='name'>[speaker.name]</span></a>"

		S.show_message("[listener_message_start] [message_body]", 2)

	beep_beside(speaker)

// Anybody beside the speaker who can't use this channel only hears them beep.
/decl/language/binary/proc/beep_beside(mob/living/speaker)
	var/list/listening = hearers(1, speaker)
	listening.Remove(speaker)

	for(var/mob/living/M in listening)
		if(issilicon(M) || M.binarycheck())
			continue
		M.show_message("<i><span class='game say'><span class='name'>synthesised voice</span> <span class='message'>beeps, \"beep beep beep\"</span></span></i>",2)

/decl/language/binary/drone
	name = "Drone Talk"
	desc = "A heavily encoded damage control coordination stream."
	key = "d"

	drone_only = TRUE