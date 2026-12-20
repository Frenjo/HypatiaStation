/datum/song
	var/name = "Untitled"
	var/list/lines = list()
	var/tempo = 5

/*
 * Musical Instrument
 *
 * Lets somebody write or import a song in a window, which the parent then plays.
 * Each type of instrument has its own subtype, which is next to the instrument itself.
 */
/datum/component/musical_instrument
	VAR_PROTECTED/instrument_name // The title of the window. The lowercase version of this is also the window's id.

	VAR_PRIVATE/datum/song/song = null
	VAR_PRIVATE/playing = FALSE
	VAR_PRIVATE/performance = 0 // Goes up each time a song is played, so that an old play_song() knows to stop.
	VAR_PRIVATE/repeats = 0 // How many more times the song will play.

	VAR_PRIVATE/showing_editor = TRUE
	VAR_PRIVATE/showing_help = FALSE

/datum/component/musical_instrument/initialise()
	. = ..()
	if(!isobj(parent_datum))
		. = FALSE
		CRASH("A musical instrument component was added to a non-object: [parent_datum.type]!")

// Returns the sound file for a note such as "C#4", or null if the instrument can't play it.
// These are all written out because BYOND only builds sounds into the game if they're in single quotes.
/datum/component/musical_instrument/proc/get_note_sound(note)
	return null

// Plays the sound of a single note to everybody who can hear it.
/datum/component/musical_instrument/proc/play_sound(turf/source, note_sound)
	SOUND_TO(hearers(15, source), note_sound)

// Returns TRUE if the instrument is somewhere that it can be played.
/datum/component/musical_instrument/proc/can_play()
	return !GC_DESTROYED(src)

/datum/component/musical_instrument/proc/play_song()
	set waitfor = FALSE

	if(playing)
		return
	playing = TRUE
	var/this_performance = ++performance

	do
		// Accidentals and octaves are remembered for each note from A to G.
		var/list/octaves = list("3", "3", "3", "3", "3", "3", "3")
		var/list/accidentals = list("n", "n", "n", "n", "n", "n", "n")

		for(var/line in song.lines)
			for(var/beat in splittext(lowertext(line), ","))
				var/list/chord = splittext(beat, "/")
				var/list/notes = length(chord) ? splittext(chord[1], "-") : null // Splitting an empty chord gives an empty list, which is just a pause.
				for(var/note in notes)
					if(!can_play())
						playing = FALSE
						return
					if(!length(note))
						continue
					var/note_index = text2ascii(note) - 96
					if(note_index < 1 || note_index > 7)
						continue

					for(var/i in 2 to length(note))
						var/character = copytext(note, i, i + 1)
						if(text2num(character))
							octaves[note_index] = character
						else if(character == "#" || character == "b" || character == "n")
							accidentals[note_index] = character
						else if(character == "s")
							accidentals[note_index] = "#" // So shift is never required.

					var/note_sound = get_note_sound("[uppertext(copytext(note, 1, 2))][accidentals[note_index]][octaves[note_index]]")
					if(isnotnull(note_sound))
						play_sound(GET_TURF(parent_datum), note_sound)

				if(length(chord) >= 2 && text2num(chord[2]))
					sleep(song.tempo / text2num(chord[2]))
				else
					sleep(song.tempo)
				if(!playing || performance != this_performance) // It was stopped, and could've been started again since.
					return

		if(repeats <= 0)
			break
		repeats-- // Infinite loops are baaaad.
	while(TRUE)
	playing = FALSE
	update_windows()

/*
 * Window
 */
/datum/component/musical_instrument/proc/open_window(mob/user)
	user.set_machine(parent_datum)
	var/window_id = lowertext(instrument_name)
	SHOW_BROWSER(user, get_window_contents(), "window=[window_id];size=700x300")
	onclose(user, window_id)

