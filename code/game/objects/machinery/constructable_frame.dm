//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/obj/machinery/constructable_frame //Made into a seperate type to make future revisions easier.
	name = "machine frame"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "box_0"
	density = TRUE
	anchored = TRUE

	power_state = USE_POWER_OFF

	var/obj/item/circuitboard/circuit = null
	var/list/components = null
	var/list/req_components = null
	var/list/req_component_names = null
	var/state = 1

/obj/machinery/constructable_frame/proc/update_desc()
	var/D
	if(req_components)
		D = "Requires "
		var/first = 1
		for(var/I in req_components)
			if(req_components[I] > 0)
				D += "[first?"":", "][num2text(req_components[I])] [req_component_names[I]]"
				first = 0
		if(first) // nothing needs to be added, then
			D += "nothing"
		D += "."
	desc = D

/obj/machinery/constructable_frame/machine_frame/attack_tool(obj/item/tool, mob/user)
	switch(state)
		if(1)
			if(iscable(tool))
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(tool, user, src, 2 SECONDS, SPAN_INFO("You start to add cables to the frame."), amount = 5) && state == 1 && cable.use_up(tool, 5))
					to_chat(user, SPAN_INFO("You add cables to the frame."))
					state = 2
					icon_state = "box_1"
				return TRUE

			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, message = SPAN_INFO("You dismantle the frame."), volume = 75))
					new /obj/item/stack/sheet/steel(loc, 5)
					qdel(src)
				return TRUE

		if(2)
			if(iswirecutter(tool))
				var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wirecutters.do_job(tool, user, src, message = SPAN_INFO("You remove the cables.")))
					state = 1
					icon_state = "box_0"
					var/obj/item/stack/cable_coil/A = new /obj/item/stack/cable_coil(loc)
					A.amount = 5
				return TRUE

		if(3)
			if(iscrowbar(tool))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, message = SPAN_INFO("You remove the circuit board[length(components) ? " and other components" : ""].")))
					state = 2
					circuit.forceMove(loc)
					circuit = null
					for(var/obj/item/W in components)
						W.forceMove(loc)
					desc = initial(desc)
					req_components = null
					components = null
					icon_state = "box_1"
				return TRUE

			if(isscrewdriver(tool))
				finish_machine(tool, user)
				return TRUE

	return ..()

/obj/machinery/constructable_frame/machine_frame/attack_by(obj/item/I, mob/user)
	if(I.crit_fail)
		to_chat(user, SPAN_WARNING("This part is faulty, you cannot add this to the machine!"))
		return TRUE

	if(state == 2 && istype(I, /obj/item/circuitboard))
		add_circuit_board(I, user)
		return TRUE

	if(state == 3)
		add_part(I, user)
		return TRUE

	return ..()

/obj/machinery/constructable_frame/machine_frame/proc/add_circuit_board(obj/item/circuitboard/board, mob/user)
	if(board.board_type != "machine")
		to_chat(user, SPAN_WARNING("This frame does not accept circuit boards of this type!"))
		return

	playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
	to_chat(user, SPAN_INFO("You add the circuit board to the frame."))
	circuit = board
	user.drop_item()
	board.forceMove(src)
	icon_state = "box_2"
	state = 3
	components = list()
	req_components = circuit.req_components.Copy()
	for(var/A in circuit.req_components)
		req_components[A] = circuit.req_components[A]
	req_component_names = circuit.req_components.Copy()
	for(var/A in req_components)
		var/cp = A
		var/obj/ct = new cp() // have to quickly instantiate it get name
		req_component_names[A] = ct.name
	if(circuit.frame_desc)
		desc = circuit.frame_desc
	else
		update_desc()
	to_chat(user, desc)

/obj/machinery/constructable_frame/machine_frame/proc/add_part(obj/item/part, mob/user)
	for(var/component_path in req_components)
		if(!istype(part, component_path) || req_components[component_path] <= 0)
			continue

		playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
		if(iscable(part))
			var/obj/item/stack/cable_coil/coil = part
			if(coil.amount > 1)
				var/amount_to_take = min(coil.amount, req_components[component_path]) // amount of cable to take, idealy amount required, but limited by amount provided
				var/obj/item/stack/cable_coil/taken = new /obj/item/stack/cable_coil(src)
				taken.amount = amount_to_take
				taken.update_icon()
				coil.use(amount_to_take)
				components.Add(taken)
				req_components[component_path] -= amount_to_take
				update_desc()
				break

		user.drop_item()
		part.forceMove(src)
		components.Add(part)
		req_components[component_path]--
		update_desc()
		break

	to_chat(user, desc)
	if(part.loc != src && !iscable(part))
		to_chat(user, SPAN_WARNING("You cannot add that component to the machine!"))

// Turns the frame into the finished machine, if it has everything it needs.
/obj/machinery/constructable_frame/machine_frame/proc/finish_machine(obj/item/tool, mob/user)
	for(var/component_path in req_components)
		if(req_components[component_path] > 0)
			return

	var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!screwdriver.do_job(tool, user, src))
		return

	var/obj/machinery/new_machine = new circuit.build_path(loc)
	for_no_type_check(var/obj/item/part, new_machine.component_parts)
		qdel(part)
	new_machine.component_parts = list()
	for_no_type_check(var/atom/movable/mover, src)
		if(circuit.contain_parts) // things like disposal don't want their parts in them
			mover.forceMove(new_machine)
		else
			mover.forceMove(null)
		new_machine.component_parts.Add(mover)
	if(circuit.contain_parts)
		circuit.forceMove(new_machine)
	else
		circuit.forceMove(null)
	new_machine.refresh_parts()
	qdel(src)