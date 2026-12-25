//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:33

/*
Research and Development (R&D) Console

This is the main work horse of the R&D system. It contains the menus/controls for the Destructive Analyser, Protolathe, and Circuit
imprinter. It also contains the /datum/research holder with all the known/possible technology paths and device designs.

Basic use: When it first is created, it will attempt to link up to related devices within 3 squares. It'll only link up if they
aren't already linked to another console. Any consoles it cannot link up with (either because all of a certain type are already
linked or there aren't any in range), you'll just not have access to that menu. In the settings menu, there are menu options that
allow a player to attempt to re-sync with nearby consoles. You can also force it to disconnect from a specific console.

Building things and managing a machine's stored materials do NOT require toxins access, but everything else does. This is checked again
every time that someone presses a button. You can also lock the console in the settings if you're feeling paranoid and you don't want
anyone messing with it who doesn't have toxins access.

The window itself is in rdconsole_ui.dm, and the build queues belong to the machines in rdmachines.dm.

When a R&D console is destroyed or even partially disassembled, you lose all research data on it. However, there are two ways around
this dire fate:
- The easiest way is to go to the settings menu and select "Sync Database with Network." That causes it to upload (but not download)
it's data to every other device in the game. Each console has a "disconnect from network" option that'll will cause data base sync
operations to skip that console. This is useful if you want to make a "public" R&D console or, for example, give the engineers
a circuit imprinter with certain designs on it and don't want it accidentally updating. The downside of this method is that you have
to have physical access to the other console to send data back. Note: An R&D console is on CentCom so if a random griffan happens to
cause a ton of data to be lost, an admin can go send it back.
- The second method is with Technology Disks and Design Disks. Each of these disks can hold a single technology or design datum in
it's entirety. You can then take the disk to any R&D console and upload it's data to it. This method is a lot more secure (since it
won't update every console in existence) but it's more of a hassle to do. Also, the disks can be stolen.
*/

/obj/machinery/computer/rdconsole
	name = "\improper R&D console"
	icon_state = "rdcomp"
	board_path = /obj/item/circuitboard/rdconsole

	req_access = list(ACCESS_RESEARCH) // Data and setting manipulation requires scientist access.

	light_color = "#a97faa"

	var/datum/research/files				// Stores all the collected research data.
	var/obj/item/disk/loaded_disk = null	// The loaded technology or design disk.

	var/obj/machinery/r_n_d/destructive_analyser/linked_destroy = null	// Linked Destructive Analyser
	var/obj/machinery/r_n_d/protolathe/linked_lathe = null				// Linked Protolathe
	var/obj/machinery/r_n_d/circuit_imprinter/linked_imprinter = null	// Linked Circuit Imprinter

	var/id = 0 // ID of the computer (for server restrictions).
	var/sync = TRUE // If sync = FALSE, it doesn't show up on Server Control Console
	var/syncing = FALSE // If TRUE, it's currently syncing with the network.
	var/locked = FALSE // If TRUE, nothing can be used until someone with access unlocks it.

/obj/machinery/computer/rdconsole/initialise()
	. = ..()
	files = new /datum/research() // Sets up the research data holder.
	sync_devices()

/obj/machinery/computer/rdconsole/Destroy()
	unlink_device(linked_destroy)
	unlink_device(linked_lathe)
	unlink_device(linked_imprinter)
	loaded_disk = null
	QDEL_NULL(files)
	return ..()

/obj/machinery/computer/rdconsole/proc/sync_devices() //Makes sure it is properly sync'ed up with the devices attached to it (if any).
	for(var/obj/machinery/r_n_d/D in oview(3, src))
		if(isnotnull(D.linked_console) || D.disabled || D.panel_open)
			continue
		if(istype(D, /obj/machinery/r_n_d/destructive_analyser))
			if(isnull(linked_destroy))
				linked_destroy = D
				D.linked_console = src
		else if(istype(D, /obj/machinery/r_n_d/protolathe))
			if(isnull(linked_lathe))
				linked_lathe = D
				D.linked_console = src
		else if(istype(D, /obj/machinery/r_n_d/circuit_imprinter))
			if(isnull(linked_imprinter))
				linked_imprinter = D
				D.linked_console = src

// Unlinks a device, which also empties its build queue. Anything already being built will still be finished.
/obj/machinery/computer/rdconsole/proc/unlink_device(obj/machinery/r_n_d/device)
	if(isnull(device))
		return
	if(device == linked_destroy)
		linked_destroy = null
	else if(device == linked_lathe)
		linked_lathe = null
	else if(device == linked_imprinter)
		linked_imprinter = null
	device.linked_console = null
	device.build_queue = null

// Have it automatically push research to the centcom server so wild griffins can't fuck up R&D's work --NEO
/obj/machinery/computer/rdconsole/proc/grief_protection()
	FOR_MACHINES_TYPED(server, /obj/machinery/r_n_d/server/centcom)
		server.files.copy_from(files)

/*	Instead of calling this every tick, it is only being called when needed
/obj/machinery/computer/rdconsole/process()
	griefProtection()
*/

/obj/machinery/computer/rdconsole/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(stat & (BROKEN | NOPOWER))
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE

	if(emagged)
		to_chat(user, SPAN_WARNING("\The [src]'s security protocols have already been disabled!"))
		return FALSE
	to_chat(user, SPAN_WARNING("You disable \the [src]'s security protocols."))
	playsound(src, 'sound/effects/sparks/sparks4.ogg', 75, 1)
	emagged = TRUE
	files.show_hidden_designs = TRUE
	files.refresh_research()
	global.PCnanoui.update_uis(src)
	return TRUE

