/*
 * Decl based languages.
 *
 * Easily editable and modular.
 */
/decl/language
	var/name = "an unknown language"	// Fluff name of language if any.
	var/desc = "A language."			// Short description for 'Check Languages'.
	var/speech_verb = "says"			// 'says', 'hisses', 'farts'.
	var/colour = "body"					// CSS style to use for strings in this language.
	var/key = "x"						// Character used to speak in language eg. :o for Soghun.
	// Stores language-specific bitflag values.
	// Overridden on subtypes and checked with the HAS_LANGUAGE_FLAGS(LANGUAGE, FLAGS) macro.
	var/flags
	var/native							// If set, non-native speakers will have trouble speaking.
	var/machine_understands = TRUE		// Whether silicons can understand this without knowing it.

	var/list/syllables					// What this sounds like to anybody who doesn't understand it, or null to replace the letters with asterisks.
	var/space_chance = 0				// The percentage chance of there being a space between two syllables of the same word.
	VAR_PRIVATE/list/scrambled_words = list()	// What each word has been turned into, so that they always sound the same.

/decl/language/proc/broadcast(mob/living/speaker, message, speaker_mask)
	log_say("[key_name(speaker)] : ([name]) [message]")

	for_no_type_check(var/mob/player, GLOBL.player_list)
		var/understood = FALSE
		if(istype(player, /mob/dead))
			understood = TRUE
		else if(src in player.languages)
			understood = TRUE

		if(understood)
			if(!speaker_mask)
				speaker_mask = speaker.name
			to_chat(player, "<i><span class='game say'>[name], <span class='name'>[speaker_mask]</span> <span class='message'>[speech_verb], \"<span class='[colour]'>[message]</span><span class='message'>\"</span></span></i>")

// Returns the verb that's used when the speaker says something in this language.
/decl/language/proc/get_speech_verb(mob/speaker)
	return speech_verb

// Returns what a message sounds like to something that records it. Machines understand most languages, but not all of them.
/decl/language/proc/get_recorded_text(message)
	return machine_understands ? message : scramble(message)

// Returns what a message sounds like to somebody who doesn't understand this language.
/decl/language/proc/scramble(message)
	if(!length(syllables))
		return stars(message)

	var/list/words = list()
	for(var/word in splittext(message, " "))
		if(length(word))
			words.Add(scramble_word(word))
	return jointext(words, " ")

// Turns a word into syllables of roughly the same length, and keeps its capitals and any punctuation at the end.
/decl/language/proc/scramble_word(word)
	word = html_decode(word) // Otherwise things like apostrophes would count as several letters.
	var/last_letter = length_char(word)
	while(last_letter > 0 && (copytext_char(word, last_letter, last_letter + 1) in list(".", ",", "!", "?")))
		last_letter--
	if(last_letter == 0) // There's only punctuation.
		return word

	var/punctuation = copytext_char(word, last_letter + 1)
	word = copytext_char(word, 1, last_letter + 1)
	var/key = lowertext(word)
	if(isnull(scrambled_words[key]))
		if(length(scrambled_words) >= 1000)
			scrambled_words.Cut(1, 2) // Forgets the oldest one.
		var/new_word = ""
		while(length_char(new_word) < length_char(word))
			if(length(new_word) && prob(space_chance))
				new_word += " "
			new_word += pick(syllables)
		scrambled_words[key] = new_word

	. = scrambled_words[key]
	if(word != key)
		. = (length_char(word) > 1 && word == uppertext(word)) ? uppertext(.) : capitalize(.)
	. += punctuation