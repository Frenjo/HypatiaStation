//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/obj/machinery/computer/records/skills//TODO:SANITY
	name = "employment records"
	desc = "Used to view personnel employment records."
	icon_state = "medlaptop"
	req_one_access = list(ACCESS_BRIDGE)
	board_path = /obj/item/circuitboard/skills

	light_color = "#00b000"

	record_type = "Employment"

/obj/machinery/computer/records/skills/get_summary()
	return "<BR>\n	Employment/skills summary:<BR> [active_general.fields["notes"]]<BR>"

/obj/machinery/computer/records/skills/get_printed_summary()
	return "\nEmployment/Skills Summary:[active_general.fields["notes"]]<BR>"