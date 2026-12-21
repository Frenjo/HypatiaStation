/*
 * Job Ban Sections
 *
 * Each subtype is one section of the job ban panel, shown in the order that they're defined in.
 * Pressing a section's title bans or unbans the player from everything in get_section_bans().
 */
/decl/job_ban_section
	var/name = null
	var/colour = null

	// Anything in this section which isn't a job, indexed by what it's banned as and associated with the text to show.
	var/list/other_bans = null

	// The ban which covers this entire section, if it has one.
	var/section_ban = null

	// How many buttons there are in each row.
	var/row_length = 5

// Returns the titles of the jobs in this section.
/decl/job_ban_section/proc/get_positions()
	return list()

// Returns the titles of the jobs in this section which actually exist.
/decl/job_ban_section/proc/get_job_titles()
	. = list()
	for(var/position in get_positions())
		var/datum/job/job = global.CTjobs.get_job(position)
		if(isnotnull(job))
			. += job.title

// Returns everything that pressing this section's title bans.
/decl/job_ban_section/proc/get_section_bans()
	return isnotnull(section_ban) ? list(section_ban) : get_job_titles()

// Returns the HTML for this section of the panel.
/decl/job_ban_section/proc/get_html(datum/admins/admin, mob/M)
	var/is_section_banned = isnotnull(section_ban) && jobban_isbanned(M, section_ban)

	var/list/buttons = list()
	for(var/title in get_job_titles())
		buttons.Add(get_button(admin, M, title, replacetext(title, " ", "&nbsp;"), is_section_banned))
	for(var/ban in other_bans)
		buttons.Add(get_button(admin, M, ban, other_bans[ban], is_section_banned))

	. = "<table cellpadding='1' cellspacing='0' width='100%'>"
	. += "<tr bgcolor='[colour]'><th colspan='[min(length(buttons), row_length)]'>[get_title(admin, M)]</th></tr>"
	. += "<tr align='center'>"
	for(var/i in 1 to length(buttons))
		. += buttons[i]
		if(i % row_length == 0 && i < length(buttons)) // So things don't get squished!
			. += "</tr><tr align='center'>"
	. += "</tr></table>"

/decl/job_ban_section/proc/get_title(datum/admins/admin, mob/M)
	return "<a href='byond://?src=\ref[admin];job_ban_section=[type];job_ban_mob=\ref[M]'>[name]</a>"

/decl/job_ban_section/proc/get_button(datum/admins/admin, mob/M, ban, text, is_section_banned)
	if(is_section_banned || jobban_isbanned(M, ban))
		text = "<font color=red>[text]</font>"
	return "<td width='20%'><a href='byond://?src=\ref[admin];job_ban=[ban];job_ban_mob=\ref[M]'>[text]</a></td>"

/decl/job_ban_section/command
	name = "Command Positions"
	colour = "ccccff"
	row_length = 6

/decl/job_ban_section/command/get_positions()
	return GLOBL.command_positions

/decl/job_ban_section/security
	name = "Security Positions"
	colour = "ffddf0"

/decl/job_ban_section/security/get_positions()
	return GLOBL.security_positions

/decl/job_ban_section/engineering
	name = "Engineering Positions"
	colour = "fff5cc"

/decl/job_ban_section/engineering/get_positions()
	return GLOBL.engineering_positions

/decl/job_ban_section/medical
	name = "Medical Positions"
	colour = "ffeef0"

/decl/job_ban_section/medical/get_positions()
	return GLOBL.medical_positions

/decl/job_ban_section/science
	name = "Science Positions"
	colour = "e79fff"

/decl/job_ban_section/science/get_positions()
	return GLOBL.science_positions

/decl/job_ban_section/cargo
	name = "Cargo Positions"
	colour = "8c7846"

/decl/job_ban_section/cargo/get_positions()
	return GLOBL.cargo_positions

/decl/job_ban_section/civilian
	name = "Civilian Positions"
	colour = "dddddd"
	other_bans = list("Internal Affairs Agent" = "Internal Affairs Agent")

/decl/job_ban_section/civilian/get_positions()
	return GLOBL.civilian_positions

/decl/job_ban_section/nonhuman
	name = "Non-human Positions"
	colour = "ccffcc"
	// pAI isn't technically a job, but it goes in here.
	other_bans = list("pAI" = "pAI", "AntagHUD" = "AntagHUD")

/decl/job_ban_section/nonhuman/get_positions()
	return GLOBL.nonhuman_positions

/decl/job_ban_section/nonhuman/get_section_bans()
	return list("pAI") + ..()

/decl/job_ban_section/antagonist
	name = "Antagonist Positions"
	colour = "ffeeaa"
	section_ban = "Syndicate"
	row_length = 4

	other_bans = list(
		"traitor" = "Traitor",
		"changeling" = "Changeling",
		"operative" = "Nuke&nbsp;Operative",
		"revolutionary" = "Revolutionary",
		"cultist" = "Cultist",
		"wizard" = "Wizard",
		SPECIAL_ROLE_HIVE = "Hostile&nbsp;Hive",
		"Emergency Response Team" = "Emergency Response Team"
		// Removed Malf-bans because they're a pain to impliment
		//"malf AI" = "Malf&nbsp;AI",
		//"alien candidate" = "Alien",
		//"infested monkey" = "Infested&nbsp;Monkey"
	)

/decl/job_ban_section/other_races
	name = "Other Races"
	colour = "ccccff" // BLUE, because I have no idea what other color to make this
	other_bans = list("Dionaea" = "Dionaea")

// There's only one race here, so the title isn't a button.
/decl/job_ban_section/other_races/get_title(datum/admins/admin, mob/M)
	return name

/decl/job_ban_section/other_races/get_section_bans()
	return list()