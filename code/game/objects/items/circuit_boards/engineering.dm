/*
 * Engineering Circuit Boards
 */

/*
 * Computers
 */
//obj/item/circuitboard/shield
//	name = "circuit board (shield control)"
//	build_path = /obj/machinery/computer/stationshield

/obj/item/circuitboard/stationalert
	name = "circuit board (station alert computer)"
	build_path = /obj/machinery/computer/station_alert

/obj/item/circuitboard/atmospheresiphonswitch
	name = "circuit board (atmosphere siphon control)"
//	build_path = /obj/machinery/computer/atmosphere/siphonswitch

/obj/item/circuitboard/air_management
	name = "circuit board (atmospheric monitor)"
	build_path = /obj/machinery/computer/general_air_control

/obj/item/circuitboard/injector_control
	name = "circuit board (injector control)"
	build_path = /obj/machinery/computer/general_air_control/fuel_injection

/obj/item/circuitboard/atmos_alert
	name = "circuit board (atmospheric alert computer)"
	build_path = /obj/machinery/computer/atmos_alert

/obj/item/circuitboard/turbine_control
	name = "circuit board (gas turbine control computer)"
	build_path = /obj/machinery/computer/turbine_control

/obj/item/circuitboard/solar_control
	name = "circuit board (solar panel control)"
	build_path = /obj/machinery/power/solar_control
	origin_tech = alist(/decl/tech/power_storage = 2, /decl/tech/programming = 2)

/obj/item/circuitboard/powermonitor
	name = "circuit board (power monitoring computer)"
	build_path = /obj/machinery/power/monitor

// Added engineering shuttle to make use of the engineering outpost. -Frenjo
/obj/item/circuitboard/engineering_shuttle
	name = "circuit board (engineering shuttle control console)"
	build_path = /obj/machinery/computer/shuttle_control/engineering
	origin_tech = alist(/decl/tech/programming = 3)

/obj/item/circuitboard/area_atmos
	name = "circuit board (area air control)"
	build_path = /obj/machinery/computer/area_atmos
	origin_tech = alist(/decl/tech/programming = 3)

/*
 * Machines
 */
/obj/item/circuitboard/pacman
	name = "circuit board (P.A.C.M.A.N.-type portable generator)"
	matter_amounts = /datum/design/circuit/pacman::materials
	origin_tech = /datum/design/circuit/pacman::req_tech
	build_path = /obj/machinery/power/port_gen/pacman
	board_type = "machine"
	frame_desc = "Requires 1 matter bin, 1 micro-laser, 2 pieces of cable, and 1 capacitor."
	req_components = list(
		/obj/item/stock_part/matter_bin = 1,
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stack/cable_coil = 2,
		/obj/item/stock_part/capacitor = 1
	)

/obj/item/circuitboard/pacman/super
	name = "circuit board (S.U.P.E.R.P.A.C.M.A.N.-type portable generator)"
	matter_amounts = /datum/design/circuit/superpacman::materials
	origin_tech = /datum/design/circuit/superpacman::req_tech
	build_path = /obj/machinery/power/port_gen/pacman/super

/obj/item/circuitboard/pacman/mrs
	name = "circuit board (M.R.S.P.A.C.M.A.N.-type portable generator)"
	matter_amounts = /datum/design/circuit/mrspacman::materials
	origin_tech = /datum/design/circuit/mrspacman::req_tech
	build_path = /obj/machinery/power/port_gen/pacman/mrs

/obj/item/circuitboard/cell_rack
	name = "circuit board (CRES)"
	matter_amounts = /datum/design/circuit/cell_rack::materials
	origin_tech = /datum/design/circuit/cell_rack::req_tech
	build_path = /obj/machinery/power/smes/cell_rack
	board_type = "machine"
	frame_desc = "Requires 3 power cells."
	req_components = list(/obj/item/cell = 3)

/obj/item/circuitboard/cell_rack/makeshift
	name = "circuit board (makeshift CRES)"
	desc = "An APC circuit repurposed into a basic energy storage unit controller."
	// These are created by using a multitool on a power control module.
	matter_amounts = /datum/design/autolathe/power_control_module::materials
	origin_tech = /datum/design/autolathe/power_control_module::req_tech
	build_path = /obj/machinery/power/smes/cell_rack/makeshift

/obj/item/circuitboard/recharger
	name = "circuit board (recharger)"
	matter_amounts = /datum/design/circuit/recharger::materials
	origin_tech = /datum/design/circuit/recharger::req_tech
	build_path = /obj/machinery/recharger
	board_type = "machine"
	frame_desc = "Requires 1 capacitor and 5 pieces of cable."
	req_components = list(
		/obj/item/stock_part/capacitor = 1,
		/obj/item/stack/cable_coil = 5
	)

