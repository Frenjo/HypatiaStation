/mob/living/silicon/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(user != src && user != get_active_body()) // These are all our own windows, which might be open in the shell that we're controlling.
		return

	if(topic.has("lawc")) // Toggling whether or not a law gets stated by the State Laws verb --NeoFite
		var/L = topic.get_num("lawc")
		if(!isnum(L) || L != round(L) || L < 0 || L > get_numbered_law_count() || (L == 0 && isnull(laws.zeroth)))
			return
		toggle_law_check(lawcheck, L + 1)
		//to_chat(src, "Switching Law [L]'s report status to [lawcheck[L+1]]")
		state_laws_verb()

	else if(topic.has("lawi")) // Toggling whether or not a law gets stated by the State Laws verb --NeoFite
		var/L = topic.get_num("lawi")
		if(!isnum(L) || L != round(L) || L < 1 || L > length(laws.ion))
			return
		toggle_law_check(ioncheck, L)
		//to_chat(src, "Switching Law [L]'s report status to []lawcheck[L+1]")
		state_laws_verb()

	else if(topic.has("laws")) // With how my law selection code works, I changed statelaws from a verb to a proc, and call it through my law selection panel. --NeoFite
		state_laws()

	else if(topic.has("showalerts"))
		show_alerts()

	else if(topic.has("close")) // The alerts window was closed, so new alarms shouldn't open it again.
		viewalerts = FALSE