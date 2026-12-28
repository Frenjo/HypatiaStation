//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/*
 * GAMEMODES (by Rastaf0)
 *
 * In the new mode system all special roles are fully supported.
 * You can have proper wizards/traitors/changelings/cultists during any mode.
 * Only two things really depends on gamemode:
 * 1. Starting roles, equipment and preparations
 * 2. Conditions of finishing the round.
 *
 */
/datum/game_mode
	var/name = "invalid"
	var/config_tag = null

	var/intercept_hacked = 0
	var/list/intercept_time = list(1 MINUTE, 3 MINUTES) // The time range between which the intercept will be sent.

	var/list/antagonist_roles = list() // The typepaths of the special roles that the round starts with, in the order that people are chosen for them.

	var/votable = TRUE
	var/probability = 0

	var/station_was_nuked = 0 //see nuclearbomb.dm and malfunction.dm
	var/explosion_in_progress = 0 //sit back and relax

	var/required_players = 0
	var/required_players_secret = 0 //Minimum number of players for that game mode to be chose in Secret
	var/recommended_enemies = 0 // People who voted for this mode can be chosen too if there are fewer volunteers than this.

	var/win_check_counter = 0

	var/newscaster_announcements = null

	var/uplink_welcome = "Syndicate Uplink Console:"
	var/uplink_uses = 10

/datum/game_mode/New()
	. = ..()
	newscaster_announcements = pick(GLOBL.newscaster_standard_feeds)

/datum/game_mode/proc/announce() // To be called when a round starts.
	SHOULD_NOT_OVERRIDE(TRUE)

	var/list/messages = get_announce_content()
	if(isnotnull(messages))
		to_world(jointext(messages, "<br>"))
	else
		to_world("<B>Notice</B>: [src] did not define get_announce_content()")

// Returns a list of strings to be displayed by announce() when a round starts.
/datum/game_mode/proc/get_announce_content()
	RETURN_TYPE(/list)
	return null

///can_start()
///Checks to see if the game can be setup and ran with the current number of players or whatnot.
/datum/game_mode/proc/can_start()
	var/playerC = 0
	for(var/mob/dead/new_player/player in GLOBL.dead_mob_list)
		if(isnotnull(player.client) && player.ready)
			playerC++

	if(global.PCticker.master_mode == "secret")
		if(playerC >= required_players_secret)
			return TRUE
	else
		if(playerC >= required_players)
			return TRUE
	return FALSE

///pre_setup()
///Attempts to select players for special roles the mode might have.
/datum/game_mode/proc/pre_setup()
	for(var/role_path in antagonist_roles)
		if(!choose_antagonists(GET_DECL_INSTANCE(role_path)))
			return FALSE
	return TRUE

// Chooses who starts the round with the provided special role. Returns FALSE if the round can't start without them.
/datum/game_mode/proc/choose_antagonists(decl/special_role/role)
	var/list/datum/mind/candidates = role.get_roundstart_candidates(src)
	for(var/role_path in antagonist_roles) // Nobody can start the round with more than one special role.
		var/decl/special_role/other_role = GET_DECL_INSTANCE(role_path)
		candidates -= other_role.pending_antagonists
	if(length(candidates) < role.roundstart_minimum)
		return FALSE
	if(!role.can_start_round()) // This can load a whole base, so it's only checked once there's somebody to use it.
		return FALSE

	var/amount = min(get_antagonist_amount(role, num_players()), length(candidates))
	for(var/i in 1 to amount)
		var/datum/mind/antagonist = pick_n_take(candidates)
		role.pending_antagonists.Add(antagonist)
		if(!role.keeps_job)
			antagonist.assigned_job = null
	return TRUE

// Returns how many people should start the round with the provided special role.
/datum/game_mode/proc/get_antagonist_amount(decl/special_role/role, player_count)
	return role.get_roundstart_amount(player_count)

