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
	build_path = /obj/machinery/computer/skills