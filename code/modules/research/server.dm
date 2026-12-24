#define RDSERVER_POWER_USAGE 600 // With basic parts, better ones lower this.

/obj/machinery/r_n_d/server
	name = "\improper R&D server"
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "server"

	power_usage = alist(
		USE_POWER_IDLE = RDSERVER_POWER_USAGE
	)

	req_access = list(ACCESS_RD) //Only the R&D can change server settings.
	light_color = "#a97faa"

	var/delay = 10
	var/datum/research/files
	var/health = 100
	var/list/id_with_upload = list()		//List of R&D consoles with upload to server access.
	var/list/id_with_download = list()	//List of R&D consoles with download from server access.
	var/id_with_upload_string = ""		//String versions for easy editing in map editor.
	var/id_with_download_string = ""
	var/server_id = 0
	var/operating_temperature = 100 + T0C // The temperature that this tries to heat its surroundings to. Better parts lower this.

/obj/machinery/r_n_d/server/initialise()
	. = ..()
	if(isnull(files))
		files = new /datum/research()
	var/list/temp_list
	if(!length(id_with_upload))
		temp_list = list()
		temp_list = splittext(id_with_upload_string, ";")
		for(var/N in temp_list)
			id_with_upload.Add(text2num(N))
	if(!length(id_with_download))
		temp_list = list()
		temp_list = splittext(id_with_download_string, ";")
		for(var/N in temp_list)
			id_with_download.Add(text2num(N))

// This is done in late_initialise() so every server on the map has registered with the machinery process by the time it runs.
/obj/machinery/r_n_d/server/late_initialise()
	. = ..()
	if(!server_id)
		assign_server_id()

/obj/machinery/r_n_d/server/Destroy()
	griefProtection()
	return ..()

/obj/machinery/r_n_d/server/add_parts()
	component_parts = list(
		new /obj/item/circuitboard/rdserver(src),
		new /obj/item/stock_part/scanning_module(src),
		new /obj/item/stack/cable_coil(src),
		new /obj/item/stack/cable_coil(src)
	)
	return TRUE

/obj/machinery/r_n_d/server/refresh_parts()
	var/total_rating = 0
	for(var/obj/item/stock_part/part in src)
		total_rating += part.rating
	total_rating = max(1, total_rating)
	operating_temperature = ((initial(operating_temperature) - T0C) / total_rating) + T0C // Scaled in celsius, not kelvin.
	update_power_usage(USE_POWER_IDLE, RDSERVER_POWER_USAGE / total_rating)

// Takes the lowest ID that isn't being used by another server.
/obj/machinery/r_n_d/server/proc/assign_server_id()
	var/list/used_ids = list()
	FOR_MACHINES_SUBTYPED(server, /obj/machinery/r_n_d/server)
		used_ids.Add(server.server_id)

	var/new_id = 1
	while(new_id in used_ids)
		new_id++
	server_id = new_id

/obj/machinery/r_n_d/server/process()
	var/had_failed = has_failed()
	var/datum/gas_mixture/environment = loc.return_air()
	if(environment.temperature <= T0C)
		health = min(100, health + 1)
	else if(environment.temperature > T20C + 20)
		health = max(0, health - 1)
	if(has_failed())
		corrupt_data(!had_failed)
	if(delay)
		delay--
	else
		produce_heat()
		delay = initial(delay)

// Returns TRUE if this has no health left. It can't store or share anything until it recovers.
/obj/machinery/r_n_d/server/proc/has_failed()
	return health <= 0

/*
 * corrupt_data()
 *
 * Slowly loses tech levels, called for as long as the server has no health left.
 * Any designs which didn't come from a tech node are also forgotten, both when it first fails and whenever a level is lost.
 */
