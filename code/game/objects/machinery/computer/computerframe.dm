//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31
/*
 * Computer Frame
 */
/obj/structure/computerframe
	name = "computer frame"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "0"

	density = TRUE
	anchored = FALSE

	var/state = 0
	var/obj/item/circuitboard/circuit = null
//	weight = 1.0E8

/obj/structure/computerframe/attack_tool(obj/item/tool, mob/user)
	switch(state)
		if(0)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, 2 SECONDS) && state == 0)
					to_chat(user, SPAN_INFO("You wrench the frame into place."))
					anchored = TRUE
					state = 1
				return TRUE

			if(iswelder(tool))
				var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(welder.do_job(tool, user, src, 2 SECONDS) && state == 0)
					to_chat(user, SPAN_INFO("You deconstruct the frame."))
					new /obj/item/stack/sheet/steel(loc, 5)
					circuit?.forceMove(loc)
					qdel(src)
				return TRUE

		if(1)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, 2 SECONDS) && state == 1)
					to_chat(user, SPAN_INFO("You unfasten the frame."))
					anchored = FALSE
					state = 0
				return TRUE

			if(isscrewdriver(tool) && isnotnull(circuit))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You screw the circuit board into place.")))
					state = 2
					icon_state = "2"
				return TRUE

			if(iscrowbar(tool) && isnotnull(circuit))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, message = SPAN_INFO("You remove the circuit board.")))
					icon_state = "0"
					circuit.forceMove(loc)
					circuit = null
				return TRUE

		if(2)
			if(isscrewdriver(tool) && isnotnull(circuit))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You unfasten the circuit board.")))
					state = 1
					icon_state = "1"
				return TRUE

			if(iscable(tool))
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(tool, user, src, 2 SECONDS, amount = 5) && state == 2 && cable.use_up(tool, 5))
					to_chat(user, SPAN_INFO("You add cables to the frame."))
					state = 3
					icon_state = "3"
				return TRUE

		if(3)
			if(iswirecutter(tool))
				var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wirecutters.do_job(tool, user, src, message = SPAN_INFO("You remove the cables.")))
					state = 2
					icon_state = "2"
					new /obj/item/stack/cable_coil(loc, 5)
				return TRUE

		if(4)
			if(iscrowbar(tool))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, message = SPAN_INFO("You remove the glass panel.")))
					state = 3
					icon_state = "3"
					new /obj/item/stack/sheet/glass(loc, 2)
				return TRUE

			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You connect the monitor.")))
					finish()
				return TRUE

	return ..()

/obj/structure/computerframe/attack_by(obj/item/I, mob/user)
	if(state == 1 && istype(I, /obj/item/circuitboard) && isnull(circuit))
		var/obj/item/circuitboard/board = I
		if(board.board_type != "computer")
			to_chat(user, SPAN_WARNING("This frame does not accept circuit boards of this type!"))
			return TRUE
		playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
		to_chat(user, SPAN_INFO("You place the circuit board inside the frame."))
		icon_state = "1"
		circuit = board
		user.drop_item()
		board.forceMove(src)
		return TRUE

	if(state == 3 && istype(I, /obj/item/stack/sheet/glass))
		var/obj/item/stack/sheet/glass/sheets = I
		if(sheets.amount < 2)
			to_chat(user, SPAN_WARNING("You need two sheets of glass to do this."))
			return TRUE
		playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
		if(do_after(user, 2 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && state == 3 && sheets.use(2))
			to_chat(user, SPAN_INFO("You put in the glass panel."))
			state = 4
			icon_state = "4"
		return TRUE

	return ..()

// Replaces this with the computer that its circuit board is for.
/obj/structure/computerframe/proc/finish()
	var/B = new circuit.build_path(loc)
	if(istype(circuit, /obj/item/circuitboard/supplycomp))
		var/obj/machinery/computer/supplycomp/SC = B
		var/obj/item/circuitboard/supplycomp/C = circuit
		SC.can_order_contraband = C.contraband_enabled
	else if(istype(circuit, /obj/item/circuitboard/security))
		var/obj/machinery/computer/security/C = B
		var/obj/item/circuitboard/security/CB = circuit
		C.network = CB.network
	qdel(src)