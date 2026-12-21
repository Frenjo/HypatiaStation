/obj/machinery/door/airlock/hatch
	name = "Airtight Hatch"
	icon = 'icons/obj/doors/station/hatch_base.dmi'
	door_colour = "#595960"
	stripe_base = null
	symbol_state = "symbol_vents"
	symbol_colour = "#595960"
	overlays_file = 'icons/obj/doors/station/hatch_overlays.dmi'
	bolts_light_colour = "#ffa72e"
	assembly_type = /obj/structure/door_assembly/door_assembly_hatch

/obj/machinery/door/airlock/hatch/maintenance
	name = "Maintenance Hatch" // I debated standardising these as "Airtight Maintenance Hatch" like the others but decided against it.
	door_colour = "#757575"
	stripe_colour = "#c0a940"
	stripe_base = "stripe"
	symbol_state = "symbol_m"
	symbol_colour = "#b69f3c"
	assembly_type = /obj/structure/door_assembly/door_assembly_mhatch

/obj/machinery/door/airlock/hatch/security
	name = "Airtight Security Hatch"
	door_colour = "#bc332f"
	stripe_colour = "#ea7f27"
	stripe_base = "stripe_cross"
	symbol_state = "symbol_s"
	symbol_colour = "#cc6a15"
	assembly_type = null