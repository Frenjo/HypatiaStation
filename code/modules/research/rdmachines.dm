//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:33

//All devices that link into the R&D console fall into thise type for easy identification and some shared procs.

#define MAX_QUEUED_BUILDS 50

/obj/machinery/r_n_d
	name = "\improper R&D device"
	icon = 'icons/obj/machines/research.dmi'
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE

	var/busy = FALSE
	var/hacked = FALSE
	var/disabled = FALSE
	var/shocked = FALSE
	var/list/wires = list()
	var/hack_wire
	var/disable_wire
	var/shock_wire

	var/obj/machinery/computer/rdconsole/linked_console

	// The DESIGN_TYPE_* flag of the designs that this can build, or null if it doesn't build anything.
	var/build_type = null
	var/build_animation = null						// The icon state to flick when starting to build something.
	var/list/datum/build_order/build_queue			// Lazy list of everything waiting to be built, in order.
	var/datum/build_order/currently_building = null	// The order being built right now, this is no longer in the queue.

/obj/machinery/r_n_d/initialise()
	. = ..()
	wires["Red"] = 0
	wires["Blue"] = 0
	wires["Green"] = 0
	wires["Yellow"] = 0
	wires["Black"] = 0
	wires["White"] = 0
	var/list/w = list("Red", "Blue", "Green", "Yellow", "Black", "White")
	hack_wire = pick(w)
	w -= hack_wire
	shock_wire = pick(w)
	w -= shock_wire
	disable_wire = pick(w)
	w -= disable_wire

/obj/machinery/r_n_d/Destroy()
	linked_console?.unlink_device(src)
	build_queue = null
	currently_building = null
	return ..()

/obj/machinery/r_n_d/refresh_parts()
	if(isnull(build_type))
		return ..()
	var/total_rating = 0
	for(var/obj/item/reagent_holder/glass/container in component_parts)
		total_rating += container.reagents.maximum_volume
	create_reagents(total_rating) // Holder for the reagents used as materials.
	total_rating = 0
	for(var/obj/item/stock_part/matter_bin/bin in component_parts)
		total_rating += bin.rating
	GET_COMPONENT(container, /datum/component/material_container)
	container.set_max_capacity(total_rating * 75000)

// Keeps trying to build whatever is next, in case the machine has regained power or been given more materials.
/obj/machinery/r_n_d/process()
	if(!length(build_queue))
		return PROCESS_KILL
	build_next()

/obj/machinery/r_n_d/attack_hand(mob/user)
	if(shocked)
		shock(user, 50)
	if(panel_open)
		var/dat
		dat += "[name] Wires:<BR>"
		for(var/wire in wires)
			dat += "[wire] Wire: <A href='byond://?src=\ref[src];wire=[wire];cut=1'>[wires[wire] ? "Mend" : "Cut"]</A> <A href='byond://?src=\ref[src];wire=[wire];pulse=1'>Pulse</A><BR>"
		dat += "The red light is [disabled ? "off" : "on"].<BR>"
		dat += "The green light is [shocked ? "off" : "on"].<BR>"
		dat += "The blue light is [hacked ? "off" : "on"].<BR>"
		SHOW_BROWSER(user, "<HTML><HEAD><TITLE>[name] Hacking</TITLE></HEAD><BODY>[dat]</BODY></HTML>","window=hack_win")
	return

// This runs first for every item, so it blocks all item interactions while unusable.
/obj/machinery/r_n_d/attack_tool(obj/item/tool, mob/user)
	if(disabled)
		to_chat(user, "\The [src] appears to not be working!")
		return TRUE
	if(busy || (isnotnull(currently_building) && (isscrewdriver(tool) || iscrowbar(tool))))
		to_chat(user, SPAN_WARNING("\The [src] is busy. Please wait for completion of previous operation."))
		return TRUE
	if(stat) // It can still be opened and dismantled without any power, but nothing else.
		..()
		return TRUE

	if(shocked)
		shock(user, 50)

	return ..()

// Machines can't be used by a console while they're open.
/obj/machinery/r_n_d/on_panel_toggled(mob/user)
	. = ..()
	if(panel_open)
		linked_console?.unlink_device(src)

// Pours any stored reagents back into the beakers.
/obj/machinery/r_n_d/dismantle()
	for(var/obj/item/reagent_holder/glass/beaker/beaker in component_parts)
		reagents.trans_to(beaker, reagents.total_volume)
	return ..()

// Returns TRUE if the machine holds enough of every material and reagent that the provided design needs.
/obj/machinery/r_n_d/proc/has_materials(datum/design/D)
	GET_COMPONENT(container, /datum/component/material_container)
	for(var/material_type, material_amount in D.materials)
		if(ispath(material_type, /decl/material))
			if(!container.can_remove_amount(material_type, material_amount))
				return FALSE
		else if(!reagents.has_reagent(material_type, material_amount))
			return FALSE
	return TRUE

