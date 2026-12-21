/obj/machinery/door/airlock/external
	name = "External Airlock"
	icon = 'icons/obj/doors/station/external_base.dmi'
	door_colour = "#cc3331"
	trim_colour = "#da9205"
	stripe_base = null
	symbol_state = "symbol_airlock"
	symbol_colour = "#cb5454"
	overlays_file = 'icons/obj/doors/station/external_overlays.dmi'
	deny_light_colour = "#fb6f00"
	bolts_light_colour = "#fb6f00"
	has_control_light = FALSE
	assembly_type = /obj/structure/door_assembly/door_assembly_ext

/obj/machinery/door/airlock/vault
	name = "Vault Airlock"
	icon = 'icons/obj/doors/vault.dmi'
	opacity = TRUE
	assembly_type = /obj/structure/door_assembly/door_assembly_highsecurity //Until somebody makes better sprites.

/obj/machinery/door/airlock/highsecurity
	name = "High-Tech Security Airlock"
	icon = 'icons/obj/doors/security/high_tech_security.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_highsecurity