/*
 * Command Circuit Boards
 */

/*
 * Computers
 */
/obj/item/circuitboard/communications
	name = "circuit board (communications console)"
	build_path = /obj/machinery/computer/communications
	origin_tech = alist(/decl/tech/magnets = 2, /decl/tech/programming = 2)

/obj/item/circuitboard/communications/Destroy()
	global.PCemergency?.check_communications(src)
	return ..()

/obj/item/circuitboard/card
	name = "circuit board (id computer)"
	build_path = /obj/machinery/computer/card

/obj/item/circuitboard/card/centcom
	name = "circuit board (centcom id computer)"
	build_path = /obj/machinery/computer/card/centcom

/obj/item/circuitboard/teleporter
	name = "circuit board (teleporter control computer)"
	build_path = /obj/machinery/computer/teleporter
	origin_tech = alist(/decl/tech/programming = 2, /decl/tech/bluespace = 2)

/obj/item/circuitboard/skills
	name = "circuit board (employment records)"
	build_path = /obj/machinery/computer/records/skills

/*
 * Machines
 */
/obj/item/circuitboard/teleporter_hub
	name = "circuit board (teleporter hub)"
	desc = "It only works with a teleporter station directly to the west of it, and a control computer to the west of that."
	matter_amounts = /datum/design/circuit/teleporter_hub::materials
	origin_tech = /datum/design/circuit/teleporter_hub::req_tech
	build_path = /obj/machinery/teleporter/hub
	board_type = "machine"
	frame_desc = "Requires 3 artificial bluespace crystals and 1 matter bin."
	req_components = list(
		/obj/item/bluespace_crystal/artificial = 3,
		/obj/item/stock_part/matter_bin = 1
	)

/obj/item/circuitboard/teleporter_station
	name = "circuit board (teleporter station)"
	desc = "It only works directly between a control computer to the west of it and a teleporter hub to the east."
	matter_amounts = /datum/design/circuit/teleporter_station::materials
	origin_tech = /datum/design/circuit/teleporter_station::req_tech
	build_path = /obj/machinery/teleporter/station
	board_type = "machine"
	frame_desc = "Requires 2 artificial bluespace crystals, 2 capacitors and 1 console screen."
	req_components = list(
		/obj/item/bluespace_crystal/artificial = 2,
		/obj/item/stock_part/capacitor = 2,
		/obj/item/stock_part/console_screen = 1
	)

/obj/item/circuitboard/photocopier
	name = "circuit board (photocopier)"
	matter_amounts = /datum/design/circuit/photocopier::materials
	origin_tech = /datum/design/circuit/photocopier::req_tech
	build_path = /obj/machinery/photocopier
	board_type = "machine"
	frame_desc = "Requires 1 scanning module, 1 micro-laser and 1 matter bin."
	req_components = list(
		/obj/item/stock_part/scanning_module = 1,
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/matter_bin = 1
	)

/obj/item/circuitboard/fax_machine
	name = "circuit board (fax machine)"
	desc = "It's named after the area that it's built in."
	matter_amounts = /datum/design/circuit/fax_machine::materials
	origin_tech = /datum/design/circuit/fax_machine::req_tech
	build_path = /obj/machinery/faxmachine
	board_type = "machine"
	frame_desc = "Requires 1 scanning module, 1 micro-laser, 1 micro-manipulator and 1 console screen."
	req_components = list(
		/obj/item/stock_part/scanning_module = 1,
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/console_screen = 1
	)