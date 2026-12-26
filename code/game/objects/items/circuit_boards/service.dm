/*
 * Service Circuit Boards
 */

/obj/item/circuitboard/chem_dispenser/soda
	name = "circuit board (soda fountain)"
	matter_amounts = /datum/design/circuit/soda_dispenser::materials
	origin_tech = /datum/design/circuit/soda_dispenser::req_tech
	build_path = /obj/machinery/chem_dispenser/soda

/obj/item/circuitboard/chem_dispenser/booze
	name = "circuit board (booze dispenser)"
	matter_amounts = /datum/design/circuit/booze_dispenser::materials
	origin_tech = /datum/design/circuit/booze_dispenser::req_tech
	build_path = /obj/machinery/chem_dispenser/beer

/obj/item/circuitboard/chem_master/condimaster
	name = "circuit board (CondiMaster 3000)"
	matter_amounts = /datum/design/circuit/condimaster::materials
	origin_tech = /datum/design/circuit/condimaster::req_tech
	build_path = /obj/machinery/chem_master/condimaster

/obj/item/circuitboard/microwave
	name = "circuit board (microwave)"
	matter_amounts = /datum/design/circuit/microwave::materials
	origin_tech = /datum/design/circuit/microwave::req_tech
	build_path = /obj/machinery/microwave
	board_type = "machine"
	frame_desc = "Requires 1 micro-laser, 1 matter bin, 1 capacitor, 1 console screen and 2 pieces of cable."
	req_components = list(
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/capacitor = 1,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 2
	)
	contain_parts = FALSE

/obj/item/circuitboard/processor
	name = "circuit board (food processor)"
	matter_amounts = /datum/design/circuit/processor::materials
	origin_tech = /datum/design/circuit/processor::req_tech
	build_path = /obj/machinery/processor
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 1 micro-manipulator."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1
	)
	contain_parts = FALSE

/obj/item/circuitboard/juicer
	name = "circuit board (juicer)"
	matter_amounts = /datum/design/circuit/juicer::materials
	origin_tech = /datum/design/circuit/juicer::req_tech
	build_path = /obj/machinery/juicer
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 1 micro-manipulator."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1
	)

/obj/item/circuitboard/gibber
	name = "circuit board (gibber)"
	matter_amounts = /datum/design/circuit/gibber::materials
	origin_tech = /datum/design/circuit/gibber::req_tech
	build_path = /obj/machinery/gibber
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 1 micro-manipulator."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1
	)
	contain_parts = FALSE

/obj/item/circuitboard/smartfridge
	name = "circuit board (SmartFridge)"
	matter_amounts = /datum/design/circuit/smartfridge::materials
	origin_tech = /datum/design/circuit/smartfridge::req_tech
	build_path = /obj/machinery/smartfridge
	board_type = "machine"
	frame_desc = "Requires 1 matter bin."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1
	)
	contain_parts = FALSE
	build_choices = alist(
		/obj/machinery/smartfridge = "SmartFridge",
		/obj/machinery/smartfridge/seeds = "MegaSeed Servitor",
		/obj/machinery/smartfridge/drinks = "drink showcase",
		/obj/machinery/smartfridge/chemistry = "smart chemical storage",
		/obj/machinery/smartfridge/chemistry/virology = "smart virus storage",
		/obj/machinery/smartfridge/secure/extract = "slime extract storage",
		/obj/machinery/smartfridge/secure/medbay = "refrigerated medicine storage",
		/obj/machinery/smartfridge/secure/virology = "refrigerated virus storage"
	)

/obj/item/circuitboard/hydroponics
	name = "circuit board (hydroponics tray)"
	matter_amounts = /datum/design/circuit/hydroponics::materials
	origin_tech = /datum/design/circuit/hydroponics::req_tech
	build_path = /obj/machinery/hydroponics
	board_type = "machine"
	frame_desc = "Requires 2 matter bins, 1 micro-manipulator and 1 console screen."
	req_components = list(
		/obj/item/stock_part/matter_bin = 2,
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/console_screen = 1
	)

/obj/item/circuitboard/seed_extractor
	name = "circuit board (seed extractor)"
	matter_amounts = /datum/design/circuit/seed_extractor::materials
	origin_tech = /datum/design/circuit/seed_extractor::req_tech
	build_path = /obj/machinery/seed_extractor
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 1 micro-manipulator."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1
	)

/obj/item/circuitboard/biogenerator
	name = "circuit board (biogenerator)"
	matter_amounts = /datum/design/circuit/biogenerator::materials
	origin_tech = /datum/design/circuit/biogenerator::req_tech
	build_path = /obj/machinery/biogenerator
	board_type = "machine"
	frame_desc = "Requires 1 matter bin, 1 micro-manipulator, 1 console screen and 1 piece of cable."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 1
	)

/obj/item/circuitboard/washing_machine
	name = "circuit board (washing machine)"
	matter_amounts = /datum/design/circuit/washing_machine::materials
	origin_tech = /datum/design/circuit/washing_machine::req_tech
	build_path = /obj/machinery/washing_machine
	board_type = "machine"
	frame_desc = "Requires 2 beakers, 1 micro-manipulator and 1 console screen."
	req_components = list(
		/obj/item/reagent_holder/glass/beaker = 2,
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/console_screen = 1
	)
	contain_parts = FALSE