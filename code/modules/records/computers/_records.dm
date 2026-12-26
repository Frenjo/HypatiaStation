/*
 * Records Consoles
 *
 * These view and edit everyone's general records, the children add whatever is specific to them.
 */
#define RECORDS_SCREEN_LIST 1
#define RECORDS_SCREEN_MAINTENANCE 2
#define RECORDS_SCREEN_RECORD 3
#define RECORDS_SCREEN_SEARCH 4

/obj/machinery/computer/records
	var/record_type = null // What these records are called, this is shown to the user.

	var/obj/item/card/id/scan = null
	var/authenticated = null // The name of whoever is logged in.
	var/rank = null

	var/screen = null
	var/temp = null // A message or menu to show instead of the current screen.
	var/printing = FALSE

	var/datum/record/active_general = null
	var/search_text = null
	var/list/datum/record/search_results = null

	var/sort_by = "name"
	var/sort_order = 1 // -1 = Descending, 1 = Ascending.

/obj/machinery/computer/records/attack_by(obj/item/I, mob/user)
	if(isnull(scan) && istype(I, /obj/item/card/id))
		user.drop_item()
		I.forceMove(src)
		scan = I
		to_chat(user, SPAN_INFO("You insert \the [I]."))
		return TRUE
	return ..()

/obj/machinery/computer/records/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/computer/records/attack_hand(mob/user)
	if(..())
		return
	if(isremotelevel(z))
		to_chat(user, SPAN_WARNING("<b>Unable to establish a connection</b>: ") + "\black You're too far away from the station!")
		return

	var/dat
	if(temp)
		dat = "<TT>[temp]</TT><BR><BR><A href='byond://?src=\ref[src];choice=Clear Screen'>Clear Screen</A>"
	else
		dat = "Confirm Identity: <A href='byond://?src=\ref[src];choice=Confirm Identity'>[(scan ? "[scan.name]" : "----------")]</A><HR>"
		if(!authenticated)
			dat += "<A href='byond://?src=\ref[src];choice=Log In'>{Log In}</A>"
		else
			switch(screen)
				if(RECORDS_SCREEN_LIST)
					dat += get_list_screen()
				if(RECORDS_SCREEN_MAINTENANCE)
					dat += "<B>Records Maintenance</B><HR>"
					dat += "<BR><A href='byond://?src=\ref[src];choice=Delete All Records'>Delete All Records</A><BR><BR><A href='byond://?src=\ref[src];choice=Return'>Back</A>"
				if(RECORDS_SCREEN_RECORD)
					dat += get_record_screen(user)
				if(RECORDS_SCREEN_SEARCH)
					dat += get_search_screen()

	SHOW_BROWSER(user, "<HEAD><TITLE>[record_type] Records</TITLE></HEAD><TT>[dat]</TT>", "window=secure_rec;size=600x400")
	onclose(user, "secure_rec")

