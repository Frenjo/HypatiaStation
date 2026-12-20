/mob/living/silicon/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("lawc")) // Toggling whether or not a law gets stated by the State Laws verb --NeoFite
		var/L = topic.get_num("lawc")
		toggle_law_check(lawcheck, L + 1)
		//to_chat(src, "Switching Law [L]'s report status to [lawcheck[L+1]]")
		state_laws_verb()

	else if(topic.has("lawi")) // Toggling whether or not a law gets stated by the State Laws verb --NeoFite
		var/L = topic.get_num("lawi")
		toggle_law_check(ioncheck, L)
		//to_chat(src, "Switching Law [L]'s report status to []lawcheck[L+1]")
		state_laws_verb()

	else if(topic.has("laws")) // With how my law selection code works, I changed statelaws from a verb to a proc, and call it through my law selection panel. --NeoFite
		state_laws()

	else if(topic.has("showalerts"))
		show_alerts()

	else if(topic.has("close")) // The alerts window was closed, so new alarms shouldn't open it again.
		viewalerts = FALSE