// Refreshes the window for everybody nearby who has it open.
/datum/component/musical_instrument/proc/update_windows()
	var/obj/parent = parent_datum
	if(isnull(parent))
		return
	for(var/mob/M in viewers(1, isturf(parent.loc) ? parent : parent.loc))
		if(isnotnull(M.client) && M.machine == parent && can_use(M))
			open_window(M)

/datum/component/musical_instrument/proc/get_window_contents()
	var/dat = "<HEAD><TITLE>[instrument_name]</TITLE></HEAD><BODY>"

	if(isnotnull(song))
		if(length(song.lines) && !playing)
			dat += "<A href='byond://?src=\ref[src];play=1'>Play Song</A><BR><BR>"
			dat += "<A href='byond://?src=\ref[src];repeat=1'>Repeat Song: [repeats] times.</A><BR><BR>"
		if(playing)
			dat += "<A href='byond://?src=\ref[src];stop=1'>Stop Playing</A><BR>"
			dat += "Repeats left: [repeats].<BR><BR>"
	if(!showing_editor)
		dat += "<A href='byond://?src=\ref[src];edit=2'>Show Editor</A><BR><BR>"
	else
		dat += "<A href='byond://?src=\ref[src];edit=1'>Hide Editor</A><BR>"
		dat += "<A href='byond://?src=\ref[src];newsong=1'>Start a New Song</A><BR>"
		dat += "<A href='byond://?src=\ref[src];import=1'>Import a Song</A><BR><BR>"
		if(isnotnull(song))
			var/calctempo = (10 / song.tempo) * 60
			dat += "Tempo : <A href='byond://?src=\ref[src];tempo=10'>-</A><A href='byond://?src=\ref[src];tempo=1'>-</A> [calctempo] BPM <A href='byond://?src=\ref[src];tempo=-1'>+</A><A href='byond://?src=\ref[src];tempo=-10'>+</A><BR><BR>"
			for(var/i in 1 to length(song.lines))
				dat += "Line [i]: [song.lines[i]] <A href='byond://?src=\ref[src];deleteline=[i]'>Delete Line</A> <A href='byond://?src=\ref[src];modifyline=[i]'>Modify Line</A><BR>"
			dat += "<A href='byond://?src=\ref[src];newline=1'>Add Line</A><BR><BR>"
		if(showing_help)
			dat += "<A href='byond://?src=\ref[src];help=1'>Hide Help</A><BR>"
			dat += {"
					Lines are a series of chords, separated by commas (,), each with notes seperated by hyphens (-).<br>
					Every note in a chord will play together, with chord timed by the tempo.<br>
					<br>
					Notes are played by the names of the note, and optionally, the accidental, and/or the octave number.<br>
					By default, every note is natural and in octave 3. Defining otherwise is remembered for each note.<br>
					Example: <i>C,D,E,F,G,A,B</i> will play a C major scale.<br>
					After a note has an accidental placed, it will be remembered: <i>C,C4,C,C3</i> is C3,C4,C4,C3</i><br>
					Chords can be played simply by seperating each note with a hyphon: <i>A-C#,Cn-E,E-G#,Gn-B</i><br>
					A pause may be denoted by an empty chord: <i>C,E,,C,G</i><br>
					To make a chord be a different time, end it with /x, where the chord length will be length<br>
					defined by tempo / x: <i>C,G/2,E/4</i><br>
					Combined, an example is: <i>E-E4/4,/2,G#/8,B/8,E3-E4/4</i>
					<br>
					Lines may be up to 50 characters.<br>
					A song may only contain up to 50 lines.<br>
					"}
		else
			dat += "<A href='byond://?src=\ref[src];help=2'>Show Help</A><BR>"
	dat += "</BODY></HTML>"
	return dat

/*
 * Input
 */
// Returns TRUE if the user can press buttons in the window.
/datum/component/musical_instrument/proc/can_use(mob/user)
	return isliving(user) && !issilicon(user) && in_range(parent_datum, user) && user.canmove && !user.restrained()

/datum/component/musical_instrument/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(!can_use(user))
		CLOSE_BROWSER(user, "window=[lowertext(instrument_name)]")
		return FALSE

/datum/component/musical_instrument/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("newsong"))
		song = new /datum/song()
	else if(topic.has("import"))
		if(!import_song(user))
			return
	else if(topic.has("help"))
		showing_help = topic.get_num("help") - 1
	else if(topic.has("edit"))
		showing_editor = topic.get_num("edit") - 1
	else if(isnotnull(song) && !handle_song_topic(user, topic))
		return

	var/obj/parent = parent_datum
	parent?.add_fingerprint(user)
	update_windows()

