/obj/machinery/door/airlock/command
	name = "Command Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#3c5a80"
	symbol_state = "symbol_c"
	symbol_colour = "#517eb1"
	assembly_type = /obj/structure/door_assembly/door_assembly_com

/obj/machinery/door/airlock/security
	name = "Security Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#bb322f"
	symbol_state = "symbol_s"
	symbol_colour = "#cc6a15"
	assembly_type = /obj/structure/door_assembly/door_assembly_sec

/obj/machinery/door/airlock/engineering
	name = "Engineering Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#be982d"
	symbol_state = "symbol_e"
	symbol_colour = "#862222"
	assembly_type = /obj/structure/door_assembly/door_assembly_eng

/obj/machinery/door/airlock/medical
	name = "Medical Airlock"
	icon = 'icons/obj/doors/medsci/medical.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_med

/obj/machinery/door/airlock/centcom
	name = "CentCom Airlock"
	icon = 'icons/obj/doors/ele.dmi'

/obj/machinery/door/airlock/freezer
	name = "Freezer Airlock"
	icon = 'icons/obj/doors/freezer.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_fre

/obj/machinery/door/airlock/mining
	name = "Mining Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#b0833b"
	stripe_colour = "#6a3b0c"
	assembly_type = /obj/structure/door_assembly/door_assembly_min

/obj/machinery/door/airlock/atmos
	name = "Atmospherics Airlock"
	icon = 'icons/obj/doors/engineering/atmos.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_atmo

/obj/machinery/door/airlock/research
	name = "Research Airlock"
	icon = 'icons/obj/doors/medsci/research.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_research

// Adds dual medical/research airlocks, I sprited these too. -Frenjo
/obj/machinery/door/airlock/medres
	name = "Medical-Research Airlock"
	icon = 'icons/obj/doors/medsci/medsci.dmi'
	//assembly_type = /obj/structure/door_assembly/door_assembly_research

/obj/machinery/door/airlock/science
	name = "Science Airlock"
	icon = 'icons/obj/doors/medsci/science.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_science