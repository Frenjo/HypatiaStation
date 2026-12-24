//Lallander was here
/mob/living/carbon/human/whisper(message as text)
	var/alt_name = ""

	if(say_disabled)
		FEEDBACK_SPEECH_ADMIN_DISABLED(usr) // This is here to try to identify lag problems.
		return

	log_whisper("[src.name]/[src.key] : [message]")

	if(src.client)
		if(src.client.prefs.muted & MUTE_IC)
			to_chat(src, SPAN_WARNING("You cannot whisper (muted)."))
			return
		if(src.client.handle_spam_prevention(message,MUTE_IC))
			return

	if(src.stat == DEAD)
		return src.say_dead(message)

	if(src.stat)
		return

	message =  trim(copytext(sanitize(message), 1, MAX_MESSAGE_LEN))	//made consistent with say

	if(name != GetVoice())
		alt_name = "(as [get_id_name("Unknown")])"

	//parse the language code and consume it
	var/decl/language/speaking = parse_language(message)
	if(speaking)
		message = copytext(message, 3)
	else
		speaking = get_default_language()

	// This is already done by handle_speech_problems() if we're whispering through say().
	if(is_stuttering())
		message = stutter(message)

	whisper_say(message, speaking, alt_name)


//This is used by both the whisper verb and human/say() to handle whispering
/mob/living/carbon/human/proc/whisper_say(message, decl/language/speaking = null, alt_name = "", verbage = "whispers")
	var/message_range = 1
	var/eavesdropping_range = 2
	var/watching_range = 5
	var/italics = 1

	if(speaking)
		verbage = speaking.get_speech_verb(src) + pick(" quietly", " softly")

	message = capitalize(trim(message))

	//TODO: handle_speech_problems for silent
	if(!message || is_silenced() || miming)
		return

	// Mute disability
	//TODO: handle_speech_problems
	if(has_trait(/decl/trait/mute))
		return

	//TODO: handle_speech_problems
	if(istype(src.wear_mask, /obj/item/clothing/mask/muzzle))
		return

	//looks like this only appears in whisper. Should it be elsewhere as well? Maybe handle_speech_problems?
	var/obj/item/clothing/mask/gas/voice/ninja/ninja_mask = wear_mask
	if(istype(ninja_mask) && !ninja_mask.is_mimicking())
		message = ninja_mask.garble_message(message)

	var/list/listening = hearers(message_range, src)
	listening |= src

	//ghosts
	for_no_type_check(var/mob/M, GLOBL.dead_mob_list)	//does this include players who joined as observers as well?
		if(!(M.client))
			continue
		if(M.stat == DEAD && M.client && (M.client.prefs.toggles & CHAT_GHOSTEARS))
			listening |= M

	//Pass whispers on to anything inside the immediate listeners.
	for(var/mob/L in listening)
		for(var/mob/C in L.contents)
			if(isliving(C))
				listening += C

	//pass on the message to objects that can hear us.
	for(var/obj/O in view(message_range, src))
		spawn(0)
			if(O)
				O.hear_talk(src, message, verbage, speaking, alt_name, italics)

	var/list/eavesdropping = hearers(eavesdropping_range, src)
	eavesdropping -= src
	eavesdropping -= listening

	var/list/watching  = hearers(watching_range, src)
	watching  -= src
	watching  -= listening
	watching  -= eavesdropping

	//now mobs
	var/speech_bubble_test = say_test(message)
	var/image/speech_bubble = image('icons/hud/talk.dmi',src,"h[speech_bubble_test]")
	QDEL_IN(speech_bubble, 3 SECONDS)

	for(var/mob/M in listening)
		M << speech_bubble
		M.hear_say(message, verbage, speaking, alt_name, italics, src)

	if(length(eavesdropping))
		var/new_message = stars(message)	//hopefully passing the message twice through stars() won't hurt... I guess if you already don't understand the language, when they speak it too quietly to hear normally you would be able to catch even less.
		for(var/mob/M in eavesdropping)
			M << speech_bubble
			M.hear_say(new_message, verbage, speaking, alt_name, italics, src)

	if(length(watching))
		var/rendered = "<span class='game say'><span class='name'>[src.name]</span> whispers something.</span>"
		for(var/mob/M in watching)
			M.show_message(rendered, 2)