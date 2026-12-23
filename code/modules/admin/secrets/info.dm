/*
 * Information Secrets
 *
 * These show things to the admin without changing anything.
 */
/decl/hierarchy/admin_secret/info/bombers
	name = "Bombing List"

/decl/hierarchy/admin_secret/info/bombers/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Bombing List<HR>"
	for(var/l in GLOBL.bombers)
		dat += "[l]<BR>"
	SHOW_BROWSER(user, dat, "window=bombers")
	return TRUE

/decl/hierarchy/admin_secret/info/antagonists
	name = "Show Current Traitors and Objectives"

/decl/hierarchy/admin_secret/info/antagonists/execute(mob/user, datum/admins/admin)
	admin.check_antagonists()
	return TRUE

/decl/hierarchy/admin_secret/info/signalers
	name = "Show Last Signalers"

/decl/hierarchy/admin_secret/info/signalers/get_button_text()
	return "Show Last [length(GLOBL.lastsignalers)] Signalers"

/decl/hierarchy/admin_secret/info/signalers/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Showing last [length(GLOBL.lastsignalers)] signalers.</B><HR>"
	for(var/sig in GLOBL.lastsignalers)
		dat += "[sig]<BR>"
	SHOW_BROWSER(user, dat, "window=lastsignalers;size=800x500")
	return TRUE

/decl/hierarchy/admin_secret/info/law_changes
	name = "Show Last Law Changes"

/decl/hierarchy/admin_secret/info/law_changes/get_button_text()
	return "Show Last [length(GLOBL.lawchanges)] Law Changes"

/decl/hierarchy/admin_secret/info/law_changes/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Showing last [length(GLOBL.lawchanges)] law changes.</B><HR>"
	for(var/sig in GLOBL.lawchanges)
		dat += "[sig]<BR>"
	SHOW_BROWSER(user, dat, "window=lawchanges;size=800x500")
	return TRUE

/decl/hierarchy/admin_secret/info/ai_laws
	name = "Show AI Laws"

/decl/hierarchy/admin_secret/info/ai_laws/execute(mob/user, datum/admins/admin)
	admin.output_ai_laws()
	return TRUE

/decl/hierarchy/admin_secret/info/game_mode
	name = "Show Game Mode"

/decl/hierarchy/admin_secret/info/game_mode/execute(mob/user, datum/admins/admin)
	if(!global.PCticker)
		alert(user, "The game hasn't started yet!")
	else if(global.PCticker.mode)
		alert(user, "The game mode is [global.PCticker.mode.name]")
	else
		alert(user, "For some reason there's a ticker, but not a game mode")
	return TRUE

/decl/hierarchy/admin_secret/info/manifest
	name = "Show Crew Manifest"

/decl/hierarchy/admin_secret/info/manifest/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Showing Crew Manifest.</B><HR>"
	dat += "<table cellspacing=5><tr><th>Name</th><th>Position</th></tr>"
	for(var/mob/living/carbon/human/H in GLOBL.mob_list)
		if(H.is_lesser_form())
			continue
		if(H.ckey)
			dat += "<tr><td>[H.name]</td><td>[H.get_assignment()]</td></tr>"
	dat += "</table>"
	SHOW_BROWSER(user, dat, "window=manifest;size=440x410")
	return TRUE

/decl/hierarchy/admin_secret/info/dna
	name = "List DNA (Blood)"

/decl/hierarchy/admin_secret/info/dna/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Showing DNA from blood.</B><HR>"
	dat += "<table cellspacing=5><tr><th>Name</th><th>DNA</th><th>Blood Type</th></tr>"
	for(var/mob/living/carbon/human/H in GLOBL.mob_list)
		if(H.dna && H.ckey)
			dat += "<tr><td>[H]</td><td>[H.dna.unique_enzymes]</td><td>[H.b_type]</td></tr>"
	dat += "</table>"
	SHOW_BROWSER(user, dat, "window=DNA;size=440x410")
	return TRUE

/decl/hierarchy/admin_secret/info/fingerprints
	name = "List Fingerprints"

/decl/hierarchy/admin_secret/info/fingerprints/execute(mob/user, datum/admins/admin)
	var/dat = "<B>Showing Fingerprints.</B><HR>"
	dat += "<table cellspacing=5><tr><th>Name</th><th>Fingerprints</th></tr>"
	for(var/mob/living/carbon/human/H in GLOBL.mob_list)
		if(!H.ckey)
			continue
		if(!H.dna)
			dat += "<tr><td>[H]</td><td>H.dna = null</td></tr>"
		else if(!H.dna.uni_identity)
			dat += "<tr><td>[H]</td><td>H.dna.uni_identity = null</td></tr>"
		else
			dat += "<tr><td>[H]</td><td>[md5(H.dna.uni_identity)]</td></tr>"
	dat += "</table>"
	SHOW_BROWSER(user, dat, "window=fingerprints;size=440x410")
	return TRUE

// This has a button in the game panel instead.
/decl/hierarchy/admin_secret/info/security_level
	name = "Change Security Level"
	hidden = TRUE

/decl/hierarchy/admin_secret/info/security_level/execute(mob/user, datum/admins/admin)
	var/static/list/levels = list(
		"Green" = /decl/security_level/green,
		"Yellow" = /decl/security_level/yellow,
		"Blue" = /decl/security_level/blue,
		"Red" = /decl/security_level/red,
		"Delta" = /decl/security_level/delta
	)

	//Stupid BYOND...  Alert can only take 6 args.
	var/level = input(user, "Please select security level:", "Security Level") as null | anything in (levels + "Cancel")
	if(isnull(level) || level == "Cancel")
		return FALSE

	set_security_level(levels[level])
	log_admin("[user.key] has changed the security level to [level].")
	message_admins("[user.key] has changed the security level to [level].")
	return TRUE