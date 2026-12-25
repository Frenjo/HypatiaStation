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

//	weight = 1.0E8

/obj/structure/computerframe/New()
	. = ..()
	add_component(/datum/component/construction/machinery/computer_frame)

/datum/component/construction/machinery/computer_frame
	steps = list(
		// Loose frame.
		list(
			"key" = /decl/tool/wrench,
			"delay" = 2 SECONDS,
			"message" = "You wrench the frame into place.",
			"back_key" = /decl/tool/welder,
			"back_delay" = 2 SECONDS,
			"back_message" = "You deconstruct the frame.",
			"icon_state" = "0"
		),
		// Frame wrenched into place.
		list(
			"key" = /obj/item/circuitboard,
			"action" = CONSTRUCTION_ACTION_MOVE_INSIDE,
			"message" = "You place the circuit board inside the frame.",
			"back_key" = /decl/tool/wrench,
			"back_delay" = 2 SECONDS,
			"back_message" = "You unfasten the frame.",
			"icon_state" = "0"
		),
		// Circuit board placed.
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "You screw the circuit board into place.",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "You remove the circuit board.",
			"icon_state" = "1"
		),
		// Circuit board fastened.
		list(
			"key" = /obj/item/stack/cable_coil,
			"amount" = 5,
			"delay" = 2 SECONDS,
			"message" = "You add cables to the frame.",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "You unfasten the circuit board.",
			"icon_state" = "2"
		),
		// Cables added.
		list(
			"key" = /obj/item/stack/sheet/glass,
			"amount" = 2,
			"delay" = 2 SECONDS,
			"message" = "You put in the glass panel.",
			"not_enough_message" = "You need two sheets of glass to do this.",
			"back_key" = /decl/tool/wirecutters,
			"back_message" = "You remove the cables.",
			"icon_state" = "3"
		),
		// Glass panel added.
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "You connect the monitor.",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "You remove the glass panel.",
			"icon_state" = "4"
		)
	)

/datum/component/construction/machinery/computer_frame/initialise()
	var/obj/structure/computerframe/frame = parent_datum
	if(frame.anchored) // Some of the ones on the maps are already wrenched into place.
		index++
	return ..()

/datum/component/construction/machinery/computer_frame/use_item(diff, obj/item/used_item, mob/living/user)
	if(istype(used_item, /obj/item/circuitboard))
		var/obj/item/circuitboard/board = used_item
		if(board.board_type != "computer" || isnull(board.build_path))
			to_chat(user, SPAN_WARNING("This frame does not accept circuit boards of this type!"))
			return FALSE
		playsound(parent_datum, 'sound/items/Deconstruct.ogg', 50, 1)
	return ..()

/datum/component/construction/machinery/computer_frame/show_message(message, mob/living/user)
	return ..(SPAN_INFO(message), user)

/datum/component/construction/machinery/computer_frame/update_holder()
	. = ..()
	var/obj/structure/computerframe/frame = parent_datum
	frame.anchored = index > 1
	if(!frame.anchored) // It can't stay on a wall if it's loose.
		frame.pixel_x = 0
		frame.pixel_y = 0

/datum/component/construction/machinery/computer_frame/on_fully_undone()
	new /obj/item/stack/sheet/steel(GET_TURF(parent_datum), 5)
	qdel(parent_datum)

// Replaces the frame with the computer that its circuit board is for.
/datum/component/construction/machinery/computer_frame/spawn_result()
	var/obj/structure/computerframe/frame = parent_datum
	var/obj/item/circuitboard/board = locate() in frame
	var/obj/machinery/computer = board.build_machine(frame)
	computer.pixel_x = frame.pixel_x
	computer.pixel_y = frame.pixel_y
	qdel(frame)

/*
 * Dismantling Computers
 *
 * These only need their monitor disconnected, which leaves a computer frame with everything else still in place.
 */
/datum/component/construction/machinery/dismantling/computer
	steps = list(
		list(
			"back_key" = /decl/tool/screwdriver,
			"back_delay" = 2 SECONDS,
			"back_message" = "You disconnect the monitor."
		)
	)

/datum/component/construction/machinery/dismantling/computer/show_message(message, mob/living/user)
	var/obj/machinery/computer = parent_datum
	return ..(SPAN_NOTICE(computer.stat & BROKEN ? "The broken glass falls out." : message), user)

// The frame keeps the circuit board, and only needs its last step to be done again or the glass as well if that was broken.
/datum/component/construction/machinery/dismantling/computer/create_frame()
	var/obj/machinery/computer = parent_datum
	var/obj/structure/computerframe/frame = new /obj/structure/computerframe(computer.loc)
	var/obj/item/circuitboard/board = locate() in computer.component_parts
	board.save_settings(computer)
	computer.component_parts.Remove(board)
	board.forceMove(frame)

	GET_COMPONENT_FROM(construction, /datum/component/construction/machinery/computer_frame, frame)
	construction.index = length(construction.steps)
	if(computer.stat & BROKEN)
		construction.index--
		new /obj/item/shard(computer.loc)
	construction.update_holder()

	// Some of them are on a wall.
	frame.pixel_x = computer.pixel_x
	frame.pixel_y = computer.pixel_y