//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/obj/machinery/computer/records/secure_data//TODO:SANITY
	name = "security records"
	desc = "Used to view and edit personnel security records."
	icon_state = "security"
	req_one_access = list(ACCESS_SECURITY, ACCESS_FORENSICS_LOCKERS)
	board_path = /obj/item/circuitboard/secure_data

	light_color = "#a91515"

	record_type = "Security"

	var/datum/record/active_security = null

/obj/machinery/computer/records/secure_data/get_extra_header()
	return "<th>Criminal Status</th>"

/obj/machinery/computer/records/secure_data/get_extra_cell(datum/record/general_record)
	return "<td>[get_criminal_status(general_record) || "No Record."]</td>"

/obj/machinery/computer/records/secure_data/get_row_style(datum/record/general_record)
	switch(get_criminal_status(general_record))
		if("*Arrest*")
			return "'background-color:#DC143C;'"
		if("Incarcerated", "Parolled")
			return "'background-color:#CD853F;'"
		if("Released")
			return "'background-color:#3BB9FF;'"
		if("None")
			return "'background-color:#00FF7F;'"
		if(null)
			return "'background-color:#FFFFFF;'"

// Returns the criminal status of the person that a general record is for, or null if they don't have a security record.
/obj/machinery/computer/records/secure_data/proc/get_criminal_status(datum/record/general_record)
	for_no_type_check(var/datum/record/E, GLOBL.data_core.security)
		if(E.fields["name"] == general_record.fields["name"] && E.fields["id"] == general_record.fields["id"])
			return E.fields["criminal"]
	return null

/obj/machinery/computer/records/secure_data/get_extra_record()
	if(isnull(active_security) || !GLOBL.data_core.security.Find(active_security))
		return "<B>Security Record Lost!</B><BR><A href='byond://?src=\ref[src];choice=New Record (Security)'>New Security Record</A><BR><BR>"

	. = "<BR>\n<CENTER><B>Security Data</B></CENTER><BR>\nCriminal Status: [get_field_link(active_security, "criminal")]<BR>\n<BR>\n"
	. += "Minor Crimes: [get_field_link(active_security, "mi_crim")]<BR>\nDetails: [get_field_link(active_security, "mi_crim_d")]<BR>\n<BR>\n"
	. += "Major Crimes: [get_field_link(active_security, "ma_crim")]<BR>\nDetails: [get_field_link(active_security, "ma_crim_d")]<BR>\n<BR>\n"
	. += "Important Notes:<BR>\n\t[get_field_link(active_security, "notes")]<BR>\n<BR>\n<CENTER><B>Comments/Log</B></CENTER><BR>"
	var/counter = 1
	while(active_security.fields["com_[counter]"])
		. += "[active_security.fields["com_[counter]"]]<BR><A href='byond://?src=\ref[src];choice=Delete Entry;del_c=[counter]'>Delete Entry</A><BR><BR>"
		counter++
	. += "<A href='byond://?src=\ref[src];choice=Add Entry'>Add Entry</A><BR><BR>"
	. += "<A href='byond://?src=\ref[src];choice=Delete Record (Security)'>Delete Record (Security Only)</A><BR><BR>"

/obj/machinery/computer/records/secure_data/get_printed_extra_record()
	if(isnull(active_security) || !GLOBL.data_core.security.Find(active_security))
		return "<B>Security Record Lost!</B><BR>"

	. = "<BR>\n<CENTER><B>Security Data</B></CENTER><BR>\nCriminal Status: [active_security.fields["criminal"]]<BR>\n<BR>\n"
	. += "Minor Crimes: [active_security.fields["mi_crim"]]<BR>\nDetails: [active_security.fields["mi_crim_d"]]<BR>\n<BR>\n"
	. += "Major Crimes: [active_security.fields["ma_crim"]]<BR>\nDetails: [active_security.fields["ma_crim_d"]]<BR>\n<BR>\n"
	. += "Important Notes:<BR>\n\t[active_security.fields["notes"]]<BR>\n<BR>\n<CENTER><B>Comments/Log</B></CENTER><BR>"
	var/counter = 1
	while(active_security.fields["com_[counter]"])
		. += "[active_security.fields["com_[counter]"]]<BR>"
		counter++

