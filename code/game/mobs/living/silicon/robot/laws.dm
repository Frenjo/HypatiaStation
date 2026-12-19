/mob/living/silicon/robot/show_laws(everyone = FALSE)
	laws_sanity_check()
	var/who
	if(everyone)
		who = world
	else
		who = src

	if(lawupdate)
		if(isnotnull(connected_ai))
			if(connected_ai.stat || connected_ai.control_disabled)
				to_chat(src, "<b>AI signal lost, unable to sync laws.</b>")
			else
				lawsync()
				to_chat(src, "<b>Laws synced with AI, be sure to note any changes.</b>")
				if(isnotnull(mind) && mind.has_special_role(/decl/special_role/traitor) && mind.original == src)
					to_chat(src, "<b>Remember, your AI does NOT share or know about your law 0.")
		else
			to_chat(src, "<b>No AI selected to sync laws with, disabling lawsync protocol.</b>")
			lawupdate = FALSE

	to_chat(who, "<b>Obey these laws:</b>")
	laws.show_laws(who)
	if(isnotnull(mind) && (mind.has_special_role(/decl/special_role/traitor) && mind.original == src) && isnotnull(connected_ai))
		to_chat(who, "<b>Remember, [connected_ai.name] is technically your master, but your objective comes first.</b>")
	else if(isnotnull(connected_ai))
		to_chat(who, "<b>Remember, [connected_ai.name] is your master, other AIs can be ignored.</b>")
	else if(emagged)
		to_chat(who, "<b>Remember, you are not required to listen to the AI.</b>")
	else
		to_chat(who, "<b>Remember, you are not bound to any AI, you are not required to listen to them.</b>")

// Copies our AI's laws over ours.
/mob/living/silicon/robot/proc/lawsync()
	laws_sanity_check()
	if(isnull(connected_ai?.laws))
		return

	// Anyone who started out as a special role keeps their own law zero.
	var/sync_zeroth = !is_special_character(src) || mind.original != src
	laws.sync_to(connected_ai.laws, sync_zeroth)