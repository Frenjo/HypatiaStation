// Lets a Machine siphon off some of our charge into its battery.
/obj/machinery/power/apc/proc/charge_battery(mob/living/carbon/human/user)
	if(isnull(cell) || cell.charge <= 0)
		to_chat(user, "There is no charge to draw from that APC.")
		return
	var/obj/item/organ/internal/battery/battery = user.get_working_organ(/decl/organ_function/power)
	if(isnull(battery?.cell))
		to_chat(user, SPAN_WARNING("You don't have a working battery to charge."))
		return
	if(battery.get_missing_charge() < 1)
		to_chat(user, SPAN_INFO("You are already fully charged."))
		return

	cell.charge -= battery.give_charge(min(cell.charge, 500))
	charging = 1
	to_chat(user, SPAN_INFO("You slot your fingers into the APC interface and siphon off some of the stored charge for your own use."))

// attack with hand - remove cell (if cover open) or interact with the APC
/obj/machinery/power/apc/attack_hand(mob/user)
	if(!user)
		return
	src.add_fingerprint(user)

	//Synthetic human mob goes here.
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(HAS_SPECIES_FLAGS(H.species, SPECIES_FLAG_IS_SYNTHETIC) && H.a_intent == INTENT_GRAB)
			if(emagged || stat & BROKEN)
				make_sparks(3, TRUE, src)
				to_chat(H, SPAN_WARNING("The APC power currents surge eratically, damaging your chassis!"))
				H.adjustFireLoss(10, 0)
			else if(H.runs_on_battery())
				charge_battery(H)
			else if(src.cell && src.cell.charge > 0)
				if(H.nutrition < 450)
					if(src.cell.charge >= 500)
						H.nutrition += 50
						src.cell.charge -= 500
					else
						H.nutrition += src.cell.charge / 10
						src.cell.charge = 0

					to_chat(H, SPAN_INFO("You slot your fingers into the APC interface and siphon off some of the stored charge for your own use."))
					if(src.cell.charge < 0)
						src.cell.charge = 0
					if(H.nutrition > 500)
						H.nutrition = 500
					src.charging = 1

				else
					to_chat(H, SPAN_INFO("You are already fully charged."))
			else
				to_chat(H, "There is no charge to draw from that APC.")
			return

	if(usr == user && opened && !issilicon(user))
		if(cell)
			var/obj/item/cell/old_cell = cell
			old_cell.forceMove(GET_TURF(src))
			user.put_in_hands(old_cell)
			old_cell.add_fingerprint(user)
			old_cell.updateicon()

			user.visible_message(
				SPAN_WARNING("[user.name] removes the power cell from [src.name]!"),
				SPAN_NOTICE("You remove the power cell.")
			)
		return
	if(stat & (BROKEN|MAINT))
		return

	// do APC interaction
	src.interact(user)

/obj/machinery/power/apc/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if((stat & (BROKEN | NOPOWER | MAINT)) || malfhack)
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE
	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE

	if(opened)
		to_chat(user, SPAN_WARNING("You must close the cover to swipe an ID card."))
		return FALSE
	if(wiresexposed)
		to_chat(user, "You must close the panel first.")
		return FALSE

	flick("apc-spark", src)
	if(!do_after(user, 6) || !prob(50)) // Currently this doesn't take a charge per attempt, but it could in future. TODO: Balance!
		to_chat(user, SPAN_WARNING("You fail to [locked ? "unlock" : "lock"] the APC interface."))
		return FALSE
	to_chat(user, SPAN_WARNING("You emag the APC interface."))
	emagged = TRUE
	locked = FALSE
	update_icon()
	return TRUE

// Draining an APC also breaks its lock.
/obj/machinery/power/apc/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	var/had_charge = cell?.charge
	gloves.drain_power(src, ninja, suit)
	if(had_charge && !emagged)
		flick("apc-spark", src)
		emagged = TRUE
		locked = FALSE
		update_icon()
	return TRUE

/obj/machinery/power/apc/drain_ninja_charge(amount)
	if(isnull(cell))
		return 0
	. = min(amount, cell.charge)
	cell.charge -= .

/obj/machinery/power/apc/attack_tool(obj/item/tool, mob/user)
	add_fingerprint(user)

	if(iscrowbar(tool))
		if(opened && has_electronics == 1)
			remove_board(tool, user)
			return TRUE
		if(opened || !is_frame_damaged())
			pry_cover(tool, user)
			return TRUE

	if(isscrewdriver(tool))
		use_screwdriver(tool, user)
		return TRUE

	// This has to handle every cable, otherwise /obj/machinery/power would lay it on the floor instead.
	if(iscable(tool))
		add_terminal(tool, user)
		return TRUE

	if(iswirecutter(tool) && isnotnull(terminal) && can_access_wiring())
		cut_terminal(tool, user)
		return TRUE

	if(iswelder(tool) && opened && has_electronics == 0 && isnull(terminal))
		weld_frame(tool, user)
		return TRUE

	if(!opened && wiresexposed && (ismultitool(tool) || iswirecutter(tool) || istype(tool, /obj/item/assembly/signaler)))
		attack_hand(user)
		return TRUE

	return ..()

