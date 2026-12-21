// Shows the panel for banning a player from jobs.
/datum/admins/proc/job_ban_panel(mob/M)
	var/html = "<tt><head><title>Job-Ban Panel: [M.name]</title></head><body>"
	for_no_type_check(var/decl/job_ban_section/section, GET_DECL_SUBTYPE_INSTANCES(/decl/job_ban_section))
		html += section.get_html(src, M)
	html += "</body></tt>"
	SHOW_BROWSER(usr, html, "window=jobban2;size=800x490")

// Bans a player from everything in the list that they aren't already banned from, or unbans them if they're banned from all of it.
/datum/admins/proc/toggle_job_bans(mob/M, list/bans)
	if(!check_rights(R_MOD, 0) && !check_rights(R_ADMIN))
		return

	if(M != usr) //we can jobban ourselves
		if(M.client?.holder?.rights & R_BAN) //they can ban too. So we can't ban them
			alert(usr, "You cannot perform this action. You must be of a higher administrative rank!")
			return

	if(!global.CTjobs)
		to_chat(usr, SPAN_WARNING("Job Master has not been setup!"))
		return

	//Create a list of everything they aren't banned from yet
	var/list/new_bans = list()
	for(var/ban in bans)
		if(!jobban_isbanned(M, ban))
			new_bans.Add(ban)

	//Banning comes first
	if(length(new_bans))
		switch(alert(usr, "Temporary Ban?", null, "Yes", "No", "Cancel"))
			if("Yes")
				if(!check_rights(R_MOD, 0) && !check_rights(R_BAN))
					return
				if(CONFIG_GET(/decl/configuration_entry/ban_legacy_system))
					to_chat(usr, SPAN_WARNING("Your server is using the legacy banning system, which does not support temporary job bans. Consider upgrading. Aborting ban."))
					return
				var/minutes = input(usr, "How long (in minutes)?", "Ban time", 1440) as num | null
				if(!minutes)
					return
				var/reason = input(usr, "Reason?", "Please State Reason", "") as text | null
				if(reason)
					add_job_bans(M, new_bans, reason, minutes)
				return
			if("No")
				if(!check_rights(R_BAN))
					return
				var/reason = input(usr, "Reason?", "Please State Reason", "") as text | null
				if(reason)
					add_job_bans(M, new_bans, reason)
					return
			if("Cancel")
				return

	//They're already banned from everything OR we didn't give a reason (implying they shouldn't be banned)
	if(length(bans))
		remove_job_bans(M, bans)

// Bans a player from everything in the list. This is permanent if there isn't a length in minutes.
/datum/admins/proc/add_job_bans(mob/M, list/bans, reason, minutes = null)
	var/is_temporary = isnotnull(minutes)
	var/feedback_name = is_temporary ? "ban_job_tmp" : "ban_job"

	for(var/ban in bans)
		if(is_temporary)
			ban_unban_log_save("[key_name(usr)] temp-jobbanned [key_name(M)] from [ban] for [minutes] minutes. reason: [reason]")
			log_admin("[key_name(usr)] temp-jobbanned [key_name(M)] from [ban] for [minutes] minutes")
			DB_ban_record(BANTYPE_JOB_TEMP, M, minutes, reason, ban)
		else
			ban_unban_log_save("[key_name(usr)] perma-jobbanned [key_name(M)] from [ban]. reason: [reason]")
			log_admin("[key_name(usr)] perma-banned [key_name(M)] from [ban]")
			DB_ban_record(BANTYPE_JOB_PERMA, M, -1, reason, ban)
		feedback_inc(feedback_name, 1)
		feedback_add_details(feedback_name, "- [ban]")
		jobban_fullban(M, ban, "[reason]; By [usr.ckey] on [time2text(world.realtime)]") //Legacy banning does not support temporary jobbans.

	var/ban_names = jointext(bans, ", ")
	notes_add(M.ckey, "Banned  from [ban_names] - [reason]")
	message_admins("\blue [key_name_admin(usr)] banned [key_name_admin(M)] from [ban_names][is_temporary ? " for [minutes] minutes" : ""]")
	to_chat(M, SPAN_DANGER("<big>You have been jobbanned by [usr.client.ckey] from: [ban_names].</big>"))
	to_chat(M, SPAN_DANGER("The reason is: [reason]"))
	to_chat(M, SPAN_WARNING(is_temporary ? "This jobban will be lifted in [minutes] minutes." : "This jobban can only be lifted upon request."))

// Asks whether to unban a player from each thing in the list.
/datum/admins/proc/remove_job_bans(mob/M, list/bans)
	if(!CONFIG_GET(/decl/configuration_entry/ban_legacy_system))
		to_chat(usr, SPAN_WARNING("Unfortunately, database based unbanning cannot be done through this panel."))
		DB_ban_panel(M.ckey)
		return

	var/list/removed_bans = list()
	for(var/ban in bans)
		var/reason = jobban_isbanned(M, ban)
		if(!reason) //skip if it isn't jobbanned anyway
			continue
		if(alert(usr, "Job: '[ban]' Reason: '[reason]' Un-jobban?", "Please Confirm", "Yes", "No") != "Yes")
			continue

		ban_unban_log_save("[key_name(usr)] unjobbanned [key_name(M)] from [ban]")
		log_admin("[key_name(usr)] unbanned [key_name(M)] from [ban]")
		DB_ban_unban(M.ckey, BANTYPE_JOB_PERMA, ban)
		feedback_inc("ban_job_unban", 1)
		feedback_add_details("ban_job_unban", "- [ban]")
		jobban_unban(M, ban)
		removed_bans.Add(ban)

	if(!length(removed_bans))
		return

	var/ban_names = jointext(removed_bans, ", ")
	message_admins("\blue [key_name_admin(usr)] unbanned [key_name_admin(M)] from [ban_names]")
	to_chat(M, SPAN_DANGER("<big>You have been un-jobbanned by [usr.client.ckey] from [ban_names].</big>"))