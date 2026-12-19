/datum/mind
	var/memory

/datum/mind/proc/store_memory(new_text)
	memory += "[new_text]<BR>"

/datum/mind/proc/show_memory(mob/recipient)
	var/output = "<B>[current.real_name]'s Memory</B><HR>"
	output += memory

	if(length(objectives))
		output += "<HR><B>Objectives:</B>"

		var/obj_count = 1
		for_no_type_check(var/datum/objective/objective, objectives)
			output += "<B>Objective #[obj_count]</B>: [objective.explanation_text]"
			obj_count++

	SHOW_BROWSER(recipient, output, "window=memory")