/*
 * Listen and Repeat
 *
 * Lets any item 'parrot' player speech back to them. Formerly talking crystals.
 * Every word that the item hears is remembered along with the words that have come after it, which are then used to make up sentences.
 *
 * Nothing passes speech to hear_message() yet, so these currently stay silent.
 */
/datum/component/listen_and_repeat
	VAR_PRIVATE/can_speak // If FALSE, the item listens but never says anything.

	VAR_PRIVATE/list/heard_words = list() // Every word that's been heard, mapped to a list of the words that have followed it.
	VAR_PRIVATE/next_speech_time = 0 // The earliest world.time that the item can next speak by itself.

/datum/component/listen_and_repeat/initialise(can_speak = FALSE)
	. = ..()
	if(!isitem(parent_datum))
		. = FALSE
		CRASH("A listen and repeat component was added to a non-item: [parent_datum.type]!")

	src.can_speak = can_speak
	if(can_speak)
		START_PROCESSING(PCobj, src)

/datum/component/listen_and_repeat/Destroy()
	if(can_speak)
		STOP_PROCESSING(PCobj, src)
	return ..()

/datum/component/listen_and_repeat/proc/process()
	if(prob(10) && world.time >= next_speech_time && length(heard_words))
		speak()

/datum/component/listen_and_repeat/proc/can_speak()
	return can_speak

// Called when the item hears somebody say something.
/datum/component/listen_and_repeat/proc/hear_message(message)
	if(can_speak)
		// Ignores anything out of character, and single words.
		if(findtext(message, "((") || findtext(message, "))") || !findtext(message, " "))
			return

		var/list/words = splittext(message, " ")
		for(var/i in 1 to length(words))
			if(length(heard_words) > 20 + rand(10, 20))
				heard_words.Remove(heard_words[1])
			var/word = lowertext(words[i])
			if(isnull(heard_words[word]))
				heard_words[word] = list()
			if(i < length(words)) // Nothing follows the last word.
				heard_words[word] += lowertext(words[i + 1])

		if(!rand(0, 5))
			spawn(2)
				speak(pick(words))

	if(prob(30))
		var/obj/item/parent = parent_datum
		for(var/mob/viewer in viewers(parent))
			viewer.show_message(SPAN_INFO("[parent] hums for bit then stops..."), 1)

// Makes up a sentence and says it, starting with the provided word if there is one.
/datum/component/listen_and_repeat/proc/speak(first_word = null)
	if(GC_DESTROYED(src))
		return

	var/word = first_word || pick(heard_words)
	var/message = capitalize(word)
	var/ending = "."
	if(message in list("What", "Who", "How", "Why", "Are"))
		ending = "?"
	else if(!rand(0, 10))
		ending = "!"

	word = lowertext(word)
	for(var/i in 0 to rand(max(5, length(heard_words) / 2)) + 3)
		var/list/following_words = heard_words[word]
		word = pick(length(following_words) ? following_words : heard_words)
		message += " [word]"
	message += ending

	var/obj/item/parent = parent_datum
	var/list/listeners = viewers(parent)
	for(var/mob/M in GLOBL.mob_list)
		if(isnull(M.client) || isnewplayer(M))
			continue // Skips monkeys and leavers.
		if(M.stat == DEAD && M.client.prefs.toggles & CHAT_GHOSTEARS)
			listeners |= M

	for(var/mob/M in listeners)
		to_chat(M, "<b>[parent]</b> reverberates, \blue\"[message]\"")
	next_speech_time = world.time + rand(30 SECONDS, 80 SECONDS)