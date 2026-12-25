/datum/mind
	var/memory

/datum/mind/proc/store_memory(new_text)
	memory += "[new_text]<BR>"

/datum/mind/proc/show_memory(mob/recipient)
	var/output = "<B>[current.real_name]'s Memory</B> <A href='byond://?src=\ref[src];add_note=1'>Add Note</A><HR>"
	output += memory

	if(length(objectives))
		output += "<HR><B>Objectives:</B>"

		var/obj_count = 1
		for_no_type_check(var/datum/objective/objective, objectives)
			output += "<B>Objective #[obj_count]</B>: [objective.explanation_text]"
			obj_count++

	SHOW_BROWSER(recipient, output, "window=memory")

// Asks our player for something to add to their notes, then shows them again.
/datum/mind/proc/add_note(mob/user)
	var/note = input(user, "What would you like to add to your notes?", "Add Note") as message | null
	note = sanitize(copytext(note, 1, MAX_MESSAGE_LEN))
	if(!length(note))
		return
	store_memory(note)
	if(user == current) // They could have ended up in another body while they were typing.
		show_memory(user)