/obj/machinery/r_n_d/server/proc/corrupt_data(just_failed)
	if(just_failed)
		griefProtection()

	var/data_lost = just_failed
	for_no_type_check(var/decl/tech/T, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
		if(files.tech_levels[T.type] > T.starting_level && prob(1))
			files.tech_levels[T.type]--
			data_lost = TRUE
	if(data_lost)
		files.reset_all_designs()

/obj/machinery/r_n_d/server/meteorhit(obj/O)
	griefProtection()
	..()

/obj/machinery/r_n_d/server/emp_act(severity)
	griefProtection()
	..()

/obj/machinery/r_n_d/server/ex_act(severity)
	griefProtection()
	..()

/obj/machinery/r_n_d/server/blob_act()
	griefProtection()
	..()

// Forgets everything that has been researched, after backing it up to Central Command.
/obj/machinery/r_n_d/server/proc/wipe_database()
	griefProtection()
	qdel(files)
	files = new /datum/research()

//Backup files to centcom to help admins recover data after greifer attacks
/obj/machinery/r_n_d/server/proc/griefProtection()
	FOR_MACHINES_TYPED(server, /obj/machinery/r_n_d/server/centcom)
		server.files.copy_from(files)

// Warms the surrounding air towards the operating temperature. This happens regularly, and whenever a console syncs with this.
/obj/machinery/r_n_d/server/proc/produce_heat()
	if(stat & (NOPOWER | BROKEN))
		return
	var/turf/open/T = loc
	if(!istype(T))
		return
	var/datum/gas_mixture/environment = T.return_air()
	if(environment.temperature >= operating_temperature)
		return
	var/datum/gas_mixture/removed = environment.remove(0.25 * environment.total_moles)
	if(isnull(removed))
		return

	// This can't produce more heat than the power that it draws.
	removed.add_thermal_energy(min(removed.get_thermal_energy_change(operating_temperature), power_usage[USE_POWER_IDLE]))
	environment.merge(removed)

/obj/machinery/r_n_d/server/on_panel_toggled(mob/user)
	icon_state = panel_open ? "server_o" : "server"

/obj/machinery/r_n_d/server/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	if(disabled)
		return TRUE
	if(shocked)
		shock(ninja, 50)
		return TRUE
	gloves.download_research(src, files, ninja, suit)
	return TRUE

/obj/machinery/r_n_d/server/attack_hand(mob/user)
	if(disabled)
		return
	if(shocked)
		shock(user, 50)
	return


#undef RDSERVER_POWER_USAGE

/obj/machinery/r_n_d/server/centcom
	name = "\improper CentCom central R&D database"
	server_id = -1

/obj/machinery/r_n_d/server/centcom/process()
	return PROCESS_KILL	//don't need process()


#define RDSCONTROL_SCREEN_MAIN_MENU 0
#define RDSCONTROL_SCREEN_ACCESS_MENU 1
#define RDSCONTROL_SCREEN_DATA_MENU 2
#define RDSCONTROL_SCREEN_TRANSFER_MENU 3
/obj/machinery/computer/rdservercontrol
	name = "\improper R&D server controller"
	icon_state = "rdcomp"
	circuit = /obj/item/circuitboard/rdservercontrol

	var/screen = RDSCONTROL_SCREEN_MAIN_MENU
	var/obj/machinery/r_n_d/server/temp_server
	var/list/servers = list()
	var/list/consoles = list()
	var/badmin = FALSE // If TRUE, this can also use the CentCom server and transfer research between servers. Only set by admins.

/obj/machinery/computer/rdservercontrol/Topic(href, href_list)
	if(..())
		return

	add_fingerprint(usr)
	usr.set_machine(src)
	if(!src.allowed(usr) && !emagged)
		to_chat(usr, SPAN_WARNING("You do not have the required access level."))
		return

	if(href_list["main"])
		screen = RDSCONTROL_SCREEN_MAIN_MENU

	else if(href_list["access"] || href_list["data"] || href_list["transfer"])
		temp_server = null
		consoles = list()
		servers = list()
		FOR_MACHINES_SUBTYPED(server, /obj/machinery/r_n_d/server)
			if(server.server_id == text2num(href_list["access"]) || server.server_id == text2num(href_list["data"]) || server.server_id == text2num(href_list["transfer"]))
				temp_server = server
				break
		if(href_list["access"])
			screen = RDSCONTROL_SCREEN_ACCESS_MENU
			FOR_MACHINES_TYPED(console, /obj/machinery/computer/rdconsole)
				if(console.sync)
					consoles += console
		else if(href_list["data"])
			screen = RDSCONTROL_SCREEN_DATA_MENU
		else if(href_list["transfer"])
			screen = RDSCONTROL_SCREEN_TRANSFER_MENU
			FOR_MACHINES_SUBTYPED(server, /obj/machinery/r_n_d/server)
				if(server == temp_server)
					continue
				servers += server

	else if(href_list["upload_toggle"])
		var/num = text2num(href_list["upload_toggle"])
		if(num in temp_server.id_with_upload)
			temp_server.id_with_upload -= num
		else
			temp_server.id_with_upload += num

	else if(href_list["download_toggle"])
		var/num = text2num(href_list["download_toggle"])
		if(num in temp_server.id_with_download)
			temp_server.id_with_download -= num
		else
			temp_server.id_with_download += num

	else if(href_list["reset_tech"])
		var/choice = alert(usr, "Are you sure you want to reset this technology to its default data? Data lost cannot be recovered.", "Technology Data Reset", "Continue", "Cancel")
		if(choice == "Continue")
			var/decl/tech/tech_type = text2path(href_list["reset_tech"])
			if(ispath(tech_type, /decl/tech))
				temp_server.files.tech_levels[tech_type] = tech_type::starting_level
		temp_server.files.refresh_research()

	else if(href_list["reset_node"])
		var/choice = alert(usr, "Are you sure you want to reset this node? Its designs will be deleted, along with every node that needs it. Data lost cannot be recovered.", "Technology Node Reset", "Continue", "Cancel")
		var/node_type = text2path(href_list["reset_node"])
		if(choice == "Continue" && isnotnull(temp_server) && (node_type in temp_server.files.unlocked_nodes))
			temp_server.files.lock_node(GET_DECL_INSTANCE(node_type))

	else if(href_list["reset_design"])
		var/choice = alert(usr, "Are you sure you want to delete this design? If its node is still researched, it'll reset to its base reliability. Data lost cannot be recovered.", "Design Data Deletion", "Continue", "Cancel")
		if(choice == "Continue")
			temp_server.files.reset_design(text2path(href_list["reset_design"]))

	else if(href_list["send_to"])
		transfer_data(locate(href_list["send_to"]) in servers, usr)

	updateUsrDialog()
	return

// Copies everything on the selected server to another one, mainly so that admins can restore research from CentCom's backup.
/obj/machinery/computer/rdservercontrol/proc/transfer_data(obj/machinery/r_n_d/server/target, mob/user)
	if(!badmin || GC_DESTROYED(temp_server) || GC_DESTROYED(target))
		return
	if(target.disabled || target.has_failed())
		to_chat(user, SPAN_WARNING("\The [target] failed to respond."))
		return

	target.files.copy_from(temp_server.files)
	to_chat(user, SPAN_NOTICE("Research copied from \the [temp_server] to \the [target]."))
	log_admin("[key_name(user)] copied the research on \the [temp_server] to \the [target].")

/obj/machinery/computer/rdservercontrol/attack_hand(mob/user as mob)
	if(stat & (BROKEN | NOPOWER))
		return
	user.set_machine(src)
	var/dat = ""

	switch(screen)
		if(RDSCONTROL_SCREEN_MAIN_MENU) //Main Menu
			dat += "Connected Servers:<BR><BR>"
			FOR_MACHINES_SUBTYPED(server, /obj/machinery/r_n_d/server)
				if(istype(server, /obj/machinery/r_n_d/server/centcom) && !badmin)
					continue
				dat += "[server.name] (#[server.server_id]) || "
				dat += "<A href='byond://?src=\ref[src];access=[server.server_id]'> Access Rights</A> | "
				dat += "<A href='byond://?src=\ref[src];data=[server.server_id]'>Data Management</A>"
				if(badmin)
					dat += " | <A href='byond://?src=\ref[src];transfer=[server.server_id]'>Server-to-Server Transfer</A>"
				dat += "<BR>"

		if(RDSCONTROL_SCREEN_ACCESS_MENU) //Access rights menu
			dat += "[temp_server.name] (#[temp_server.server_id]) Access Rights<BR><BR>"
			dat += "Consoles with Upload Access<BR>"
			for(var/obj/machinery/computer/rdconsole/C in consoles)
				var/turf/console_turf = GET_TURF(C)
				dat += "* <A href='byond://?src=\ref[src];upload_toggle=[C.id]'>[console_turf.loc]" //FYI, these are all numeric ids, eventually.
				if(C.id in temp_server.id_with_upload)
					dat += " (Remove)</A><BR>"
				else
					dat += " (Add)</A><BR>"
			dat += "Consoles with Download Access<BR>"
			for(var/obj/machinery/computer/rdconsole/C in consoles)
				var/turf/console_turf = GET_TURF(C)
				dat += "* <A href='byond://?src=\ref[src];download_toggle=[C.id]'>[console_turf.loc]"
				if(C.id in temp_server.id_with_download)
					dat += " (Remove)</A><BR>"
				else
					dat += " (Add)</A><BR>"
			dat += "<HR><A href='byond://?src=\ref[src];main=1'>Main Menu</A>"

		if(RDSCONTROL_SCREEN_DATA_MENU) //Data Management menu
			dat += "[temp_server.name] (#[temp_server.server_id]) Data Management<BR><BR>"
			dat += "Known Technologies<BR>"
			for_no_type_check_assoc(var/decl/tech/tech_type, tech_level, temp_server.files.tech_levels)
				dat += "* [tech_type::name] "
				dat += "<A href='byond://?src=\ref[src];reset_tech=[tech_type]'>(Reset)</A><BR>" //FYI, these are all strings.
			dat += "Researched Nodes<BR>"
			for(var/node_type in temp_server.files.unlocked_nodes)
				var/decl/tech_node/node = GET_DECL_INSTANCE(node_type)
				if(node.starts_unlocked) // Nothing to reset.
					continue
				dat += "* [node.name] "
				dat += "<A href='byond://?src=\ref[src];reset_node=[node_type]'>(Reset)</A><BR>"
			dat += "Known Designs<BR>"
			for(var/design_type in temp_server.files.known_designs)
				var/datum/design/D = temp_server.files.known_designs[design_type]
				dat += "* [D.name] "
				dat += "<A href='byond://?src=\ref[src];reset_design=[design_type]'>(Delete)</A><BR>"
			dat += "<HR><A href='byond://?src=\ref[src];main=1'>Main Menu</A>"

		if(RDSCONTROL_SCREEN_TRANSFER_MENU) //Server Data Transfer
			dat += "[temp_server.name] (#[temp_server.server_id]) Server to Server Transfer<BR><BR>"
			dat += "Send Data to what server?<BR>"
			for(var/obj/machinery/r_n_d/server/S in servers)
				dat += "[S.name] (#[S.server_id]) <A href='byond://?src=\ref[src];send_to=\ref[S]'> (Transfer)</A><BR>"
			dat += "<HR><A href='byond://?src=\ref[src];main=1'>Main Menu</A>"
	SHOW_BROWSER(user, "<TITLE>R&D Server Control</TITLE><HR>[dat]", "window=server_control;size=575x400")
	onclose(user, "server_control")
	return

/obj/machinery/computer/rdservercontrol/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(stat & (BROKEN | NOPOWER))
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE

	if(emagged)
		to_chat(user, SPAN_WARNING("\The [src]'s security protocols have already been disabled!"))
		return FALSE
	to_chat(user, SPAN_WARNING("You disable \the [src]'s security protocols."))
	playsound(src, 'sound/effects/sparks/sparks4.ogg', 75, 1)
	emagged = TRUE
	updateUsrDialog()
	return TRUE
#undef RDSCONTROL_SCREEN_MAIN_MENU
#undef RDSCONTROL_SCREEN_ACCESS_MENU
#undef RDSCONTROL_SCREEN_DATA_MENU
#undef RDSCONTROL_SCREEN_TRANSFER_MENU


/obj/machinery/r_n_d/server/robotics
	name = "robotics R&D server"
	id_with_upload_string = "1;2"
	id_with_download_string = "1;2"
	server_id = 2

/obj/machinery/r_n_d/server/core
	name = "core R&D server"
	id_with_upload_string = "1"
	id_with_download_string = "1"
	server_id = 1