/obj/machinery/computer/rdconsole/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	gloves.download_research(src, files, ninja, suit)
	return TRUE

/obj/machinery/computer/rdconsole/attack_by(obj/item/I, mob/user)
	// Loading a disk into it.
	if(istype(I, /obj/item/disk))
		if(isnotnull(loaded_disk))
			to_chat(user, SPAN_WARNING("A disk is already loaded into the machine."))
			return TRUE
		if(!istype(I, /obj/item/disk/tech) && !istype(I, /obj/item/disk/design))
			to_chat(user, SPAN_WARNING("Machine cannot accept disks in that format."))
			return TRUE

		user.drop_item()
		I.forceMove(src)
		loaded_disk = I
		to_chat(user, SPAN_INFO("You add the disk to the machine!"))
		global.PCnanoui.update_uis(src)
		return TRUE
	return ..()

/obj/machinery/computer/rdconsole/attack_hand(mob/user)
	if(..())
		return
	user.set_machine(src)
	ui_interact(user)

// Returns TRUE if the item is reliable enough to raise any tech levels.
/obj/machinery/computer/rdconsole/proc/can_learn_techs_from(obj/item/item)
	return item.reliability >= 90

/*
 * analyse_item()
 *
 * Destroys the item in the linked destructive analyser, learning from any techs that it has.
 */
/obj/machinery/computer/rdconsole/proc/analyse_item()
	var/obj/machinery/r_n_d/destructive_analyser/analyser = linked_destroy // It could be unlinked while it's working.
	analyser.busy = TRUE
	flick("d_analyser_process", analyser)
	spawn(2.4 SECONDS)
		if(GC_DESTROYED(analyser))
			return
		analyser.busy = FALSE
		if(!GC_DESTROYED(src))
			finish_analysis(analyser)

/obj/machinery/computer/rdconsole/proc/finish_analysis(obj/machinery/r_n_d/destructive_analyser/analyser)
	var/obj/item/item = analyser.loaded_item
	if(isnull(item))
		return

	if(analyser.hacked)
		notice = "<b>[item.name]</b> destroyed. No data was received."
	else
		notice = learn_from_item(item)
		if(isnotnull(linked_lathe)) // Also sends salvaged materials to a linked protolathe, if any.
			GET_COMPONENT_FROM(lathe_container, /datum/component/material_container, linked_lathe)
			lathe_container.add_materials(item.matter_amounts, analyser.decon_mod)

	for(var/mob/living/victim in item.contents)
		victim.death()
	var/obj/item/stack/sheet/sheets = item
	if(istype(sheets) && sheets.amount > 1) // Only deconstructs one sheet at a time instead of the entire stack.
		sheets.use(1)
	else
		qdel(analyser.unload_item())
	use_power(250)
	global.PCnanoui.update_uis(src)

// Learns everything possible from an item, and returns a description of what that was.
/obj/machinery/computer/rdconsole/proc/learn_from_item(obj/item/item)
	var/existing_ready_nodes = files.count_ready_nodes()
	var/list/raised_techs = list()
	if(can_learn_techs_from(item))
		for_no_type_check_assoc(var/decl/tech/tech_type, tech_level, item.origin_tech)
			if(files.update_tech(tech_type, tech_level))
				raised_techs.Add("[tech_type::short_name] is now level [files.tech_levels[tech_type]]")
	if(item.reliability < 100 && item.crit_fail)
		files.update_design(item.type)
	files.add_hidden_designs()

	var/result = "<b>[item.name]</b> analysed. "
	result += length(raised_techs) ? "[english_list(raised_techs)]." : "Nothing new was learned."
	var/new_ready_nodes = files.count_ready_nodes() - existing_ready_nodes
	if(new_ready_nodes)
		result += " [new_ready_nodes] new node\s ready to research."
	return result

/*
 * sync_with_network()
 *
 * Shares research with every working server that the console has access to.
 */
/obj/machinery/computer/rdconsole/proc/sync_with_network()
	syncing = TRUE
	notice = "Syncing with the research network..."
	grief_protection() //Putting this here because I dont trust the sync process
	spawn(3 SECONDS)
		if(!GC_DESTROYED(src))
			finish_sync()

/obj/machinery/computer/rdconsole/proc/finish_sync()
	syncing = FALSE
	var/failed_servers = 0
	FOR_MACHINES_SUBTYPED(server, /obj/machinery/r_n_d/server)
		if(server.disabled)
			continue
		var/is_centcom = istype(server, /obj/machinery/r_n_d/server/centcom)
		var/can_upload = (id in server.id_with_upload) || is_centcom
		var/can_download = ((id in server.id_with_download) && !is_centcom) || server.hacked
		if(!can_upload && !can_download)
			continue
		if(server.has_failed())
			failed_servers++
			continue

		if(can_upload)
			server.files.copy_from(files)
		if(can_download)
			files.copy_from(server.files)
		if(!is_centcom)
			server.produce_heat()
	notice = "Database synced with the research network."
	if(failed_servers)
		notice += " [failed_servers] server\s failed to respond."
	global.PCnanoui.update_uis(src)

// Forgets everything that has been researched, except for what's still on the servers.
/obj/machinery/computer/rdconsole/proc/reset_database()
	grief_protection()
	qdel(files)
	files = new /datum/research()
	files.show_hidden_designs = emagged
	files.refresh_research()
	notice = "Database reset."

/obj/machinery/computer/rdconsole/core
	name = "core R&D console"
	id = 1

/obj/machinery/computer/rdconsole/robotics
	name = "robotics R&D console"
	id = 2
	req_access = null
	req_access = list(ACCESS_ROBOTICS)