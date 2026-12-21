/*
 * Banning
 */
/decl/admin_topic/ban_search
	href_key = "dbsearchckey"

/decl/admin_topic/ban_search/execute(mob/user, datum/admins/admin, list/href_list)
	var/adminckey = href_list["dbsearchadmin"]
	var/playerckey = href_list["dbsearchckey"]

	admin.DB_ban_panel(playerckey, adminckey)

/decl/admin_topic/ban_search/by_admin
	href_key = "dbsearchadmin"

/decl/admin_topic/ban_edit
	href_key = "dbbanedit"

/decl/admin_topic/ban_edit/execute(mob/user, datum/admins/admin, list/href_list)
	var/banedit = href_list["dbbanedit"]
	var/banid = text2num(href_list["dbbanid"])
	if(!banedit || !banid)
		return

	admin.DB_ban_edit(banid, banedit)

/decl/admin_topic/ban_add
	href_key = "dbbanaddtype"

/decl/admin_topic/ban_add/execute(mob/user, datum/admins/admin, list/href_list)
	var/bantype = text2num(href_list["dbbanaddtype"])
	var/banckey = href_list["dbbanaddckey"]
	var/banduration = text2num(href_list["dbbaddduration"])
	var/banjob = href_list["dbbanaddjob"]
	var/banreason = href_list["dbbanreason"]

	banckey = ckey(banckey)

	switch(bantype)
		if(BANTYPE_PERMA)
			if(!banckey || !banreason)
				to_chat(user, SPAN_WARNING("Not enough parameters (Requires ckey and reason)"))
				return
			banduration = null
			banjob = null
		if(BANTYPE_TEMP)
			if(!banckey || !banreason || !banduration)
				to_chat(user, SPAN_WARNING("Not enough parameters (Requires ckey, reason and duration)"))
				return
			banjob = null
		if(BANTYPE_JOB_PERMA)
			if(!banckey || !banreason || !banjob)
				to_chat(user, SPAN_WARNING("Not enough parameters (Requires ckey, reason and job)"))
				return
			banduration = null
		if(BANTYPE_JOB_TEMP)
			if(!banckey || !banreason || !banjob || !banduration)
				to_chat(user, SPAN_WARNING("Not enough parameters (Requires ckey, reason and job)"))
				return

	var/mob/playermob

	for_no_type_check(var/mob/M, GLOBL.player_list)
		if(M.ckey == banckey)
			playermob = M
			break

	banreason = "(MANUAL BAN) "+banreason

	admin.DB_ban_record(bantype, playermob, banduration, banreason, banjob, null, banckey)

/decl/admin_topic/legacy_unban
	href_key = "unbanf"
	required_rights = R_BAN

/decl/admin_topic/legacy_unban/execute(mob/user, datum/admins/admin, list/href_list)
	var/banfolder = href_list["unbanf"]
	Banlist.cd = "/base/[banfolder]"
	var/key = Banlist["key"]
	if(alert(user, "Are you sure you want to unban [key]?", "Confirmation", "Yes", "No") == "Yes")
		if(RemoveBan(banfolder))
			admin.unbanpanel()
		else
			alert(user, "This ban has already been lifted / does not exist.", "Error", "Ok")
			admin.unbanpanel()

/decl/admin_topic/legacy_ban_edit
	href_key = "unbane"
	required_rights = R_BAN

