/obj/machinery/door/airlock/glass
	name = "Glass Airlock"
	icon = 'icons/obj/doors/station/glass_base.dmi'
	door_colour = "#d3d1d1"
	stripe_base = null
	overlays_file = 'icons/obj/doors/station/glass_overlays.dmi'
	opacity = FALSE

	glass = TRUE

	sound_path = 'sound/machines/windowdoor.ogg'
	sound_volume = 100

/obj/machinery/door/airlock/glass/command
	name = "Glass Command Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#3e5d85"
	stripe_colour = "#437ca8"
	stripe_base = "stripe_light"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_com

/obj/machinery/door/airlock/glass/engineering
	name = "Glass Engineering Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#c59e2e"
	stripe_colour = "#872b31"
	stripe_base = "stripe_light"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_eng

/obj/machinery/door/airlock/glass/security
	name = "Glass Security Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#c23431"
	stripe_colour = "#e07925"
	stripe_base = "stripe_light"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_sec

/obj/machinery/door/airlock/glass/medical
	name = "Glass Medical Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#456d42"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_med

/obj/machinery/door/airlock/glass/research
	name = "Glass Research Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#6a426d"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'

	heat_proof = TRUE
	assembly_type = /obj/structure/door_assembly/door_assembly_research

/obj/machinery/door/airlock/glass/mining
	name = "Glass Mining Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#b6883d"
	stripe_colour = "#73400d"
	stripe_base = "stripe_dark"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_min

/obj/machinery/door/airlock/glass/atmos
	name = "Glass Atmospherics Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#c59e2e"
	stripe_colour = "#4da496"
	stripe_highlight_colour = "#53b3a5"
	stripe_base = "stripe"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_atmo

/obj/machinery/door/airlock/glass/science
	name = "Glass Science Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#7844ec"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	assembly_type = /obj/structure/door_assembly/door_assembly_science

/obj/machinery/door/airlock/glass/medres
	name = "Glass Medical-Research Airlock"
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#d0d0d0"
	trim_colour = "#9c9c9c"
	stripe_colour = "#446c42"
	stripe_right_colour = "#6c426f"
	stripe_highlight_colour = "#c5c5c5"
	stripe_base = "stripe_dark"
	overlays_file = 'icons/obj/doors/station/door_overlays.dmi'
	//assembly_type = /obj/structure/door_assembly/door_assembly_research