///post_setup()
///Everyone should now be on the station and have their normal gear.  This is the place to give the special roles extra things
/datum/game_mode/proc/post_setup()
	SHOULD_CALL_PARENT(TRUE)

	spawn(ROUNDSTART_LOGOUT_REPORT_TIME)
		display_roundstart_logout_report()

	feedback_set_details("round_start", "[time2text(world.realtime)]")
	if(isnotnull(global.PCticker?.mode))
		feedback_set_details("game_mode", "[global.PCticker.mode]")
	if(global.revdata)
		feedback_set_details("revision", "[global.revdata.revision]")
	feedback_set_details("server_ip", "[world.internet_address]:[world.port]")

	spawn(rand(intercept_time[1], intercept_time[2]))
		send_intercept()

	for(var/role_path in antagonist_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		role.setup_pending()
	return TRUE

///process()
///Called by the gameticker
/datum/game_mode/proc/process()
	// Not every win involves somebody dying, as the heads of staff can also flee from a revolution.
	win_check_counter++
	if(win_check_counter < 5)
		return 0

	win_check_counter = 0
	check_win()
	return 0

/datum/game_mode/proc/check_finished() //to be called by ticker
	SHOULD_CALL_PARENT(TRUE)

	// Killing the antagonists doesn't end the round, as it only ends by shuttle or if there's no station left to evacuate.
	if(global.PCemergency.returned() || station_was_nuked)
		return TRUE
	return FALSE

/datum/game_mode/proc/declare_completion()
	SHOULD_CALL_PARENT(TRUE)

	for(var/role_path in antagonist_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		role.declare_result()

	var/clients = 0
	var/surviving_humans = 0
	var/surviving_total = 0
	var/ghosts = 0
	var/escaped_humans = 0
	var/escaped_total = 0
	var/escaped_on_pod_1 = 0
	var/escaped_on_pod_2 = 0
	var/escaped_on_pod_3 = 0
	var/escaped_on_pod_4 = 0
	var/escaped_on_pod_5 = 0
	var/escaped_on_shuttle = 0

	for_no_type_check(var/mob/M, GLOBL.player_list)
		if(isnotnull(M.client))
			clients++
			if(M.is_person())
				if(!M.stat)
					surviving_humans++
					var/area/mob_area = GET_AREA(M)
					if(isnotnull(mob_area) && HAS_AREA_FLAGS(mob_area, AREA_FLAG_IS_CENTCOM))
						escaped_humans++
			if(!M.stat)
				surviving_total++
				var/area/mob_area = GET_AREA(M)
				if(isnotnull(mob_area) && HAS_AREA_FLAGS(mob_area, AREA_FLAG_IS_CENTCOM))
					escaped_total++

				if(isnotnull(M.loc?.loc) && M.loc.loc.type == /area/shuttle/escape/centcom)
					escaped_on_shuttle++

				if(isnotnull(M.loc?.loc) && M.loc.loc.type == /area/shuttle/escape_pod/one/centcom)
					escaped_on_pod_1++
				if(isnotnull(M.loc?.loc) && M.loc.loc.type == /area/shuttle/escape_pod/two/centcom)
					escaped_on_pod_2++
				if(isnotnull(M.loc?.loc) && M.loc.loc.type == /area/shuttle/escape_pod/three/centcom)
					escaped_on_pod_3++
				if(isnotnull(M.loc?.loc) && M.loc.loc.type == /area/shuttle/escape_pod/four/centcom)
					escaped_on_pod_4++
				if(isnotnull(M.loc?.loc) && M.loc.loc.type == /area/shuttle/escape_pod/five/centcom)
					escaped_on_pod_5++

			if(isghost(M))
				ghosts++

	if(clients > 0)
		feedback_set("round_end_clients", clients)
	if(ghosts > 0)
		feedback_set("round_end_ghosts", ghosts)
	if(surviving_humans > 0)
		feedback_set("survived_human", surviving_humans)
	if(surviving_total > 0)
		feedback_set("survived_total", surviving_total)
	if(escaped_humans > 0)
		feedback_set("escaped_human", escaped_humans)
	if(escaped_total > 0)
		feedback_set("escaped_total", escaped_total)
	if(escaped_on_shuttle > 0)
		feedback_set("escaped_on_shuttle", escaped_on_shuttle)
	if(escaped_on_pod_1 > 0)
		feedback_set("escaped_on_pod_1", escaped_on_pod_1)
	if(escaped_on_pod_2 > 0)
		feedback_set("escaped_on_pod_2", escaped_on_pod_2)
	if(escaped_on_pod_3 > 0)
		feedback_set("escaped_on_pod_3", escaped_on_pod_3)
	if(escaped_on_pod_4 > 0)
		feedback_set("escaped_on_pod_4", escaped_on_pod_4)
	if(escaped_on_pod_5 > 0)
		feedback_set("escaped_on_pod_5", escaped_on_pod_5)

	send2mainirc("A round of [name] has ended - [surviving_total] survivors, [ghosts] ghosts.")

	return FALSE

/datum/game_mode/proc/check_win() //universal trigger to be called at mob death, nuke explosion, etc. To be called from everywhere.
	for(var/role_path in antagonist_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		if(isnull(role.outcome)) // Winning or losing is final, otherwise everybody evacuating could change the result.
			role.check_win()

// Returns TRUE if any of the special roles that this mode is about are stopping the shuttle from leaving.
/datum/game_mode/proc/has_hostile_environment()
	for(var/role_path in antagonist_roles)
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		if(role.causes_hostile_environment())
			return TRUE
	return FALSE

/datum/game_mode/proc/send_intercept()
	var/text = "<font size = 3><B>CentCom Update</B></font>"
	text += "<br>"
	text += "<font size = 3>Requested status information:</font>"
	text += "<hr>"
	text += "<B>In case you have misplaced your copy, attached is a list of personnel whom reliable sources&trade; suspect may be affiliated with the Syndicate:</B>"
	text += "<br>"

	var/list/mob/suspects = list()
	for(var/mob/living/carbon/human/H in GLOBL.player_list)
		if(H.is_lesser_form())
			continue
		if(isnotnull(H.client) && isnotnull(H.mind))
			// NT relation option
			var/datum/mind/human_mind = H.mind
			if(isnull(human_mind.assigned_job))
				continue // They're not part of the crew.
			if(human_mind.has_special_role(/decl/special_role/wizard) || human_mind.has_special_role(/decl/special_role/ninja) \
			|| human_mind.has_special_role(/decl/special_role/operative) || human_mind.has_special_role(/decl/special_role/raider))
				continue	//NT intelligence ruled out possiblity that those are too classy to pretend to be a crew.
			if(H.client.prefs.nanotrasen_relation == "Opposed" && prob(50) || H.client.prefs.nanotrasen_relation == "Skeptical" && prob(20))
				suspects.Add(H)
			// Antags
			else if(human_mind.has_special_role(/decl/special_role/traitor) && prob(40) || human_mind.has_special_role(/decl/special_role/changeling) && prob(50) \
			|| human_mind.has_special_role(/decl/special_role/cultist) && prob(30) || human_mind.has_special_role(/decl/special_role/revolutionary/head) && prob(30))
				suspects.Add(H)

				// If they're a traitor or likewise, give them extra TC in exchange.
				var/obj/item/uplink/suplink = H.mind.find_syndicate_uplink()
				if(isnotnull(suplink))
					var/extra = 4
					suplink.uses += extra
					to_chat(H, SPAN_WARNING("We have received notice that enemy intelligence suspects you to be linked with us. We have thus invested significant resources to increase your uplink's capacity."))
				else
					// Give them a warning!
					to_chat(H, SPAN_WARNING("They are on to you!"))

			// Some poor people who were just in the wrong place at the wrong time..
			else if(prob(10))
				suspects.Add(H)
	for_no_type_check(var/mob/M, suspects)
		switch(rand(1, 100))
			if(1 to 50)
				text += "Someone with the job of <b>[M.mind.assigned_job?.title]</b>."
				text += "<br>"
			else
				text += "<b>[M.name]</b>, the <b>[M.mind.assigned_job?.title]</b>."
				text += "<br>"

	print_command_report(text)

/*
	priority_announce(
		"Summary downloaded and printed out at all communications consoles.", "Enemy communication intercept. Security Level Elevated.",
		'sound/AI/intercept.ogg'
	)
	if(GLOBL.security_level.severity < SEC_LEVEL_BLUE)
		set_security_level(/decl/security_level/blue)
*/

// Returns: The number of people who had the antagonist role set to yes, regardless of recomended_enemies, if that number is greater than recommended_enemies
//			recommended_enemies if the number of people with that role set to yes is less than recomended_enemies,
//			Less if there are not enough valid players in the game entirely to make recommended_enemies.
/datum/game_mode/proc/get_players_for_role(role_type, override_jobbans = 0)
	. = list()
	var/list/players = list()
	//var/list/drafted = list()
	//var/datum/mind/applicant = null

	var/decl/special_role/role = GET_DECL_INSTANCE(role_type)
	if(isnull(role))
		return .

	// Assemble a list of active players without jobbans.
	for(var/mob/dead/new_player/player in GLOBL.dead_mob_list)
		if(player.client && player.ready)
			if(!role.is_banned(player))
				players.Add(player)

	// Shuffle the players list so that it becomes ping-independent.
	players = shuffle(players)

	// Get a list of all the people who want to be the antagonist for this round
	for(var/mob/dead/new_player/player in players)
		if(player.client.prefs.be_special & role.role_flag)
			log_debug("[player.key] had [role.role_type] enabled, so we are drafting them.")
			. += player.mind
			players.Remove(player)

	// If we don't have enough antags, draft people who voted for the round.
	if(length(.) < recommended_enemies)
		for(var/key in global.PCvote.round_voters)
			for(var/mob/dead/new_player/player in players)
				if(player.ckey == key)
					log_debug("[player.key] voted for this round, so we are drafting them.")
					. += player.mind
					players.Remove(player)
					break

	// Remove candidates who want to be antagonist but have a job that precludes it
	. = role.get_candidates(.)

	/*if(length(.) < recommended_enemies)
		for(var/mob/dead/new_player/player in players)
			if(player.client && player.ready)
				if(!(player.client.prefs.be_special & role)) // We don't have enough people who want to be antagonist, make a seperate list of people who don't want to be one
					if(!jobban_isbanned(player, "Syndicate") && !jobban_isbanned(player, role_name)) //Nodrak/Carn: Antag Job-bans
						drafted += player.mind

	if(restricted_jobs)
		for(var/datum/mind/player in drafted)				// Remove people who can't be an antagonist
			for(var/job in restricted_jobs)
				if(player.assigned_role == job)
					drafted -= player

	drafted = shuffle(drafted) // Will hopefully increase randomness, Donkie

	while(length(.) < recommended_enemies)				// Pick randomlly just the number of people we need and add them to our list of candidates
		if(length(drafted) > 0)
			applicant = pick(drafted)
			if(applicant)
				. += applicant
				log_debug("[applicant.key] was force-drafted as [roletext], because there aren't enough candidates.")
				drafted.Remove(applicant)

		else												// Not enough scrubs, ABORT ABORT ABORT
			break

	if(length(.) < recommended_enemies && override_jobbans) //If we still don't have enough people, we're going to start drafting banned people.
		for(var/mob/dead/new_player/player in players)
			if (player.client && player.ready)
				if(jobban_isbanned(player, "Syndicate") || jobban_isbanned(player, roletext)) //Nodrak/Carn: Antag Job-bans
					drafted += player.mind

	if(restricted_jobs)
		for(var/datum/mind/player in drafted)				// Remove people who can't be an antagonist
			for(var/job in restricted_jobs)
				if(player.assigned_role == job)
					drafted -= player

	drafted = shuffle(drafted) // Will hopefully increase randomness, Donkie

	while(length(.) < recommended_enemies)				// Pick randomlly just the number of people we need and add them to our list of candidates
		if(length(drafted) > 0)
			applicant = pick(drafted)
			if(applicant)
				. += applicant
				drafted.Remove(applicant)
				log_debug("[applicant.key] was force-drafted as [roletext], because there aren't enough candidates.")

		else												// Not enough scrubs, ABORT ABORT ABORT
			break
	*/

/datum/game_mode/proc/latespawn(mob)
	return

/*
/datum/game_mode/proc/check_player_role_pref(var/role, var/mob/dead/new_player/player)
	if(player.preferences.be_special & role)
		return 1
	return 0
*/

/datum/game_mode/proc/num_players()
	. = 0
	for(var/mob/dead/new_player/P in GLOBL.dead_mob_list)
		if(isnotnull(P.client) && P.ready)
			. ++

///////////////////////////////////
//Keeps track of all living heads//
///////////////////////////////////
/datum/game_mode/proc/get_living_heads()
	. = list()
	for(var/mob/living/carbon/human/player in GLOBL.mob_list)
		if(player.is_lesser_form())
			continue
		if(player.stat != DEAD && player.mind?.assigned_job?.head_position)
			. += player.mind

////////////////////////////
//Keeps track of all heads//
////////////////////////////
/datum/game_mode/proc/get_all_heads()
	. = list()
	for_no_type_check(var/mob/player, GLOBL.mob_list)
		if(player.mind?.assigned_job?.head_position)
			. += player.mind

//////////////////////////
//Reports player logouts//
//////////////////////////
/proc/display_roundstart_logout_report()
	var/msg = SPAN_INFO_B("Roundstart logout report")
	msg += "<br><br>"
	for(var/mob/living/L in GLOBL.mob_list)
		if(isnotnull(L.ckey))
			var/found = 0
			for_no_type_check(var/client/C, GLOBL.clients)
				if(C.ckey == L.ckey)
					found = 1
					break
			if(!found)
				msg += "<b>[L.name]</b> ([L.ckey]), the [L.job] (<font color='#ffcc00'><b>Disconnected</b></font>)<br>"

		if(isnotnull(L.ckey) && isnotnull(L.client))
			if(L.client.inactivity >= (ROUNDSTART_LOGOUT_REPORT_TIME / 2))	//Connected, but inactive (alt+tabbed or something)
				msg += "<b>[L.name]</b> ([L.ckey]), the [L.job] (<font color='#ffcc00'><b>Connected, Inactive</b></font>)<br>"
				continue //AFK client
			if(L.stat)
				if(L.suiciding)	//Suicider
					msg += "<b>[L.name]</b> ([L.ckey]), the [L.job] (<font color='red'><b>Suicide</b></font>)<br>"
					continue //Disconnected client
				if(L.stat == UNCONSCIOUS)
					msg += "<b>[L.name]</b> ([L.ckey]), the [L.job] (Dying)<br>"
					continue //Unconscious
				if(L.stat == DEAD)
					msg += "<b>[L.name]</b> ([L.ckey]), the [L.job] (Dead)<br>"
					continue //Dead

			continue //Happy connected client
		for(var/mob/dead/ghost/D in GLOBL.mob_list)
			if(isnotnull(D.mind) && (D.mind.original == L.get_weakref() || D.mind.current == L))
				if(L.stat == DEAD)
					if(L.suiciding)	//Suicider
						msg += "<b>[L.name]</b> ([ckey(D.mind.key)]), the [L.job] (<font color='red'><b>Suicide</b></font>)<br>"
						continue //Disconnected client
					else
						msg += "<b>[L.name]</b> ([ckey(D.mind.key)]), the [L.job] (Dead)<br>"
						continue //Dead mob, ghost abandoned
				else
					if(D.can_reenter_corpse)
						msg += "<b>[L.name]</b> ([ckey(D.mind.key)]), the [L.job] (<font color='red'><b>This shouldn't appear.</b></font>)<br>"
						continue //Lolwhat
					else
						msg += "<b>[L.name]</b> ([ckey(D.mind.key)]), the [L.job] (<font color='red'><b>Ghosted</b></font>)<br>"
						continue //Ghosted while alive

	for_no_type_check(var/mob/M, GLOBL.mob_list)
		if(isnotnull(M.client?.holder))
			to_chat(M, msg)

/proc/get_nt_opposed()
	var/list/dudes = list()
	for(var/mob/living/carbon/human/man in GLOBL.player_list)
		if(man.is_lesser_form())
			continue
		if(isnotnull(man.client))
			if(man.client.prefs.nanotrasen_relation == "Opposed")
				dudes.Add(man)
			else if(man.client.prefs.nanotrasen_relation == "Skeptical" && prob(50))
				dudes.Add(man)
	if(!length(dudes))
		return null
	return pick(dudes)