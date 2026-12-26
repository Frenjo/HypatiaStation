/*
 * Medical Circuit Boards
 */

/*
 * Computers
 */
/obj/item/circuitboard/med_data
	name = "circuit board (medical records)"
	build_path = /obj/machinery/computer/med_data

/obj/item/circuitboard/pandemic
	name = "circuit board (PanD.E.M.I.C. 2200)"
	build_path = /obj/machinery/computer/pandemic
	origin_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)

/obj/item/circuitboard/scan_consolenew
	name = "circuit board (DNA modifier access console)"
	build_path = /obj/machinery/computer/scan_consolenew
	origin_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)

/obj/item/circuitboard/cloning
	name = "circuit board (cloning console)"
	build_path = /obj/machinery/computer/cloning
	origin_tech = alist(/decl/tech/biotech = 3, /decl/tech/programming = 3)

/obj/item/circuitboard/crew
	name = "circuit board (crew monitoring computer)"
	build_path = /obj/machinery/computer/crew
	origin_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2, /decl/tech/programming = 3)

/obj/item/circuitboard/operating
	name = "circuit board (operating computer)"
	build_path = /obj/machinery/computer/operating
	origin_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)

/obj/item/circuitboard/cure_research_machine
	name = "circuit board (cure research machine)"
	build_path = /obj/machinery/computer/disease_curer

/obj/item/circuitboard/splicer
	name = "circuit board (disease splicer)"
	build_path = /obj/machinery/computer/disease_splicer
	origin_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)

/obj/item/circuitboard/sleep_console
	name = "circuit board (sleeper console)"
	desc = "It only works directly to the east or west of a sleeper."
	matter_amounts = /datum/design/circuit/sleep_console::materials
	origin_tech = /datum/design/circuit/sleep_console::req_tech
	build_path = /obj/machinery/sleep_console

/obj/item/circuitboard/body_scanconsole
	name = "circuit board (body scanner console)"
	desc = "It only works directly to the east of a body scanner."
	matter_amounts = /datum/design/circuit/body_scanconsole::materials
	origin_tech = /datum/design/circuit/body_scanconsole::req_tech
	build_path = /obj/machinery/body_scanconsole

/*
 * Machines
 */
/obj/item/circuitboard/clonepod
	name = "circuit board (cloning pod)"
	build_path = /obj/machinery/clonepod
	board_type = "machine"
	origin_tech = alist(/decl/tech/biotech = 3, /decl/tech/programming = 3)
	frame_desc = "Requires 2 manipulators, 2 scanning modules, 2 pieces of cable and 1 console screen."
	req_components = list(
		/obj/item/stack/cable_coil = 2,
		/obj/item/stock_part/scanning_module = 2,
		/obj/item/stock_part/manipulator = 2,
		/obj/item/stock_part/console_screen = 1
	)

/obj/item/circuitboard/clonescanner
	name = "circuit board (DNA modifier)"
	build_path = /obj/machinery/dna_scannernew
	board_type = "machine"
	origin_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)
	frame_desc = "Requires 1 scanning module, 1 micro-manipulator, 1 micro-laser, 2 pieces of cable and 1 console screen."
	req_components = list(
		/obj/item/stock_part/scanning_module = 1,
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 2
	)

/obj/item/circuitboard/sleeper
	name = "circuit board (sleeper)"
	desc = "It needs a sleeper console directly to the east or west of it."
	matter_amounts = /datum/design/circuit/sleeper::materials
	origin_tech = /datum/design/circuit/sleeper::req_tech
	build_path = /obj/machinery/sleeper
	board_type = "machine"
	frame_desc = "Requires 1 matter bin, 1 micro-manipulator, 1 console screen and 1 piece of cable."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 1
	)

/obj/item/circuitboard/body_scanner
	name = "circuit board (body scanner)"
	desc = "It needs a body scanner console directly to the east of it."
	matter_amounts = /datum/design/circuit/body_scanner::materials
	origin_tech = /datum/design/circuit/body_scanner::req_tech
	build_path = /obj/machinery/bodyscanner
	board_type = "machine"
	frame_desc = "Requires 3 scanning modules and 1 console screen."
	req_components = list(
		/obj/item/stock_part/scanning_module = 3,
		/obj/item/stock_part/console_screen = 1
	)