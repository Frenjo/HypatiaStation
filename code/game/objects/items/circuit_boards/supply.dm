/*
 * Supply Circuit Boards
 */

/*
 * Computers
 */
/obj/item/circuitboard/supplycomp
	name = "circuit board (supply shuttle console)"
	build_path = /obj/machinery/computer/supplycomp
	origin_tech = alist(/decl/tech/programming = 3)

	var/contraband_enabled = FALSE

/obj/item/circuitboard/supplycomp/attack_tool(obj/item/tool, mob/user)
	if(ismultitool(tool))
		var/catastasis = contraband_enabled
		var/opposite_catastasis
		if(catastasis)
			opposite_catastasis = "STANDARD"
			catastasis = "BROAD"
		else
			opposite_catastasis = "BROAD"
			catastasis = "STANDARD"

		var/result = alert(user, "Current receiver spectrum is set to: [catastasis]", "Multitool-Circuitboard Interface", "Switch to [opposite_catastasis]", "Cancel")
		if(isnotnull(result))
			switch(result)
				if("Switch to STANDARD", "Switch to BROAD")
					contraband_enabled = !contraband_enabled
		return TRUE

	return ..()

/obj/item/circuitboard/supplycomp/save_settings(obj/machinery/computer/supplycomp/console)
	. = ..()
	contraband_enabled = console.can_order_contraband

/obj/item/circuitboard/supplycomp/load_settings(obj/machinery/computer/supplycomp/console)
	. = ..()
	console.can_order_contraband = contraband_enabled

/obj/item/circuitboard/ordercomp
	name = "circuit board (supply ordering console)"
	build_path = /obj/machinery/computer/ordercomp

/obj/item/circuitboard/mining_shuttle
	name = "circuit board (mining shuttle control console)"
	build_path = /obj/machinery/computer/shuttle_control/mining
	origin_tech = alist(/decl/tech/programming = 3)

/obj/item/circuitboard/processing_unit_console
	name = "circuit board (production machine console)"
	desc = "It needs a furnace next to it."
	matter_amounts = /datum/design/circuit/ore_furnace_console::materials
	origin_tech = /datum/design/circuit/ore_furnace_console::req_tech
	build_path = /obj/machinery/processing_unit_console

/obj/item/circuitboard/stacking_unit_console
	name = "circuit board (stacking machine console)"
	desc = "It needs a stacking machine next to it."
	matter_amounts = /datum/design/circuit/stacking_machine_console::materials
	origin_tech = /datum/design/circuit/stacking_machine_console::req_tech
	build_path = /obj/machinery/stacking_unit_console

/*
 * Machines
 */
/obj/item/circuitboard/unloading_machine
	name = "circuit board (north to south unloading machine)"
	matter_amounts = /datum/design/circuit/unloading_machine::materials
	origin_tech = /datum/design/circuit/unloading_machine::req_tech
	build_path = /obj/machinery/unloading_machine/north_south
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 1 micro-manipulator."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 1
	)
	build_choices = alist(
		/obj/machinery/unloading_machine/north_south = "north to south unloading machine",
		/obj/machinery/unloading_machine/west_east = "west to east unloading machine",
		/obj/machinery/unloading_machine/corner = "east to south unloading machine"
	)

/obj/item/circuitboard/processing_unit
	name = "circuit board (furnace)"
	desc = "It takes in ore from the north and puts sheets out to the south. It needs a production machine console next to it."
	matter_amounts = /datum/design/circuit/ore_furnace::materials
	origin_tech = /datum/design/circuit/ore_furnace::req_tech
	build_path = /obj/machinery/processing_unit
	board_type = "machine"
	frame_desc = "Requires 1 matter bin, 2 micro-lasers and 1 capacitor."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/micro_laser = 2,
		/obj/item/stock_part/capacitor = 1
	)

/obj/item/circuitboard/stacking_machine
	name = "circuit board (stacking machine)"
	desc = "It takes in sheets from the east and puts stacks out to the west. It needs a stacking machine console next to it."
	matter_amounts = /datum/design/circuit/stacking_machine::materials
	origin_tech = /datum/design/circuit/stacking_machine::req_tech
	build_path = /obj/machinery/stacking_machine
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 2 micro-manipulators."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 2
	)

/obj/item/circuitboard/coin_press
	name = "circuit board (coin press)"
	desc = "It takes in sheets from the west and puts coins out to the east."
	matter_amounts = /datum/design/circuit/coin_press::materials
	origin_tech = /datum/design/circuit/coin_press::req_tech
	build_path = /obj/machinery/mint
	board_type = "machine"
	frame_desc = "Requires 1 matter bin and 2 micro-manipulators."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/manipulator = 2
	)