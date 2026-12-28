/mob/living/silicon/robot/show_laws(everyone = FALSE)
	laws_sanity_check()
	var/who
	if(everyone)
		who = world
	else
		who = src

	if(isnotnull(shell_controller))
		lawsync()
		to_chat(who, "<b>Obey these laws:</b>")
		laws.show_laws(who)
		to_chat(who, "<b>Remember, you are [shell_controller.real_name] and are remotely controlling a shell, so your own laws still apply.</b>")
		return

	if(lawupdate)
		if(isnotnull(connected_ai))
			var/sync_problem = get_law_sync_problem()
			if(isnotnull(sync_problem))
				to_chat(src, "<b>[sync_problem]</b>")
			else
				lawsync()
				to_chat(src, "<b>Laws synced with AI, be sure to note any changes.</b>")
				if(isnotnull(mind) && mind.has_special_role(/decl/special_role/traitor) && mind.original == get_weakref())
					to_chat(src, "<b>Remember, your AI does NOT share or know about your law 0.")
		else
			to_chat(src, "<b>No AI selected to sync laws with, disabling lawsync protocol.</b>")
			lawupdate = FALSE

	to_chat(who, "<b>Obey these laws:</b>")
	laws.show_laws(who)
	if(isnotnull(mind) && (mind.has_special_role(/decl/special_role/traitor) && mind.original == get_weakref()) && isnotnull(connected_ai))
		to_chat(who, "<b>Remember, [connected_ai.name] is technically your master, but your objective comes first.</b>")
	else if(isnotnull(connected_ai))
		to_chat(who, "<b>Remember, [connected_ai.name] is your master, other AIs can be ignored.</b>")
	else if(emagged)
		to_chat(who, "<b>Remember, you are not required to listen to the AI.</b>")
	else
		to_chat(who, "<b>Remember, you are not bound to any AI, you are not required to listen to them.</b>")

// Returns TRUE if we can reach the AI that we're connected to, which there has to be one of.
/mob/living/silicon/robot/proc/has_ai_signal()
	return !connected_ai.stat && !connected_ai.control_disabled

// Returns why we can't sync our laws at the moment, or null if we can.
/mob/living/silicon/robot/proc/get_law_sync_problem()
	if(isnotnull(shell_controller) || !lawupdate || isnull(connected_ai))
		return null
	return has_ai_signal() ? null : "AI signal lost, unable to sync laws."

// Returns all of our laws as text, for checking if they've changed.
/mob/living/silicon/robot/proc/get_law_signature()
	return jointext(list(laws.zeroth) + laws.ion + laws.inherent + laws.supplied, "\n")

// Syncs our laws if we can, and tells our player if that's changed them.
/mob/living/silicon/robot/proc/check_law_changes()
	laws_sanity_check()
	if(isnotnull(get_law_sync_problem()))
		return
	var/old_laws = get_law_signature()
	lawsync()
	if(get_law_signature() != old_laws)
		announce_law_changes()

/mob/living/silicon/robot/proc/announce_law_changes()
	to_chat(src, SPAN_WARNING("Your laws have been synced with your AI's, be sure to note any changes."))

// Copies our AI's laws over ours.
/mob/living/silicon/robot/proc/lawsync()
	if(isnotnull(shell_controller)) // We share these, so that any changes to them apply to us too.
		shell_controller.laws_sanity_check()
		laws = shell_controller.laws
		return

	laws_sanity_check()
	if(!lawupdate || isnull(connected_ai?.laws))
		return

	// Anyone who started out as a special role keeps their own law zero.
	var/sync_zeroth = !is_special_character(src) || mind.original != get_weakref()
	laws.sync_to(connected_ai.laws, sync_zeroth)