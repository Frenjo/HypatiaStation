/obj/machinery/door/airlock/command
	name = "Command Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#3e5d85"
	stripe_colour = null
	stripe_base = "stripe"
	symbol_state = "symbol_c"
	symbol_colour = "#517eb1"
	assembly_type = /obj/structure/door_assembly/door_assembly_com

/obj/machinery/door/airlock/security
	name = "Security Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#c23431"
	stripe_colour = null
	stripe_base = "stripe"
	symbol_state = "symbol_s"
	symbol_colour = "#cc6a15"
	assembly_type = /obj/structure/door_assembly/door_assembly_sec

/obj/machinery/door/airlock/engineering
	name = "Engineering Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#c59e2e"
	stripe_colour = null
	stripe_base = "stripe"
	symbol_state = "symbol_e"
	symbol_colour = "#862222"
	assembly_type = /obj/structure/door_assembly/door_assembly_eng

/obj/machinery/door/airlock/medical
	name = "Medical Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#456d42"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	assembly_type = /obj/structure/door_assembly/door_assembly_med

/obj/machinery/door/airlock/centcom
	name = "CentCom Airlock"
	icon = 'icons/obj/doors/station/centcom_base.dmi'
	door_colour = "#595960"
	trim_colour = "#585860"
	stripe_base = null
	overlays_file = 'icons/obj/doors/station/centcom_overlays.dmi'

/obj/machinery/door/airlock/freezer
	name = "Freezer Airlock"
	icon = 'icons/obj/doors/station/freezer_base.dmi'
	door_colour = "#e5e5e5"
	trim_colour = "#f3f3f3"
	stripe_base = null
	overlays_file = 'icons/obj/doors/station/freezer_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_fre

/obj/machinery/door/airlock/mining
	name = "Mining Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#b6883d"
	stripe_colour = "#73400d"
	stripe_base = "stripe_dark"
	assembly_type = /obj/structure/door_assembly/door_assembly_min

/obj/machinery/door/airlock/atmos
	name = "Atmospherics Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#c59e2e"
	stripe_colour = "#4da496"
	stripe_highlight_colour = "#53b3a5"
	stripe_base = "stripe"
	symbol_state = "symbol_a"
	symbol_colour = "#862222"
	assembly_type = /obj/structure/door_assembly/door_assembly_atmo

/obj/machinery/door/airlock/research
	name = "Research Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#6a426d"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	assembly_type = /obj/structure/door_assembly/door_assembly_research

// Adds dual medical/research airlocks, I sprited these too. -Frenjo
/obj/machinery/door/airlock/medres
	name = "Medical-Research Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#446c42"
	stripe_right_colour = "#6c426f"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	//assembly_type = /obj/structure/door_assembly/door_assembly_research

/obj/machinery/door/airlock/science
	name = "Science Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#7844ec"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	assembly_type = /obj/structure/door_assembly/door_assembly_science