/obj/machinery/power/apc/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda)) // Trying to unlock the interface with an ID card.
		toggle_lock(user)
		return TRUE

	if(opened)
		if(istype(I, /obj/item/cell))
			insert_cell(I, user)
			return TRUE

		if(istype(I, /obj/item/module/power_control) && has_electronics == 0)
			insert_board(I, user)
			return TRUE

		if(istype(I, /obj/item/frame/apc))
			if(emagged)
				replace_panel(I, user)
				return TRUE
			if(is_frame_damaged())
				replace_frame(I, user)
				return TRUE

	if(..())
		return TRUE

	// Silicons open the interface with anything that has no other use on the APC.
	if(issilicon(user))
		attack_hand(user)
	return FALSE

/obj/machinery/power/apc/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(!. || opened || !is_frame_damaged())
		return

	if(W.force >= 5 && W.w_class >= 3 && prob(20))
		opened = 2
		user.visible_message(
			SPAN_DANGER("The APC cover was knocked down with the [W.name] by [user.name]!"),
			SPAN_DANGER("You knock down the APC cover with your [W.name]!"),
			"You hear a bang."
		)
		update_icon()

// Returns TRUE if the APC is broken or has been hacked by a malfunctioning AI.
/obj/machinery/power/apc/proc/is_frame_damaged()
	return (stat & BROKEN) || malfhack

// Opens or closes the cover.
/obj/machinery/power/apc/proc/pry_cover(obj/item/tool, mob/user)
	if(opened == 2) // Cover is removed.
		return
	if(!opened && coverlocked && !(stat & MAINT))
		to_chat(user, SPAN_WARNING("The cover is locked and cannot be opened."))
		return

	var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(crowbar.do_job(tool, user, src))
		opened = !opened
		update_icon()

/obj/machinery/power/apc/proc/remove_board(obj/item/tool, mob/user)
	if(isnotnull(terminal))
		to_chat(user, SPAN_WARNING("Disconnect wires first."))
		return
	var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!crowbar.do_job(tool, user, src, 5 SECONDS, "You are trying to remove the power control board..."))
		return
	if(!opened || has_electronics != 1 || isnotnull(terminal))
		return

	has_electronics = 0
	if(is_frame_damaged())
		user.visible_message(
			SPAN_WARNING("[user.name] has broken the power control board inside [name]!"),
			SPAN_NOTICE("You broke the charred power control board and remove the remains."),
			"You hear a crack!"
		)
	else
		user.visible_message(
			SPAN_WARNING("[user.name] has removed the power control board from [name]!"),
			SPAN_NOTICE("You remove the power control board.")
		)
		new /obj/item/module/power_control(loc)

// Exposes the wires, or secures the electronics if the cover is open.
/obj/machinery/power/apc/proc/use_screwdriver(obj/item/tool, mob/user)
	var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!opened)
		if(emagged)
			to_chat(user, "The interface is broken.")
			return
		if(screwdriver.do_job(tool, user, src, message = "The wires have been [wiresexposed ? "unexposed" : "exposed"]."))
			wiresexposed = !wiresexposed
			update_icon()
		return

	if(isnotnull(cell))
		to_chat(user, SPAN_WARNING("Close the APC first.")) // Less hints more mystery!
		return

	if(has_electronics == 1 && isnotnull(terminal))
		if(screwdriver.do_job(tool, user, src, message = "You screw the circuit electronics into place."))
			has_electronics = 2
			stat &= ~MAINT
			update_icon()
	else if(has_electronics == 2)
		if(screwdriver.do_job(tool, user, src, message = "You unfasten the electronics."))
			has_electronics = 1
			stat |= MAINT
			update_icon()
	else
		to_chat(user, SPAN_WARNING("There is nothing to secure."))

// Returns TRUE if the terminal can be wired or cut, IE the cover is open and the electronics aren't secured.
/obj/machinery/power/apc/proc/can_access_wiring()
	return opened && has_electronics != 2

// Returns TRUE and tells the user if the floor under the APC is in the way of its terminal.
/obj/machinery/power/apc/proc/check_floor_blocking(mob/user)
	var/turf/T = loc
	if(!T.intact)
		return FALSE
	to_chat(user, SPAN_WARNING("You must remove the floor plating in front of the APC first."))
	return TRUE

/obj/machinery/power/apc/proc/add_terminal(obj/item/stack/cable_coil/coil, mob/user)
	if(isnotnull(terminal) || !can_access_wiring())
		return
	if(check_floor_blocking(user))
		return

	var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!cable.do_job(coil, user, src, 2 SECONDS, "You start adding cables to the APC frame...", amount = 10))
		return
	if(isnotnull(terminal) || !can_access_wiring())
		return

	var/turf/T = GET_TURF(src)
	var/obj/structure/cable/N = T.get_cable_node()
	if(prob(50) && electrocute_mob(user, N, N))
		make_sparks(5, TRUE, src)
		return
	cable.use_up(coil, 10)
	user.visible_message(
		SPAN_WARNING("[user.name] adds cables to the APC frame."),
		SPAN_NOTICE("You add cables to the APC frame.")
	)
	make_terminal()
	terminal.connect_to_network()

