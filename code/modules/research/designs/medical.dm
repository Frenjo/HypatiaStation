/datum/design/medical
	name_prefix = "Medical Design"

/datum/design/medical/mass_spectrometer
	name = "Mass-Spectrometer"
	desc = "A device for analyzing chemicals in the blood."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 30, /decl/material/glass = 20)
	reliability_base = 76
	build_path = /obj/item/mass_spectrometer

/datum/design/medical/adv_mass_spectrometer
	name = "Advanced Mass-Spectrometer"
	desc = "A device for analyzing chemicals in the blood and their quantities."
	req_tech = alist(/decl/tech/magnets = 4, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 30, /decl/material/glass = 20)
	reliability_base = 74
	build_path = /obj/item/mass_spectrometer/adv

/datum/design/medical/reagent_scanner
	name = "Reagent Scanner"
	desc = "A device for identifying chemicals."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 30, /decl/material/glass = 20)
	reliability_base = 76
	build_path = /obj/item/reagent_scanner

/datum/design/medical/adv_reagent_scanner
	name = "Advanced Reagent Scanner"
	desc = "A device for identifying chemicals and their proportions."
	req_tech = alist(/decl/tech/magnets = 4, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 30, /decl/material/glass = 20)
	reliability_base = 74
	build_path = /obj/item/reagent_scanner/adv

/datum/design/medical/autopsy_scanner
	name = "Autopsy Scanner"
	desc = "Extracts information on wounds."
	req_tech = alist(/decl/tech/materials = 1, /decl/tech/biotech = 1)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 0.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/autopsy_scanner

/datum/design/medical/nanopaste
	name = "Nanopaste"
	desc = "A tube of paste containing swarms of repair nanites. Very effective in repairing robotic machinery."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/engineering = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 7000, /decl/material/glass = 7000)
	build_path = /obj/item/stack/nanopaste

/datum/design/medical/noreactbeaker
	name = "Cryostasis Beaker"
	desc = "A cryostasis beaker that allows for chemical storage without reactions. Can hold up to 50 units."
	req_tech = alist(/decl/tech/materials = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 3000)
	reliability_base = 76
	build_path = /obj/item/reagent_holder/glass/beaker/noreact

/datum/design/medical/bluespacebeaker
	name = "Bluespace Beaker"
	desc = "A bluespace beaker, powered by experimental bluespace technology and Element Cuban combined with the Compound Pete. Can hold up to 300 units."
	req_tech = alist(/decl/tech/materials = 6, /decl/tech/bluespace = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 3000, /decl/material/diamond = 500, /decl/material/plasma = 3000)
	reliability_base = 76
	build_path = /obj/item/reagent_holder/glass/beaker/bluespace

/datum/design/medical/scalpel_laser1
	name = "Basic Laser Scalpel"
	desc = "A scalpel augmented with a directed laser, for more precise cutting without blood entering the field. This one looks basic and could be improved."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/magnets = 2, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 12500, /decl/material/glass = 7500)
	build_path = /obj/item/scalpel/laser1

/datum/design/medical/scalpel_laser2
	name = "Improved Laser Scalpel"
	desc = "A scalpel augmented with a directed laser, for more precise cutting without blood entering the field. This one looks somewhat advanced."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/magnets = 4, /decl/tech/biotech = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 12500, /decl/material/glass = 7500, /decl/material/silver = 2500)
	build_path = /obj/item/scalpel/laser2

/datum/design/medical/scalpel_laser3
	name = "Advanced Laser Scalpel"
	desc = "A scalpel augmented with a directed laser, for more precise cutting without blood entering the field. This one looks to be the pinnacle of precision energy cutlery!"
	req_tech = alist(/decl/tech/materials = 6, /decl/tech/magnets = 5, /decl/tech/biotech = 4)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 12500, /decl/material/glass = 7500, /decl/material/silver = 2000, /decl/material/gold = 1500)
	build_path = /obj/item/scalpel/laser3

/datum/design/medical/scalpel_manager
	name = "Incision Management System"
	desc = "A true extension of the surgeon's body, this marvel instantly and completely prepares an incision allowing for the immediate commencement of therapeutic steps."
	req_tech = alist(/decl/tech/materials = 7, /decl/tech/magnets = 5, /decl/tech/biotech = 4, /decl/tech/programming = 4)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 12500, /decl/material/glass = 7500, /decl/material/silver = 1500, /decl/material/gold = 1500, /decl/material/diamond = 750)
	build_path = /obj/item/scalpel/manager

// Added hypospray to protolathe with some sensible-looking variables. -Frenjo
/datum/design/medical/hypospray
	name = "Hypospray"
	desc = "The DeForest Medical Corporation hypospray is a sterile, air-needle autoinjector for rapid administration of drugs to patients."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/biotech = 4, /decl/tech/engineering = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 7500, /decl/material/glass = 4500, /decl/material/silver = 1500, /decl/material/gold = 1500)
	build_path = /obj/item/reagent_holder/hypospray

/datum/design/medical/health_hud
	name = "Health Scanner HUD"
	desc = "A heads-up display that scans the humans in view and provides accurate data about their health status."
	req_tech = alist(/decl/tech/magnets = 3, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 50, /decl/material/glass = 50)
	build_path = /obj/item/clothing/glasses/hud/health