/decl/admin_topic/legacy_ban_edit/execute(mob/user, datum/admins/admin, list/href_list)
	UpdateTime()
	var/reason

	var/banfolder = href_list["unbane"]
	Banlist.cd = "/base/[banfolder]"
	var/reason2 = Banlist["reason"]
	var/temp = Banlist["temp"]

	var/minutes = Banlist["minutes"]

	var/banned_key = Banlist["key"]
	Banlist.cd = "/base"

	var/duration

	switch(alert(user, "Temporary Ban?", , "Yes", "No"))
		if("Yes")
			temp = 1
			var/mins = 0
			if(minutes > CMinutes)
				mins = minutes - CMinutes
			mins = input(user, "How long (in minutes)? (Default: 1440)", "Ban time", mins ? mins : 1440) as num|null
			if(!mins)	return
			mins = min(525599,mins)
			minutes = CMinutes + mins
			duration = GetExp(minutes)
			reason = input(user, "Reason?", "reason", reason2) as text|null
			if(!reason)	return
		if("No")
			temp = 0
			duration = "Perma"
			reason = input(user, "Reason?", "reason", reason2) as text|null
			if(!reason)	return

	log_admin("[key_name(user)] edited [banned_key]'s ban. Reason: [reason] Duration: [duration]")
	ban_unban_log_save("[key_name(user)] edited [banned_key]'s ban. Reason: [reason] Duration: [duration]")
	message_admins("\blue [key_name_admin(user)] edited [banned_key]'s ban. Reason: [reason] Duration: [duration]", 1)
	Banlist.cd = "/base/[banfolder]"
	Banlist["reason"] << reason
	Banlist["temp"] << temp
	Banlist["minutes"] << minutes
	Banlist["bannedby"] << user.ckey
	Banlist.cd = "/base"
	feedback_inc("ban_edit",1)
	admin.unbanpanel()

/decl/admin_topic/ban_player
	href_key = "newban"
	required_rights = R_MOD | R_BAN

/decl/admin_topic/ban_player/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["newban"])
	if(!ismob(M)) return

	if(M.client && M.client.holder)	return	//admins cannot be banned. Even if they could, the ban doesn't affect them anyway

	switch(alert(user, "Temporary Ban?",,"Yes","No", "Cancel"))
		if("Yes")
			var/mins = input(user,"How long (in minutes)?","Ban time",1440) as num|null
			if(!mins)
				return
			if(mins >= 525600) mins = 525599
			var/reason = input(user,"Reason?","reason","Griefer") as text|null
			if(!reason)
				return
			AddBan(M.ckey, M.computer_id, reason, user.ckey, 1, mins)
			ban_unban_log_save("[user.client.ckey] has banned [M.ckey]. - Reason: [reason] - This will be removed in [mins] minutes.")
			to_chat(M, SPAN_DANGER("<big>You have been banned by [user.client.ckey].</big>"))
			to_chat(M, SPAN_DANGER("<big>Reason: [reason].</big>"))
			to_chat(M, SPAN_WARNING("This is a temporary ban, it will be removed in [mins] minutes."))
			feedback_inc("ban_tmp",1)
			admin.DB_ban_record(BANTYPE_TEMP, M, mins, reason)
			feedback_inc("ban_tmp_mins",mins)
			if(isnotnull(CONFIG_GET(/decl/configuration_entry/banappeals)))
				to_chat(M, SPAN_WARNING("To try to resolve this matter head to [CONFIG_GET(/decl/configuration_entry/banappeals)]."))
			else
				to_chat(M, SPAN_WARNING("No ban appeals URL has been set."))
			log_admin("[user.client.ckey] has banned [M.ckey].\nReason: [reason]\nThis will be removed in [mins] minutes.")
			message_admins("\blue[user.client.ckey] has banned [M.ckey].<br>Reason: [reason]<br>This will be removed in [mins] minutes.")

			qdel(M.client)
			//del(M)	// See no reason why to delete mob. Important stuff can be lost. And ban can be lifted before round ends.
		if("No")
			if(!check_rights(R_BAN))   return
			var/reason = input(user,"Reason?","reason","Griefer") as text|null
			if(!reason)
				return
			switch(alert(user,"IP ban?",,"Yes","No","Cancel"))
				if("Cancel")	return
				if("Yes")
					AddBan(M.ckey, M.computer_id, reason, user.ckey, 0, 0, M.lastKnownIP)
				if("No")
					AddBan(M.ckey, M.computer_id, reason, user.ckey, 0, 0)
			to_chat(M, SPAN_DANGER("<big>You have been banned by [user.client.ckey].</big>"))
			to_chat(M, SPAN_DANGER("<big>Reason: [reason].</big>"))
			to_chat(M, SPAN_WARNING("This is a permanent ban."))
			if(isnotnull(CONFIG_GET(/decl/configuration_entry/banappeals)))
				to_chat(M, SPAN_WARNING("To try to resolve this matter head to [CONFIG_GET(/decl/configuration_entry/banappeals)]."))
			else
				to_chat(M, SPAN_WARNING("No ban appeals URL has been set."))
			ban_unban_log_save("[user.client.ckey] has permabanned [M.ckey]. - Reason: [reason] - This is a permanent ban.")
			log_admin("[user.client.ckey] has banned [M.ckey].\nReason: [reason]\nThis is a permanent ban.")
			message_admins("\blue[user.client.ckey] has banned [M.ckey].<br>Reason: [reason]<br>This is a permanent ban.")
			feedback_inc("ban_perma",1)
			admin.DB_ban_record(BANTYPE_PERMA, M, -1, reason)

			qdel(M.client)
			//del(M)
		if("Cancel")
			return