// Removes every material and reagent that the provided design needs from the machine.
/obj/machinery/r_n_d/proc/remove_materials(datum/design/D)
	GET_COMPONENT(container, /datum/component/material_container)
	for(var/material_type, material_amount in D.materials)
		if(ispath(material_type, /decl/material))
			container.remove_amount(material_type, material_amount)
		else
			reagents.remove_reagent(material_type, material_amount)

/*
 * queue_design()
 *
 * Adds one or more copies of the provided design to the end of the build queue.
 * Materials aren't used until each copy starts being built.
 * Returns TRUE if they were added, otherwise tells the user why not and returns FALSE.
 */
/obj/machinery/r_n_d/proc/queue_design(datum/design/design, amount, mob/user)
	if(!(design.build_type & build_type))
		return FALSE
	if(length(build_queue) + amount > MAX_QUEUED_BUILDS)
		to_chat(user, SPAN_WARNING("\The [src]'s build queue is full."))
		return FALSE

	for(var/i in 1 to amount)
		LAZYADD(build_queue, new /datum/build_order(design, user.key))
	global.PCmachinery.machines |= src // Processing stops whenever the queue is empty.
	build_next()
	return TRUE

// Returns a description of why the next design in the queue can't be built yet, or null if it can be.
// The queue must not be empty.
/obj/machinery/r_n_d/proc/get_queue_problem()
	if(stat & (NOPOWER | BROKEN))
		return "No power"
	if(disabled)
		return "Not responding"
	if(isnull(linked_console))
		return "Not linked"
	if(!has_materials(build_queue[1].design))
		return "Not enough materials"
	return null

/*
 * build_next()
 *
 * Starts building the first design in the queue, as long as nothing else is being built and nothing is stopping it.
 * finish_build() calls this again afterwards, so the queue carries on by itself.
 */
/obj/machinery/r_n_d/proc/build_next()
	if(isnotnull(currently_building) || !length(build_queue))
		return
	if(isnotnull(get_queue_problem()))
		return

	var/datum/build_order/order = build_queue[1]
	var/datum/design/design = order.design
	LAZYREMOVE(build_queue, order)
	currently_building = order

	remove_materials(design)
	order.reliability = linked_console.files.get_design_reliability(design) // It could be unlinked while building.
	flick(build_animation, src)
	spawn(design.build_time)
		if(!GC_DESTROYED(src))
			finish_build()

// Creates whatever was being built, then moves on to the next design in the queue.
/obj/machinery/r_n_d/proc/finish_build()
	var/datum/build_order/order = currently_building
	var/datum/design/design = order.design
	currently_building = null

	var/power = 2000
	for(var/material_type, material_amount in design.materials)
		power += round(material_amount / 5)
	use_power(power)

	if(isnotnull(design.build_path))
		var/obj/new_item = new design.build_path(src)
		if(new_item.type == /obj/item/backpack/holding)
			new_item.investigate_log("built by [order.user_key]", "singulo")
		new_item.reliability = order.reliability
		new_item.forceMove(loc)

	build_next()
	update_console()

// Updates the linked console's window for anyone who has it open.
/obj/machinery/r_n_d/proc/update_console()
	if(isnotnull(linked_console))
		global.PCnanoui.update_uis(linked_console)

/obj/machinery/r_n_d/Topic(href, href_list)
	if(..())
		return
	usr.set_machine(src)
	add_fingerprint(usr)
	if(href_list["pulse"])
		var/temp_wire = href_list["wire"]
		if(!ismultitool(usr.get_active_hand()))
			to_chat(usr, SPAN_WARNING("You need a multitool!"))
		else
			if(wires[temp_wire])
				to_chat(usr, SPAN_WARNING("You can't pulse a cut wire."))
			else
				if(hack_wire == href_list["wire"])
					hacked = !hacked
					spawn(100)
						hacked = !hacked
				if(disable_wire == href_list["wire"])
					disabled = !disabled
					shock(usr, 50)
					spawn(100)
						disabled = !disabled
				if(shock_wire == href_list["wire"])
					shocked = !shocked
					shock(usr, 50)
					spawn(100)
						shocked = !shocked
	if(href_list["cut"])
		if(!iswirecutter(usr.get_active_hand()))
			to_chat(usr, SPAN_WARNING("You need wirecutters!"))
		else
			var/temp_wire = href_list["wire"]
			wires[temp_wire] = !wires[temp_wire]
			if(hack_wire == temp_wire)
				hacked = !hacked
			if(disable_wire == temp_wire)
				disabled = !disabled
				shock(usr, 50)
			if(shock_wire == temp_wire)
				shocked = !shocked
				shock(usr, 50)
	updateUsrDialog()

/*
 * Build Orders
 *
 * A single design waiting to be built by an R&D machine.
 */
/datum/build_order
	var/datum/design/design	// The design to build.
	var/user_key			// The key of whoever ordered it.
	var/reliability = 100	// The reliability that it'll be built with, this is set once building starts.

/datum/build_order/New(datum/design/design, user_key)
	. = ..()
	src.design = design
	src.user_key = user_key

#undef MAX_QUEUED_BUILDS