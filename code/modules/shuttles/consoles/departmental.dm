// Ported 'shuttles' module from Heaven's Gate - NSS Eternal...
// As part of the docking controller port, because rewriting that code is spaghetti.
// And I ain't doing it. -Frenjo

/obj/machinery/computer/shuttle_control/mining
	name = "mining shuttle control console"
	shuttle_tag = "Mining"
	req_access = list(ACCESS_MINING)
	board_path = /obj/item/circuitboard/mining_shuttle

/obj/machinery/computer/shuttle_control/engineering
	name = "engineering shuttle control console"
	shuttle_tag = "Engineering"
	req_one_access = list(ACCESS_ENGINE_EQUIP, ACCESS_ATMOSPHERICS)
	board_path = /obj/item/circuitboard/engineering_shuttle

/obj/machinery/computer/shuttle_control/research
	name = "research shuttle control console"
	shuttle_tag = "Research"
	req_access = list(ACCESS_RESEARCH)
	board_path = /obj/item/circuitboard/research_shuttle

/obj/machinery/computer/shuttle_control/prison
	name = "prison shuttle control console"
	shuttle_tag = "Prison"
	req_access = list(ACCESS_SECURITY)
	board_path = /obj/item/circuitboard/prison_shuttle