// TODO: This doesn't check for R_BAN, the check has always been commented out.
/decl/admin_topic/job_ban_panel
	href_key = "jobban2"
	target_type = /mob

/decl/admin_topic/job_ban_panel/execute(mob/user, datum/admins/admin, list/href_list, mob/M)
	if(!M.ckey)	//sanity
		to_chat(user, SPAN_WARNING("This mob has no ckey!"))
		return
	if(!global.CTjobs)
		to_chat(user, SPAN_WARNING("Job Master has not been setup!"))
		return

	admin.job_ban_panel(M)

/decl/admin_topic/job_ban
	href_key = "job_ban"

/decl/admin_topic/job_ban/execute(mob/user, datum/admins/admin, list/href_list)
	var/mob/M = locate(href_list["job_ban_mob"])
	if(!ismob(M))
		to_chat(user, SPAN_WARNING("This can only be used on instances of type /mob."))
		return

	admin.toggle_job_bans(M, get_bans(href_list[href_key]))

// Returns a list of everything to ban the player from.
/decl/admin_topic/job_ban/proc/get_bans(value)
	return list(value)

/decl/admin_topic/job_ban/section
	href_key = "job_ban_section"

/decl/admin_topic/job_ban/section/get_bans(value)
	var/section_type = text2path(value)
	if(!ispath(section_type, /decl/job_ban_section))
		return list()
	var/decl/job_ban_section/section = GET_DECL_INSTANCE(section_type)
	return section.get_section_bans()

/decl/admin_topic/remove_job_ban
	href_key = "removejobban"
	required_rights = R_BAN

/decl/admin_topic/remove_job_ban/execute(mob/user, datum/admins/admin, list/href_list)
	var/t = href_list["removejobban"]
	if(t)
		if((alert(user, "Do you want to unjobban [t]?","Unjobban confirmation", "Yes", "No") == "Yes") && t) //No more misclicks! Unless you do it twice.
			log_admin("[key_name(user)] removed [t]")
			message_admins("\blue [key_name_admin(user)] removed [t]", 1)
			jobban_remove(t)
			var/t_split = splittext(t, " - ")
			var/key = t_split[1]
			var/job = t_split[2]
			admin.DB_ban_unban(ckey(key), BANTYPE_JOB_PERMA, job)

/decl/admin_topic/legacy_job_unban
	href_key = "unjobbanf"
	required_rights = R_BAN

/decl/admin_topic/legacy_job_unban/execute(mob/user, datum/admins/admin, list/href_list)
	var/banfolder = href_list["unjobbanf"]
	Banlist.cd = "/base/[banfolder]"
	var/key = Banlist["key"]
	if(alert(user, "Are you sure you want to unban [key]?", "Confirmation", "Yes", "No") == "Yes")
		if (RemoveBanjob(banfolder))
			admin.unjobbanpanel()
		else
			alert(user,"This ban has already been lifted / does not exist.","Error","Ok")
			admin.unjobbanpanel()