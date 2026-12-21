//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

var/jobban_runonce			// Updates legacy bans with new info
var/jobban_keylist[0]		//to store the keys & ranks

/proc/jobban_fullban(mob/M, rank, reason)
	if (!M || !M.key) return
	jobban_keylist.Add("[M.ckey] - [rank] ## [reason]")
	jobban_savebanfile()

/proc/jobban_client_fullban(ckey, rank)
	if (!ckey || !rank) return
	jobban_keylist.Add("[ckey] - [rank]")
	jobban_savebanfile()

// Returns TRUE if a saved job ban is for exactly the provided target, which should be "[ckey] - [rank]".
// Saved bans can have " ## [reason]" on the end.
/proc/jobban_matches(ban, target)
	if(!length(target) || findtext(ban, target) != 1)
		return FALSE
	var/rest = copytext(ban, length(target) + 1)
	return !length(rest) || findtext(rest, " ##") == 1

//returns a reason if M is banned from rank, returns 0 otherwise
/proc/jobban_isbanned(mob/M, rank)
	if(M && rank)
		/*
		if(_jobban_isbanned(M, rank)) return "Reason Unspecified"	//for old jobban
		*/

		if (guest_jobbans(rank))
			if(CONFIG_GET(/decl/configuration_entry/guest_jobban) && IsGuestKey(M.key))
				return "Guest Job-ban"
			if(CONFIG_GET(/decl/configuration_entry/usewhitelist) && !check_whitelist(M))
				return "Whitelisted Job"

		for (var/s in jobban_keylist)
			if(jobban_matches(s, "[M.ckey] - [rank]"))
				var/reason_start = findtext(s, "## ")
				if(reason_start)
					var/text = copytext(s, reason_start + 3)
					if(text)
						return text
				return "Reason Unspecified"
	return 0

/*
DEBUG
/mob/verb/list_all_jobbans()
	set name = "list all jobbans"

	for(var/s in jobban_keylist)
		to_world(s)

/mob/verb/reload_jobbans()
	set name = "reload jobbans"

	jobban_loadbanfile()
*/

/hook/startup/proc/load_job_bans()
	. = TRUE
	jobban_loadbanfile()

/proc/jobban_loadbanfile()
	if(CONFIG_GET(/decl/configuration_entry/ban_legacy_system))
		var/savefile/S=new("data/job_full.ban")
		FROM_SAVEFILE(S, "keys[0]", jobban_keylist)
		log_admin("Loading jobban_rank")
		FROM_SAVEFILE(S, "runonce", jobban_runonce)

		if (!length(jobban_keylist))
			jobban_keylist=list()
			log_admin("jobban_keylist was empty")
	else
		if(!establish_db_connection())
			error("Database connection failed. Reverting to the legacy ban system.")
			log_misc("Database connection failed. Reverting to the legacy ban system.")
			CONFIG_SET(/decl/configuration_entry/ban_legacy_system, TRUE)
			jobban_loadbanfile()
			return

		//Job permabans
		var/DBQuery/query = GLOBL.dbcon.NewQuery("SELECT ckey, job FROM erro_ban WHERE bantype = 'JOB_PERMABAN' AND isnull(unbanned)")
		query.Execute()

		while(query.NextRow())
			var/ckey = query.item[1]
			var/job = query.item[2]

			jobban_keylist.Add("[ckey] - [job]")

		//Job tempbans
		var/DBQuery/query1 = GLOBL.dbcon.NewQuery("SELECT ckey, job FROM erro_ban WHERE bantype = 'JOB_TEMPBAN' AND isnull(unbanned) AND expiration_time > Now()")
		query1.Execute()

		while(query1.NextRow())
			var/ckey = query1.item[1]
			var/job = query1.item[2]

			jobban_keylist.Add("[ckey] - [job]")

/proc/jobban_savebanfile()
	var/savefile/S=new("data/job_full.ban")
	TO_SAVEFILE(S, "keys[0]", jobban_keylist)

/proc/jobban_unban(mob/M, rank)
	jobban_remove("[M.ckey] - [rank]")
	jobban_savebanfile()


/proc/ban_unban_log_save(var/formatted_log)
	text2file(formatted_log,"data/ban_unban_log.txt")


// Removes a saved job ban. X should be "[ckey] - [rank]".
/proc/jobban_remove(X)
	X = trimtext(X)
	for (var/i = 1; i <= length(jobban_keylist); i++)
		if(jobban_matches(jobban_keylist[i], X))
			jobban_keylist.Remove(jobban_keylist[i])
			jobban_savebanfile()
			return TRUE
	return FALSE
