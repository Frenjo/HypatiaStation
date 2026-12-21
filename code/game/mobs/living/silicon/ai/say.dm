/mob/living/silicon/ai/say(message)
	if(isnotnull(parent) && istype(parent) && parent.stat != DEAD)
		parent.say(message)
		return
		//If there is a defined "parent" AI, it is actually an AI, and it is alive, anything the AI tries to say is said by the parent instead.
	..(message)

// AIs talk through holopads, they can't use the radio like this yet.
/mob/living/silicon/ai/handle_message_mode(message, message_mode, verbage, decl/language/speaking)
	if(message_mode == "department")
		holopad_talk(message)
		return TRUE
	if(message_mode == "general")
		to_chat(src, "Yeah, not yet, sorry...")
		return TRUE
	if(message_mode in GLOBL.radio_channels)
		to_chat(src, "You don't have this function yet, I'm working on it...")
		return TRUE
	return FALSE

//For holopads only. Usable by AI.
/mob/living/silicon/ai/proc/holopad_talk(message)
	log_say("[key_name(src)] : [message]")

	message = trim(message)

	if(!message)
		return

	var/obj/machinery/hologram/holopad/T = current
	if(istype(T) && T.hologram && T.master == src)//If there is a hologram and its master is the user.
		var/verbage = say_quote(message)

		//Human-like, sorta, heard by those who understand humans.
		var/rendered_a = "<span class='game say'><span class='name'>[verbage]</span> <span class='message'>[message]</span></span>"

		//Speach distorted, heard by those who do not understand AIs.
		var/message_stars = stars(message)
		var/rendered_b = "<span class='game say'><span class='name'>[voice_name]</span> [verbage], <span class='message'>\"[message_stars]\"</span></span>"

		to_chat(src, "<i><span class='game say'>Holopad transmitted, <span class='name'>[real_name]</span> [verbage], <span class='message'>[message]</span></span></i>") // The AI can "hear" its own message.

		for(var/mob/M in hearers(T.loc))//The location is the object, default distance.
			if(M.say_understands(src))//If they understand AI speak. Humans and the like will be able to.
				M.show_message(rendered_a, 2)
			else//If they do not.
				M.show_message(rendered_b, 2)
		/*Radios "filter out" this conversation channel so we don't need to account for them.
		This is another way of saying that we won't bother dealing with them.*/
	else
		to_chat(src, "No holopad connected.")

var/announcing_vox = 0 // Stores the time of the last announcement
var/const/VOX_CHANNEL = 200
var/const/VOX_DELAY = 100 // 10 seconds
#define VOX_PATH "sound/vox/"

/mob/living/silicon/ai/verb/announcement_help()
	set category = PANEL_AI_COMMANDS
	set name = "Announcement Help"
	set desc = "Display a list of vocal words to announce to the crew."

	var/dat = "Here is a list of words you can type into the 'Announcement' button to create sentences to vocally announce to everyone on the same level at you.<BR> \
	<UL><LI>You can also click on the word to preview it.</LI>\
	<LI>You can only say 30 words for every announcement.</LI>\
	<LI>Do not use punctuation as you would normally, if you want a pause you can use the full stop and comma characters by separating them with spaces, like so: 'Alpha . Test , Bravo'.</LI></UL>\
	<font class='bad'>WARNING:</font><BR>Misuse of the announcement system will get you job banned.<HR>"

	var/index = 0
	var/list/vox_words = flist(VOX_PATH) // flist will return a list of strings with all the files in the path
	for(var/word in vox_words)
		index++
		var/stripped_word = copytext(word, 1, length(word) - 3) // Remove the .wav
		dat += "<A href='byond://?src=\ref[src];say_word=[stripped_word]'>[capitalize(stripped_word)]</A>"
		if(index != length(vox_words))
			dat += " / "

	SHOW_BROWSER(src, dat, "window=announce_help;size=500x400")

/mob/living/silicon/ai/verb/announcement()
	set category = PANEL_AI_COMMANDS
	set name = "Announcement"
	set desc = "Create a vocal announcement by typing in the available words to create a sentence."

	if(announcing_vox > world.time)
		to_chat(src, SPAN_NOTICE("Please wait [round((announcing_vox - world.time) / 10)] seconds."))
		return

	var/message = input(src, "WARNING: Misuse of this verb can result in you being job banned. More help is available in 'Announcement Help'", "Announcement", src.last_announcement) as text

	last_announcement = message

	if(isnull(message) || announcing_vox > world.time)
		return

	var/list/words = splittext(trim(message), " ")
	var/list/incorrect_words = list()

	if(length(words) > 30)
		words.len = 30

	// Detect incorrect words which aren't .wav files.
	for(var/word in words)
		word = trim(word)
		if(!word)
			words -= word
			continue
		if(!vox_word_exists(word))
			incorrect_words += word

	if(length(incorrect_words))
		to_chat(src, SPAN_NOTICE("These words are not available on the announcement system: [english_list(incorrect_words)]."))
		return

	announcing_vox = world.time + VOX_DELAY

	log_game("[key_name_admin(src)] made a vocal announcement with the following message: [message].")

	for(var/word in words)
		play_vox_word(word, src.z, null)

/proc/play_vox_word(word, z_level, mob/only_listener)
	word = lowertext(word)

	if(vox_word_exists(word))
		var/sound_file = get_vox_file(word)
		var/sound/voice = sound(sound_file, wait = 1, channel = VOX_CHANNEL)
		voice.status = SOUND_STREAM

 		// If there is no single listener, broadcast to everyone in the same z level
		if(!only_listener)
			// Play voice for all mobs in the z level
			for_no_type_check(var/mob/M, GLOBL.player_list)
				if(isnotnull(M.client))
					if(GET_TURF_Z(M) == z_level)
						SOUND_TO(M, voice)
		else
			SOUND_TO(only_listener, voice)
		return TRUE
	return FALSE

/proc/vox_word_exists(word)
	return fexists("[VOX_PATH][word].wav")

/proc/get_vox_file(word)
	if(vox_word_exists(word))
		return file("[VOX_PATH][word].wav")

// Dynamically loading it has bad results with sounds overtaking each other, even with the wait variable.
// We send the file to the user when they login.
/client/proc/preload_vox()
	var/list/vox_files = flist(VOX_PATH)
	for(var/file in vox_files)
		// to_chat(src, "Downloading [file].")
		var/sound/S = sound("[VOX_PATH][file]")
		src << browse_rsc(S)

#undef VOX_PATH