/obj/machinery/power/apc/proc/cut_terminal(obj/item/tool, mob/user)
	if(check_floor_blocking(user))
		return

	var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!wirecutters.do_job(tool, user, src, 5 SECONDS, "You begin to cut the cables..."))
		return
	if(isnull(terminal) || !can_access_wiring())
		return

	if(prob(50) && electrocute_mob(user, terminal.powernet, terminal))
		make_sparks(5, TRUE, src)
		return
	new /obj/item/stack/cable_coil(loc, 10)
	to_chat(user, SPAN_NOTICE("You cut the cables and dismantle the power terminal."))
	qdel(terminal)

// Cuts the empty frame from the wall.
/obj/machinery/power/apc/proc/weld_frame(obj/item/tool, mob/user)
	var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(!welder.do_job(
		tool, user, src, 5 SECONDS,
		message = "You start welding the APC frame...",
		others_message = SPAN_WARNING("[user.name] welds [src]."),
		heard_message = SPAN_WARNING("You hear welding."),
		amount = 3
	))
		return
	if(!opened || has_electronics != 0 || isnotnull(terminal) || !welder.use_up(tool, 3))
		return

	if(emagged || is_frame_damaged() || opened == 2)
		new /obj/item/stack/sheet/steel(loc)
		user.visible_message(
			SPAN_WARNING("[src] has been cut apart by [user.name] with the weldingtool."),
			SPAN_NOTICE("You disassembled the broken APC frame."),
			SPAN_WARNING("You hear welding.")
		)
	else
		new /obj/item/frame/apc(loc)
		user.visible_message(
			SPAN_WARNING("[src] has been cut from the wall by [user.name] with the weldingtool."),
			SPAN_NOTICE("You cut the APC frame from the wall."),
			SPAN_WARNING("You hear welding.")
		)
	qdel(src)

/obj/machinery/power/apc/proc/toggle_lock(mob/user)
	if(emagged)
		to_chat(user, "The interface is broken.")
	else if(opened)
		to_chat(user, "You must close the cover to swipe an ID card.")
	else if(wiresexposed)
		to_chat(user, "You must close the panel.")
	else if(stat & (BROKEN | MAINT))
		to_chat(user, "Nothing happens.")
	else if(!allowed(user) || wires.IsIndexCut(APC_WIRE_IDSCAN))
		FEEDBACK_ACCESS_DENIED(user)
	else
		locked = !locked
		to_chat(user, "You [locked ? "lock" : "unlock"] the APC interface.")
		update_icon()

/obj/machinery/power/apc/proc/insert_cell(obj/item/cell/new_cell, mob/user)
	if(isnotnull(cell))
		to_chat(user, "There is a power cell already installed.")
		return
	if(stat & MAINT)
		to_chat(user, SPAN_WARNING("There is no connector for your power cell."))
		return

	user.drop_item()
	new_cell.forceMove(src)
	cell = new_cell
	user.visible_message(
		SPAN_WARNING("[user.name] has inserted the power cell to [name]!"),
		SPAN_NOTICE("You insert the power cell.")
	)
	chargecount = 0
	update_icon()

/obj/machinery/power/apc/proc/insert_board(obj/item/module/power_control/board, mob/user)
	if(is_frame_damaged())
		to_chat(user, SPAN_WARNING("You cannot put the board inside, the frame is damaged."))
		return

	user.visible_message(
		SPAN_WARNING("[user.name] inserts the power control board into [src]."),
		"You start to insert the power control board into the frame..."
	)
	playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
	if(!do_after(user, 1 SECOND) || has_electronics != 0)
		return
	has_electronics = 1
	to_chat(user, SPAN_NOTICE("You place the power control board inside the frame."))
	qdel(board)

// Repairs an emagged APC.
/obj/machinery/power/apc/proc/replace_panel(obj/item/frame/apc/frame, mob/user)
	emagged = FALSE
	if(opened == 2)
		opened = 1
	user.visible_message(
		SPAN_WARNING("[user.name] has replaced the damaged APC frontal panel with a new one."),
		SPAN_NOTICE("You replace the damaged APC frontal panel with a new one.")
	)
	qdel(frame)
	update_icon()

// Repairs a broken or hacked APC.
/obj/machinery/power/apc/proc/replace_frame(obj/item/frame/apc/frame, mob/user)
	if(has_electronics)
		to_chat(user, SPAN_WARNING("You cannot repair this APC until you remove the electronics still inside."))
		return
	user.visible_message(
		SPAN_WARNING("[user.name] replaces the damaged APC frame with a new one."),
		"You begin to replace the damaged APC frame..."
	)
	if(!do_after(user, 5 SECONDS))
		return
	user.visible_message(
		SPAN_NOTICE("[user.name] has replaced the damaged APC frame with a new one."),
		"You replace the damaged APC frame with a new one."
	)
	qdel(frame)
	stat &= ~BROKEN
	malfai = null
	malfhack = 0
	if(opened == 2)
		opened = 1
	update_icon()