// Handles every button that needs a song. Returns FALSE if nothing was changed.
/datum/component/musical_instrument/proc/handle_song_topic(mob/user, datum/topic_input/topic)
	if(topic.has("repeat")) // This is a number of repeats instead of a toggle to avoid infinite loops.
		if(playing)
			return FALSE // So that people can't keep adding to repeats. If they do it intentionally, it could result in the server crashing.
		repeats = round(clamp(input(user, "How many times do you want to repeat this piece? (max: 10)") as num | null, 0, 10))

	else if(topic.has("tempo"))
		song.tempo = max(song.tempo + round(topic.get_num("tempo")), 1)

	else if(topic.has("play"))
		play_song()

	else if(topic.has("newline"))
		var/line = input_line(user)
		if(!line || length(song.lines) > 50)
			return FALSE
		song.lines.Add(line)

	else if(topic.has("deleteline"))
		var/line_number = round(topic.get_num("deleteline"))
		if(line_number < 1 || line_number > length(song.lines))
			return FALSE
		song.lines.Cut(line_number, line_number + 1)

	else if(topic.has("modifyline"))
		var/line_number = round(topic.get_num("modifyline"))
		if(line_number < 1 || line_number > length(song.lines))
			return FALSE
		var/line = input_line(user, song.lines[line_number])
		if(!line || line_number > length(song.lines)) // Lines could've been deleted in the meantime.
			return FALSE
		song.lines[line_number] = line

	else if(topic.has("stop"))
		playing = FALSE

	return TRUE

// Asks for a single line of a song. Returns null if it was cancelled.
/datum/component/musical_instrument/proc/input_line(mob/user, current_line = null)
	. = html_encode(input(user, "Enter your line: ", instrument_name, current_line) as text | null)
	if(length(.) > 50)
		. = copytext(., 1, 50)

// Asks for a whole song. Returns FALSE if nothing was imported.
/datum/component/musical_instrument/proc/import_song(mob/user)
	var/obj/parent = parent_datum
	var/text = ""
	do
		text = html_encode(input(user, "Please paste the entire song, formatted:", "[parent.name]", text) as message)
		if(!in_range(parent, user))
			return FALSE
		if(length(text) >= 3072)
			var/keep_editing = input(user, "Your message is too long! Would you like to continue editing it?", "", "yes") in list("yes", "no")
			if(keep_editing == "no")
				break
	while(length(text) > 3072)
	if(!length(text))
		return FALSE

	// Splits it into lines.
	var/list/lines = splittext(text, "\n")
	var/tempo = 5
	if(copytext(lines[1], 1, 6) == "BPM: ")
		var/bpm = text2num(copytext(lines[1], 6))
		if(bpm > 0)
			tempo = 600 / bpm
		lines.Cut(1, 2)
	if(length(lines) > 50)
		to_chat(user, SPAN_WARNING("Too many lines!"))
		lines.Cut(51)
	var/line_number = 1
	for(var/line in lines)
		if(length(line) > 50)
			to_chat(user, SPAN_WARNING("Line [line_number] too long!"))
			lines.Remove(line)
		else
			line_number++

	song = new /datum/song()
	song.lines = lines
	song.tempo = tempo
	return TRUE