/obj/machinery/computer/records/proc/get_list_screen()
	. = {"
<p style='text-align:center;'>
<A href='byond://?src=\ref[src];choice=Search Records'>Search Records</A><BR>
<A href='byond://?src=\ref[src];choice=New Record (General)'>New Record</A><BR>
</p>"}
	var/list/headers = list()
	for(var/header, field in list("Name" = "name", "ID" = "id", "Rank" = "rank", "Fingerprints" = "fingerprint"))
		headers += "<A href='byond://?src=\ref[src];choice=Sorting;sort=[field]'>[header]</A>"
	. += get_record_table("Records:", headers, sortRecord(GLOBL.data_core.general, sort_by, sort_order))
	. += "<A href='byond://?src=\ref[src];choice=Record Maintenance'>Record Maintenance</A><br><br>"
	. += "<A href='byond://?src=\ref[src];choice=Log Out'>{Log Out}</A>"

/obj/machinery/computer/records/proc/get_search_screen()
	if(!length(search_results))
		return "ERROR.  String could not be located.<br><br><A href='byond://?src=\ref[src];choice=Return'>Back</A>"
	. = get_record_table("Search Results for '[search_text]':", list("Name", "ID", "Rank", "Fingerprints"), search_results)
	. += "<br><A href='byond://?src=\ref[src];choice=Return'>Return to index.</A>"

// Returns a table with a row for each of the provided general records.
/obj/machinery/computer/records/proc/get_record_table(title, list/headers, list/datum/record/records)
	. = {"
<table style="text-align:center;" cellspacing="0" width="100%">
<tr>
<th>[title]</th>
</tr>
</table>
<table style="text-align:center;" border="1" cellspacing="0" width="100%">
<tr>"}
	for(var/header in headers)
		. += "<th>[header]</th>"
	. += "[get_extra_header()]</tr>"
	for_no_type_check(var/datum/record/R, records)
		. += "<tr style=[get_row_style(R)]><td><A href='byond://?src=\ref[src];choice=Browse Record;d_rec=\ref[R]'>[R.fields["name"]]</a></td>"
		. += "<td>[R.fields["id"]]</td>"
		. += "<td>[R.fields["rank"]]</td>"
		. += "<td>[R.fields["fingerprint"]]</td>"
		. += "[get_extra_cell(R)]</tr>"
	. += "</table><hr width='75%' />"

// The header and cells of an extra column in the tables, along with what each row looks like.
/obj/machinery/computer/records/proc/get_extra_header()
	return null

/obj/machinery/computer/records/proc/get_extra_cell(datum/record/general_record)
	return null

/obj/machinery/computer/records/proc/get_row_style(datum/record/general_record)
	return null

/obj/machinery/computer/records/proc/get_record_screen(mob/user)
	. = "<CENTER><B>[record_type] Record</B></CENTER><BR>"
	if(isnotnull(active_general) && GLOBL.data_core.general.Find(active_general))
		var/icon/front = new(active_general.fields["photo"], dir = SOUTH)
		var/icon/side = new(active_general.fields["photo"], dir = WEST)
		SEND_RSC(user, front, "front.png")
		SEND_RSC(user, side, "side.png")
		. += "<table><tr><td>	\
		Name: [get_field_link(active_general, "name")]<BR> \
		ID: [get_field_link(active_general, "id")]<BR>\n	\
		Sex: [get_field_link(active_general, "sex")]<BR>\n	\
		Age: [get_field_link(active_general, "age")]<BR>\n	\
		Rank: [get_field_link(active_general, "rank")]<BR>\n	\
		Fingerprint: [get_field_link(active_general, "fingerprint")]<BR>\n	\
		Physical Status: [active_general.fields["p_stat"]]<BR>\n	\
		Mental Status: [active_general.fields["m_stat"]]<BR>[get_summary()]</td>	\
		<td align = center valign = top>Photo:<br><img src=front.png height=80 width=80 border=4>	\
		<img src=side.png height=80 width=80 border=4></td></tr></table>"
	else
		. += "<B>General Record Lost!</B><BR>"
	. += get_extra_record()
	. += "\n<A href='byond://?src=\ref[src];choice=Delete Record (ALL)'>Delete Record (ALL)</A><BR><BR>\n<A href='byond://?src=\ref[src];choice=Print Record'>Print Record</A><BR>\n<A href='byond://?src=\ref[src];choice=Return'>Back</A><BR>"

// Returns one of a record's fields as a link which edits it.
/obj/machinery/computer/records/proc/get_field_link(datum/record/record, field)
	return "<A href='byond://?src=\ref[src];choice=Edit Field;field=[field]'>[record.fields[field]]</A>"

// Anything extra to show at the end of the general record.
/obj/machinery/computer/records/proc/get_summary()
	return null

// Anything extra to show after the general record.
/obj/machinery/computer/records/proc/get_extra_record()
	return null

// The same as the above, but for when the record is printed.
/obj/machinery/computer/records/proc/get_printed_summary()
	return null

/obj/machinery/computer/records/proc/get_printed_extra_record()
	return null

/obj/machinery/computer/records/Topic(href, href_list)
	if(..())
		return

	if(!GLOBL.data_core.general.Find(active_general))
		active_general = null
	if(usr.contents.Find(src) || (in_range(src, usr) && isturf(loc)) || issilicon(usr))
		usr.set_machine(src)
		handle_choice(usr, href_list["choice"], href_list)

	add_fingerprint(usr)
	updateUsrDialog()

/obj/machinery/computer/records/proc/handle_choice(mob/user, choice, list/href_list)
	switch(choice)
		if("Sorting")
			// Reverses the order if the same column is clicked twice.
			sort_order = (sort_by == href_list["sort"]) ? -sort_order : initial(sort_order)
			sort_by = href_list["sort"]

		// Basic Functions
		if("Clear Screen")
			temp = null

		if("Return")
			screen = RECORDS_SCREEN_LIST
			close_records()

		if("Confirm Identity")
			if(isnotnull(scan))
				if(ishuman(user) && !user.get_active_hand())
					user.put_in_hands(scan)
				else
					scan.forceMove(GET_TURF(src))
				scan = null
			else
				var/obj/item/I = user.get_active_hand()
				if(istype(I, /obj/item/card/id))
					user.drop_item()
					I.forceMove(src)
					scan = I

		if("Log Out")
			authenticated = null
			screen = null
			close_records()

		if("Log In")
			log_in(user)

		// Record Functions
		if("Search Records")
			var/new_search = input(user, "Search String: (Partial Name or ID or Fingerprints or Rank)", "Secure. records", null, null) as text
			if(new_search && can_edit(user))
				search_records(new_search)

		if("Record Maintenance")
			screen = RECORDS_SCREEN_MAINTENANCE
			close_records()

		if("Browse Record")
			var/datum/record/R = locate(href_list["d_rec"])
			if(!GLOBL.data_core.general.Find(R))
				temp = "Record Not Found!"
			else
				open_record(R)

		if("Print Record")
			print_record()

		// Record Deletion
		if("Delete All Records")
			ask_to_confirm("Are you sure you wish to delete all [record_type] records?<br>", "Purge All Records")

		if("Purge All Records")
			purge_records()
			temp = "All [record_type] records deleted."

		if("Delete Record (ALL)")
			if(isnotnull(active_general))
				ask_to_confirm("<h5>Are you sure you wish to delete the record (ALL)?</h5>", "Delete Record (ALL) Execute")

		if("Delete Record (ALL) Execute")
			temp = null
			delete_open_records()

		// Record Creation
		if("New Record (General)")
			close_records()
			active_general = create_general_record()
			clear_manifest()

		// Field Functions
		if("Edit Field")
			edit_field(user, href_list["field"])

		if("Change Rank")
			temp = null
			if(isnotnull(active_general))
				var/new_rank = href_list["rank"]
				active_general.fields["rank"] = new_rank
				if(new_rank in GLOBL.all_jobs)
					active_general.fields["real_rank"] = new_rank
				clear_manifest()

		else
			temp = "This function does not appear to be working at the moment. Our apologies."

/obj/machinery/computer/records/proc/log_in(mob/user)
	if(isAI(user))
		authenticated = user.name
		rank = "AI"
	else if(isrobot(user))
		var/mob/living/silicon/robot/robby = user
		authenticated = robby.name
		rank = "[robby.model.display_name] [robby.braintype]"
	else if(isnotnull(scan) && check_access(scan))
		authenticated = scan.registered_name
		rank = scan.assignment
	else
		return
	screen = RECORDS_SCREEN_LIST
	close_records()

// Returns TRUE if the user can still change things, this has to be checked again after waiting for them to enter something.
/obj/machinery/computer/records/proc/can_edit(mob/user)
	if(!authenticated || user.stat || user.restrained())
		return FALSE
	return in_range(src, user) || issilicon(user)

// Finds every general record which has at least one of the provided words in it.
/obj/machinery/computer/records/proc/search_records(new_search)
	new_search = lowertext(new_search)
	var/list/words = splittext(new_search, " ")
	if(length(words) > 5)
		return // Lets not let them search too greedily.

	search_results = list()
	for_no_type_check(var/datum/record/R, GLOBL.data_core.general)
		var/record_text = "[R.fields["name"]] [R.fields["id"]] [R.fields["fingerprint"]] [R.fields["rank"]]"
		for(var/word in words)
			if(findtext(record_text, word))
				search_results += R
				break
	search_text = new_search
	screen = RECORDS_SCREEN_SEARCH

/obj/machinery/computer/records/proc/open_record(datum/record/general_record)
	active_general = general_record
	screen = RECORDS_SCREEN_RECORD

/obj/machinery/computer/records/proc/close_records()
	active_general = null

/obj/machinery/computer/records/proc/print_record()
	if(printing)
		return
	printing = TRUE
	sleep(5 SECONDS)
	printing = FALSE

	var/obj/item/paper/P = new /obj/item/paper(loc)
	P.name = "paper - '[record_type] Record'"
	P.info = "<CENTER><B>[record_type] Record</B></CENTER><BR>"
	if(isnotnull(active_general) && GLOBL.data_core.general.Find(active_general))
		P.info += "Name: [active_general.fields["name"]] ID: [active_general.fields["id"]]<BR>\nSex: [active_general.fields["sex"]]<BR>\nAge: [active_general.fields["age"]]<BR>\nFingerprint: [active_general.fields["fingerprint"]]<BR>\nPhysical Status: [active_general.fields["p_stat"]]<BR>\nMental Status: [active_general.fields["m_stat"]]<BR>[get_printed_summary()]"
	else
		P.info += "<B>General Record Lost!</B><BR>"
	P.info += "[get_printed_extra_record()]</TT>"

// Shows a question where "Yes" does the provided choice.
/obj/machinery/computer/records/proc/ask_to_confirm(question, choice)
	temp = question
	temp += "<a href='byond://?src=\ref[src];choice=[choice]'>Yes</a><br>"
	temp += "<a href='byond://?src=\ref[src];choice=Clear Screen'>No</a>"

// Returns the list of records that this console is responsible for, which are the ones that it can purge and that EMPs scramble.
/obj/machinery/computer/records/proc/get_records()
	RETURN_TYPE(/list/datum/record)

	return GLOBL.data_core.general

/obj/machinery/computer/records/proc/purge_records()
	close_records()
	for_no_type_check(var/datum/record/R, get_records())
		qdel(R)
	clear_manifest()

// Deletes the open records, along with the medical ones for the same person.
/obj/machinery/computer/records/proc/delete_open_records()
	if(isnull(active_general))
		return
	for_no_type_check(var/datum/record/R, GLOBL.data_core.medical)
		if(R.fields["name"] == active_general.fields["name"] || R.fields["id"] == active_general.fields["id"])
			qdel(R)
	QDEL_NULL(active_general)
	clear_manifest()

/obj/machinery/computer/records/proc/create_general_record()
	RETURN_TYPE(/datum/record)

	var/datum/record/G = new /datum/record()
	G.fields["name"] = "New Record"
	G.fields["id"] = "[add_zero(num2hex(rand(1, 1.6777215E7)), 6)]"
	G.fields["rank"] = "Unassigned"
	G.fields["real_rank"] = "Unassigned"
	G.fields["sex"] = "Male"
	G.fields["age"] = "Unknown"
	G.fields["fingerprint"] = "Unknown"
	G.fields["p_stat"] = "Active"
	G.fields["m_stat"] = "Stable"
	G.fields["species"] = /decl/species/human::name
	GLOBL.data_core.general += G
	return G

// Makes the crew manifest update itself the next time that someone looks at it.
/obj/machinery/computer/records/proc/clear_manifest()
	GLOBL.data_core.pda_manifest?.Cut()

/obj/machinery/computer/records/proc/edit_field(mob/user, field)
	if(isnull(active_general))
		return

	switch(field)
		if("name")
			var/datum/record/record = active_general
			var/new_name = input(user, "Please input name:", "Secure. records", record.fields["name"], null) as text
			if(new_name && length(trim(new_name)) && can_edit(user) && record == active_general)
				record.fields["name"] = new_name
		if("id")
			ask_for_text(user, active_general, field, "Please input id:")
		if("fingerprint")
			ask_for_text(user, active_general, field, "Please input fingerprint hash:")
		if("species")
			ask_for_text(user, active_general, field, "Please enter race:", TRUE)
		if("sex")
			active_general.fields["sex"] = active_general.fields["sex"] == "Male" ? "Female" : "Male"
		if("age")
			var/datum/record/record = active_general
			var/new_age = input(user, "Please input age:", "Secure. records", record.fields["age"], null) as num
			if(new_age && can_edit(user) && record == active_general)
				record.fields["age"] = new_age
		if("rank")
			if(!(rank in list("Head of Personnel", "Captain", "AI")))
				alert(user, "You do not have the required rank to do this!")
				return
			temp = "<h5>Rank:</h5>"
			temp += "<ul>"
			for(var/job_title in GLOBL.all_jobs)
				temp += "<li><a href='byond://?src=\ref[src];choice=Change Rank;rank=[job_title]'>[job_title]</a></li>"
			temp += "</ul>"

// Asks the user for some text to put into one of the open records' fields.
/obj/machinery/computer/records/proc/ask_for_text(mob/user, datum/record/record, field, prompt, multiline = FALSE)
	var/new_text
	if(multiline)
		new_text = input(user, prompt, "Secure. records", record.fields[field], null) as message
	else
		new_text = input(user, prompt, "Secure. records", record.fields[field], null) as text
	new_text = copytext(sanitize(new_text), 1, MAX_MESSAGE_LEN)
	if(new_text && can_edit(user) && is_record_open(record))
		record.fields[field] = new_text

/obj/machinery/computer/records/proc/is_record_open(datum/record/record)
	return record == active_general

/obj/machinery/computer/records/emp_act(severity)
	if(stat & (BROKEN | NOPOWER))
		..(severity)
		return

	for_no_type_check(var/datum/record/R, get_records())
		if(prob(10 / severity))
			switch(rand(1, 6))
				if(1)
					R.fields["name"] = "[pick(pick(GLOBL.first_names_male), pick(GLOBL.first_names_female))] [pick(GLOBL.last_names)]"
				if(2)
					R.fields["sex"] = pick("Male", "Female")
				if(3)
					R.fields["age"] = rand(5, 85)
				if(4)
					scramble_job_field(R)
				if(5)
					R.fields["p_stat"] = pick("*Unconcious*", "Active", "Physically Unfit")
				if(6)
					R.fields["m_stat"] = pick("*Insane*", "*Unstable*", "*Watch*", "Stable")
		else if(prob(1))
			qdel(R)
	clear_manifest()

	..(severity)

// Scrambles the field that's the most important to whoever uses this console.
/obj/machinery/computer/records/proc/scramble_job_field(datum/record/record)
	record.fields["rank"] = pick(GLOBL.all_jobs)

#undef RECORDS_SCREEN_LIST
#undef RECORDS_SCREEN_MAINTENANCE
#undef RECORDS_SCREEN_RECORD
#undef RECORDS_SCREEN_SEARCH