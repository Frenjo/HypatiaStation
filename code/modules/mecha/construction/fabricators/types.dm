//////////////////////////////
///// Robotic Fabricator /////
//////////////////////////////
/obj/machinery/robotics_fabricator/robotic
	name = "robotic fabricator"
	desc = "A machine that fabricates robot parts, internal components, upgrade modules, mechanical organs and power cells."
	icon = 'icons/obj/machines/fabricators/robotic.dmi'

	accepted_materials = list(
		/decl/material/iron, /decl/material/steel, /decl/material/plastic,
		/decl/material/glass, /decl/material/silver, /decl/material/gold,
		/decl/material/diamond, /decl/material/uranium, /decl/material/plasma,
		/decl/material/bananium
	)

	ui_title = "Robotic Fabricator"
	design_flag = DESIGN_TYPE_ROBOFAB

	part_sets = list(
		"Robots" = list("Robot", "Robot Internal Components", "Robot Upgrade Modules"),
		"Machines" = list("Machine Organs"),
		"Medical" = list("Mechanical Organs"),
		"Other" = list("Power Cells")
	)

/obj/machinery/robotics_fabricator/robotic/add_parts()
	. = ..()
	component_parts.Add(new /obj/item/circuitboard/robofab(src))

////////////////////////////
///// Mecha Fabricator /////
////////////////////////////
/obj/machinery/robotics_fabricator/mecha
	name = "exosuit fabricator"
	desc = "A machine that fabricates exosuit parts, equipment and power cells."
	icon = 'icons/obj/machines/fabricators/mecha.dmi'

	// Durasteel, imperium, verdantium and morphium are considered "hidden materials" meaning they won't display unless present.
	accepted_materials = list(
		/decl/material/iron, /decl/material/steel, /decl/material/plastic,
		/decl/material/glass, /decl/material/silver, /decl/material/gold,
		/decl/material/diamond, /decl/material/uranium, /decl/material/plasma,
		/decl/material/bananium, /decl/material/tranquilite, /decl/material/durasteel,
		/decl/material/imperium, /decl/material/verdantium, /decl/material/morphium
	)

	ui_title = "Exosuit Fabricator"
	design_flag = DESIGN_TYPE_MECHFAB

	exosuit_group = "Exosuits"
	part_sets = list(
		"Exosuits" = list(
			"Ripley", "Firefighter", "Rescue Ranger", "Dreadnought", "Bulwark",
			"Clarke",
			"Odysseus",
			"Gygax", "Serenity",
			"Durand", "Archambeau", "Brigand",
			"Phazon", "Janus" = FALSE, "Imperion" = FALSE, // These are so high tech they need the safeties disabled (they need it emagged).
			"H.O.N.K",
			"Reticence",
			"Justice" = FALSE // This one's associative because it's hidden unless emagged.
		),
		"Equipment" = list(
			"General Exosuit Equipment",
			"Working Exosuit Equipment",
			"Medical Exosuit Equipment",
			"Combat Exosuit Equipment", "Exosuit Weapons",
			"Exosuit Conversion Kits"
		),
		"Other" = list("Power Cells")
	)

/obj/machinery/robotics_fabricator/mecha/add_parts()
	. = ..()
	component_parts.Add(new /obj/item/circuitboard/mechfab(src))