/datum/design/medical/health_analyser
	name = "Health Analyser"
	desc = "A handheld body scanner able to distinguish vital signs of the subject."
	req_tech = alist(/decl/tech/magnets = 1, /decl/tech/biotech = 1)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 200, /decl/material/glass = 50)
	build_path = /obj/item/health_analyser

/datum/design/medical/robot_analyser
	name = "Robot Analyser"
	desc = "A handheld scanner able to diagnose robotic injuries."
	req_tech = alist(/decl/tech/magnets = 1, /decl/tech/biotech = 1)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 200, /decl/material/glass = 50)
	build_path = /obj/item/robot_analyser

/datum/design/medical/antibody_scanner
	name = "Antibody Scanner"
	desc = "Used to scan living beings for antibodies in their blood."
	req_tech = alist(/decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 200, /decl/material/glass = 50)
	build_path = /obj/item/antibody_scanner

/datum/design/medical/stasis_bag
	name = "Stasis Bag"
	desc = "A folded, non-reusable bag designed to prevent additional damage to an occupant at the cost of genetic damage."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/biotech = 4)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 5 MATERIAL_SHEETS, /decl/material/silver = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/bodybag/cryo

/datum/design/medical/fixovein
	name = "FixOVein"
	desc = "A surgical tool for repairing damaged veins and organs."
	req_tech = alist(/decl/tech/materials = 1, /decl/tech/biotech = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 2.5 MATERIAL_SHEETS, /decl/material/glass = 1.25 MATERIAL_SHEETS)
	build_path = /obj/item/FixOVein

//////////////////////////
////////// MMIs //////////
//////////////////////////
/datum/design/medical/mmi
	name = "Man-Machine Interface"
	desc = "The Warrior's bland acronym, MMI, obscures the true horror of this monstrosity."
	req_tech = alist(/decl/tech/biotech = 3, /decl/tech/programming = 2)
	build_type = DESIGN_TYPE_PROTOLATHE | DESIGN_TYPE_ROBOFAB
	reliability_base = 76
	materials = alist(/decl/material/plastic = 1000, /decl/material/glass = 500)
	build_time = 7.5 SECONDS
	build_path = /obj/item/mmi
	categories = list("Robot Internal Components")

/datum/design/medical/mmi_radio
	name = "Radio-enabled Man-Machine Interface"
	desc = "The Warrior's bland acronym, MMI, obscures the true horror of this monstrosity. This one comes with a built-in radio."
	req_tech = alist(/decl/tech/biotech = 4, /decl/tech/programming = 3)
	build_type = DESIGN_TYPE_PROTOLATHE | DESIGN_TYPE_ROBOFAB
	reliability_base = 74
	materials = alist(/decl/material/plastic = 1200, /decl/material/glass = 500)
	build_time = 7.5 SECONDS
	build_path = /obj/item/mmi/radio_enabled
	categories = list("Robot Internal Components")

//////////////////////////////
////////// Implants //////////
//////////////////////////////
/datum/design/implant
	name_prefix = "Implant Design"

/datum/design/implant/mindshield
	name = "Mindshield"
	desc = "Protects you from brainwashing."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 1.75 MATERIAL_SHEETS, /decl/material/glass = 1.75 MATERIAL_SHEETS)
	build_path = /obj/item/implantcase/mindshield

/datum/design/implant/loyal
	name = "Loyalty"
	desc = "Makes you loyal or such."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 1.75 MATERIAL_SHEETS, /decl/material/glass = 1.75 MATERIAL_SHEETS)
	build_path = /obj/item/implantcase/loyalty

/datum/design/implant/chem
	name = "Chemical"
	desc = "Injects things."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 0.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/implantcase/chem

/datum/design/implant/free
	name = "Freedom"
	desc = "Use this to escape from those evil Red Shirts."
	req_tech = alist(/decl/tech/biotech = 3, /decl/tech/syndicate = 2)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 0.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/implantcase/freedom

/datum/design/implant/sad_trombone
	name = "Sad Trombone"
	desc = "Makes death amusing."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/biotech = 3) // Contains bananium.
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 1 MATERIAL_SHEET, /decl/material/bananium = 1 MATERIAL_SHEET)
	build_path = /obj/item/implantcase/sad_trombone

/datum/design/implant/tracking
	name = "Tracking"
	desc = "Lets a locator or prisoner management console find you."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 0.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/implantcase/tracking

/datum/design/implant/death_alarm
	name = "Death Alarm"
	desc = "Tells the crew over the radio if you die."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 3)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/plastic = 0.5 MATERIAL_SHEETS, /decl/material/glass = 0.5 MATERIAL_SHEETS)
	build_path = /obj/item/implantcase/death_alarm

/datum/design/implant/implanter
	name = "Implanter"
	desc = "Injects any implant from its case."
	req_tech = alist(/decl/tech/materials = 1, /decl/tech/biotech = 1)
	build_type = DESIGN_TYPE_PROTOLATHE
	materials = alist(/decl/material/steel = 0.5 MATERIAL_SHEETS, /decl/material/glass = 0.25 MATERIAL_SHEETS)
	build_path = /obj/item/implanter