/obj/machinery/computer/records/secure_data/handle_choice(mob/user, choice, list/href_list)
	if(!GLOBL.data_core.security.Find(active_security))
		active_security = null

	switch(choice)
		if("Add Entry")
			if(isnull(active_security))
				return
			var/datum/record/record = active_security
			var/comment = copytext(sanitize(input(user, "Add Comment:", "Secure. records", null, null) as message), 1, MAX_MESSAGE_LEN)
			if(!comment || !can_edit(user) || record != active_security)
				return
			var/counter = 1
			while(record.fields["com_[counter]"])
				counter++
			record.fields["com_[counter]"] = "Made by [authenticated] ([rank]) on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GLOBL.game_year]<BR>[comment]"

		if("Delete Entry")
			var/entry = "com_[href_list["del_c"]]"
			if(active_security?.fields[entry])
				active_security.fields[entry] = "<B>Deleted</B>"

		if("New Record (Security)")
			if(isnull(active_general) || isnotnull(active_security))
				return
			var/datum/record/R = new /datum/record()
			R.fields["name"] = active_general.fields["name"]
			R.fields["id"] = active_general.fields["id"]
			R.name = "Security Record #[R.fields["id"]]"
			R.fields["criminal"] = "None"
			R.fields["mi_crim"] = "None"
			R.fields["mi_crim_d"] = "No minor crime convictions."
			R.fields["ma_crim"] = "None"
			R.fields["ma_crim_d"] = "No major crime convictions."
			R.fields["notes"] = "No notes."
			GLOBL.data_core.security += R
			active_security = R

		if("Delete Record (Security)")
			if(isnotnull(active_security))
				ask_to_confirm("<h5>Are you sure you wish to delete the record (Security Portion Only)?</h5>", "Delete Record (Security) Execute")

		if("Delete Record (Security) Execute")
			temp = null
			QDEL_NULL(active_security)

		if("Change Criminal Status")
			temp = null
			if(isnull(active_security) || !(href_list["criminal2"] in list("None", "*Arrest*", "Incarcerated", "Parolled", "Released")))
				return
			active_security.fields["criminal"] = href_list["criminal2"]
			for(var/mob/living/carbon/human/H in GLOBL.player_list)
				BITSET(H.hud_updateflag, WANTED_HUD)

		else
			return ..()

/obj/machinery/computer/records/secure_data/get_records()
	return GLOBL.data_core.security

/obj/machinery/computer/records/secure_data/scramble_job_field(datum/record/record)
	record.fields["criminal"] = pick("None", "*Arrest*", "Incarcerated", "Parolled", "Released")

/obj/machinery/computer/records/secure_data/open_record(datum/record/general_record)
	. = ..()
	active_security = null
	for_no_type_check(var/datum/record/E, GLOBL.data_core.security)
		if(E.fields["name"] == general_record.fields["name"] || E.fields["id"] == general_record.fields["id"])
			active_security = E

/obj/machinery/computer/records/secure_data/close_records()
	. = ..()
	active_security = null

/obj/machinery/computer/records/secure_data/is_record_open(datum/record/record)
	return ..() || record == active_security

/obj/machinery/computer/records/secure_data/delete_open_records()
	. = ..()
	QDEL_NULL(active_security)

/obj/machinery/computer/records/secure_data/edit_field(mob/user, field)
	switch(field)
		if("mi_crim", "mi_crim_d", "ma_crim", "ma_crim_d", "notes", "criminal")
			if(isnull(active_security))
				return
		else
			return ..()

	switch(field)
		if("mi_crim")
			ask_for_text(user, active_security, field, "Please input minor disabilities list:")
		if("mi_crim_d")
			ask_for_text(user, active_security, field, "Please summarize minor dis.:", TRUE)
		if("ma_crim")
			ask_for_text(user, active_security, field, "Please input major diabilities list:")
		if("ma_crim_d")
			ask_for_text(user, active_security, field, "Please summarize major dis.:", TRUE)
		if("notes")
			ask_for_text(user, active_security, field, "Please summarize notes:", TRUE)
		if("criminal")
			temp = "<h5>Criminal Status:</h5>"
			temp += "<ul>"
			for(var/status in list("None", "*Arrest*", "Incarcerated", "Parolled", "Released"))
				temp += "<li><a href='byond://?src=\ref[src];choice=Change Criminal Status;criminal2=[status]'>[status]</a></li>"
			temp += "</ul>"

/obj/machinery/computer/records/secure_data/detective_computer
	icon_state = "messyfiles"