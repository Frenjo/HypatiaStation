/*
 * Server Secrets
 */
// This needs fun rights to use instead of server ones.
/decl/hierarchy/admin_secret/server/bomb_cap
	name = "Toggle Bomb Cap"
	rights = R_FUN
	feedback_code = "BC"

/decl/hierarchy/admin_secret/server/bomb_cap/execute(mob/user, datum/admins/admin)
	switch(GLOBL.max_explosion_range)
		if(14)
			GLOBL.max_explosion_range = 16
		if(16)
			GLOBL.max_explosion_range = 20
		if(20)
			GLOBL.max_explosion_range = 28
		if(28)
			GLOBL.max_explosion_range = 56
		if(56)
			GLOBL.max_explosion_range = 128
		if(128)
			GLOBL.max_explosion_range = 14
	var/range_dev = GLOBL.max_explosion_range * 0.25
	var/range_high = GLOBL.max_explosion_range * 0.5
	var/range_low = GLOBL.max_explosion_range
	message_admins(SPAN_DANGER("[key_name_admin(user)] changed the bomb cap to [range_dev], [range_high], [range_low]"))
	log_admin("[key_name_admin(user)] changed the bomb cap to [GLOBL.max_explosion_range]")
	return TRUE

/*
 * Security Secrets
 */
// These share a line in the panel.
/decl/hierarchy/admin_secret/security/maintenance
	name = "Change All Maintenance Door Access"

/decl/hierarchy/admin_secret/security/maintenance/engineering_brig
	name = "Engie/Brig Access Only"

/decl/hierarchy/admin_secret/security/maintenance/engineering_brig/execute(mob/user, datum/admins/admin)
	for_no_type_check(var/obj/machinery/door/airlock/maintenance/M, GLOBL.maintenance_airlocks_list)
		if(ACCESS_MAINT_TUNNELS in M.req_access)
			M.req_access = list()
			M.req_one_access = list(ACCESS_BRIG, ACCESS_ENGINE)
	message_admins("[key_name_admin(user)] made all maint doors engineering and brig access-only.")
	return TRUE

/decl/hierarchy/admin_secret/security/maintenance/brig
	name = "Brig Access Only"

/decl/hierarchy/admin_secret/security/maintenance/brig/execute(mob/user, datum/admins/admin)
	for_no_type_check(var/obj/machinery/door/airlock/maintenance/M, GLOBL.maintenance_airlocks_list)
		if(ACCESS_MAINT_TUNNELS in M.req_access)
			M.req_access = list(ACCESS_BRIG)
	message_admins("[key_name_admin(user)] made all maint doors brig access-only.")
	return TRUE

/decl/hierarchy/admin_secret/security/uncapped_officers
	name = "Remove Cap on Security Officers"

/decl/hierarchy/admin_secret/security/uncapped_officers/execute(mob/user, datum/admins/admin)
	var/datum/job/J = global.CTjobs.get_job("Security Officer")
	if(!J)
		return FALSE
	J.total_positions = -1
	J.spawn_positions = -1
	message_admins("[key_name_admin(user)] has removed the cap on security officers.")
	return TRUE

/*
 * Coder Secrets
 */
// This needs admin rights to use instead of debug ones.
/decl/hierarchy/admin_secret/coder/job_debug
	name = "Show Job Debug"
	rights = R_ADMIN
	log_use = TRUE

/decl/hierarchy/admin_secret/coder/job_debug/execute(mob/user, datum/admins/admin)
	if(global.CTjobs)
		var/dat = "<B>Job Debug info.</B><HR>"
		for(var/line in global.CTjobs.job_debug)
			dat += "[line]<BR>"
		dat += "*******<BR><BR>"
		for_no_type_check(var/datum/job/job, global.CTjobs.occupations)
			if(!job)
				continue
			dat += "job: [job.title], current_positions: [job.current_positions], total_positions: [job.total_positions] <BR>"
		SHOW_BROWSER(user, dat, "window=jobdebug;size=600x500")
	return TRUE

/decl/hierarchy/admin_secret/coder/admin_log
	name = "Admin Log"

/decl/hierarchy/admin_secret/coder/admin_log/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Admin Log<HR></B>"
	for(var/l in GLOBL.admin_log)
		dat += "<li>[l]</li>"
	if(!length(GLOBL.admin_log))
		dat += "No-one has done anything this round!"
	SHOW_BROWSER(user, dat, "window=admin_log")
	return TRUE