/obj/item/circuitboard/cell_charger
	name = "circuit board (heavy-duty cell charger)"
	matter_amounts = /datum/design/circuit/cell_charger::materials
	origin_tech = /datum/design/circuit/cell_charger::req_tech
	build_path = /obj/machinery/cell_charger
	board_type = "machine"
	frame_desc = "Requires 1 capacitor and 5 pieces of cable."
	req_components = list(
		/obj/item/stock_part/capacitor = 1,
		/obj/item/stack/cable_coil = 5
	)

/obj/item/circuitboard/gas_cooler
	name = "circuit board (gas cooling system)"
	desc = "It connects to a pipe next to it."
	matter_amounts = /datum/design/circuit/gas_cooler::materials
	origin_tech = /datum/design/circuit/gas_cooler::req_tech
	build_path = /obj/machinery/atmospherics/unary/thermomachine/freezer
	board_type = "machine"
	frame_desc = "Requires 2 matter bins, 2 micro-lasers, 1 console screen and 1 piece of cable."
	req_components = list(
		/obj/item/stock_part/matter_bin = 2,
		/obj/item/stock_part/micro_laser = 2,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 1
	)

/obj/item/circuitboard/gas_heater
	name = "circuit board (gas heating system)"
	desc = "It connects to a pipe next to it."
	matter_amounts = /datum/design/circuit/gas_heater::materials
	origin_tech = /datum/design/circuit/gas_heater::req_tech
	build_path = /obj/machinery/atmospherics/unary/thermomachine/heater
	board_type = "machine"
	frame_desc = "Requires 2 matter bins, 2 micro-lasers, 1 console screen and 1 piece of cable."
	req_components = list(
		/obj/item/stock_part/matter_bin = 2,
		/obj/item/stock_part/micro_laser = 2,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 1
	)

/obj/item/circuitboard/space_heater
	name = "circuit board (space heater)"
	matter_amounts = /datum/design/circuit/space_heater::materials
	origin_tech = /datum/design/circuit/space_heater::req_tech
	build_path = /obj/machinery/space_heater
	board_type = "machine"
	frame_desc = "Requires 1 micro-laser, 1 capacitor and 3 pieces of cable."
	req_components = list(
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/capacitor = 1,
		/obj/item/stack/cable_coil = 3
	)

/obj/item/circuitboard/suit_storage_unit
	name = "circuit board (suit storage unit)"
	matter_amounts = /datum/design/circuit/suit_storage_unit::materials
	origin_tech = /datum/design/circuit/suit_storage_unit::req_tech
	build_path = /obj/machinery/suit_storage_unit
	board_type = "machine"
	frame_desc = "Requires 1 capacitor, 1 console screen and 5 pieces of cable."
	req_components = list(
		/obj/item/stock_part/capacitor = 1,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 5
	)

/obj/item/circuitboard/suit_cycler
	name = "circuit board (suit cycler)"
	matter_amounts = /datum/design/circuit/suit_cycler::materials
	origin_tech = /datum/design/circuit/suit_cycler::req_tech
	build_path = /obj/machinery/suit_cycler
	board_type = "machine"
	frame_desc = "Requires 1 micro-manipulator, 1 micro-laser, 1 console screen and 5 pieces of cable."
	req_components = list(
		/obj/item/stock_part/manipulator = 1,
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/console_screen = 1,
		/obj/item/stack/cable_coil = 5
	)
	contain_parts = FALSE
	build_choices = alist(
		/obj/machinery/suit_cycler = "suit cycler",
		/obj/machinery/suit_cycler/engineering = "engineering suit cycler",
		/obj/machinery/suit_cycler/mining = "mining suit cycler",
		/obj/machinery/suit_cycler/security = "security suit cycler"
	)

/obj/item/circuitboard/emitter
	name = "circuit board (emitter)"
	matter_amounts = /datum/design/circuit/emitter::materials
	origin_tech = /datum/design/circuit/emitter::req_tech
	build_path = /obj/machinery/power/emitter
	board_type = "machine"
	frame_desc = "Requires 1 micro-laser and 1 micro-manipulator."
	req_components = list(
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stock_part/manipulator = 1
	)

/obj/item/circuitboard/field_generator
	name = "circuit board (field generator)"
	matter_amounts = /datum/design/circuit/field_generator::materials
	origin_tech = /datum/design/circuit/field_generator::req_tech
	build_path = /obj/machinery/field_generator
	board_type = "machine"
	frame_desc = "Requires 2 capacitors, 1 micro-laser and 5 pieces of cable."
	req_components = list(
		/obj/item/stock_part/capacitor = 2,
		/obj/item/stock_part/micro_laser = 1,
		/obj/item/stack/cable_coil = 5
	)