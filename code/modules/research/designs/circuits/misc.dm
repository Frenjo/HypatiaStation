////////////////////////////////////////////
////////// Miscellaneous Circuits //////////
////////////////////////////////////////////
/datum/design/circuit/destructive_analyser
	name = "Destructive Analyser"
	desc = "Allows for the construction of circuit boards used to build a destructive analyser."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/destructive_analyser

/datum/design/circuit/protolathe
	name = "Protolathe"
	desc = "Allows for the construction of circuit boards used to build a protolathe."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/protolathe

/datum/design/circuit/circuit_imprinter
	name = "Circuit Imprinter"
	desc = "Allows for the construction of circuit boards used to build a circuit imprinter."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/circuit_imprinter

/datum/design/circuit/autolathe
	name = "Autolathe"
	desc = "Allows for the construction of circuit boards used to build an autolathe."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/autolathe

/datum/design/circuit/rdservercontrol
	name = "R&D Server Control Console"
	desc = "Allows for the construction of circuit boards used to build an R&D server control console."
	req_tech = alist(/decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/rdservercontrol

/datum/design/circuit/rdserver
	name = "R&D Server"
	desc = "Allows for the construction of circuit boards used to build an R&D server."
	req_tech = alist(/decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/rdserver

/datum/design/circuit/mechfab
	name = "Exosuit Fabricator"
	desc = "Allows for the construction of circuit boards used to build an exosuit fabricator."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/mechfab

/datum/design/circuit/robofab
	name = "Robotic Fabricator"
	desc = "Allows for the construction of circuit boards used to build a robotic fabricator."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/robofab

/datum/design/circuit/teleporter_hub
	name = "Teleporter Hub"
	desc = "Allows for the construction of circuit boards used to build a teleporter hub."
	req_tech = alist(/decl/tech/programming = 3, /decl/tech/bluespace = 2)
	build_path = /obj/item/circuitboard/teleporter_hub

/datum/design/circuit/teleporter_station
	name = "Teleporter Station"
	desc = "Allows for the construction of circuit boards used to build a teleporter station."
	req_tech = alist(/decl/tech/programming = 3, /decl/tech/bluespace = 2)
	build_path = /obj/item/circuitboard/teleporter_station

/datum/design/circuit/mech_bay_recharge_port
	name = "Mech Bay Power Port"
	desc = "Allows for the construction of circuit boards used to build a mech bay power port."
	req_tech = alist(/decl/tech/power_storage = 3, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/mech_bay_recharge_port

/datum/design/circuit/mech_bay_recharge_floor
	name = "Mech Bay Recharge Station"
	desc = "Allows for the construction of circuit boards used to build a mech bay recharge station."
	req_tech = alist(/decl/tech/power_storage = 3, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/mech_bay_recharge_floor

/datum/design/circuit/sleeper
	name = "Sleeper"
	desc = "Allows for the construction of circuit boards used to build a sleeper."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/sleeper

/datum/design/circuit/sleep_console
	name = "Sleeper Console"
	desc = "Allows for the construction of circuit boards used to build a sleeper console."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/sleep_console

/datum/design/circuit/body_scanner
	name = "Body Scanner"
	desc = "Allows for the construction of circuit boards used to build a body scanner."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/body_scanner

/datum/design/circuit/body_scanconsole
	name = "Body Scanner Console"
	desc = "Allows for the construction of circuit boards used to build a body scanner console."
	req_tech = alist(/decl/tech/magnets = 2, /decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/body_scanconsole

/datum/design/circuit/recharger
	name = "Recharger"
	desc = "Allows for the construction of circuit boards used to build a recharger for energy weapons, stun batons and power cells."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/power_storage = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/recharger

/datum/design/circuit/cell_charger
	name = "Heavy-Duty Cell Charger"
	desc = "Allows for the construction of circuit boards used to build a heavy-duty cell charger."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/power_storage = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/cell_charger

/datum/design/circuit/recharge_station
	name = "Cyborg Recharging Station"
	desc = "Allows for the construction of circuit boards used to build a cyborg recharging station."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/recharge_station

////////////////////////////////////////
////////// Generator Circuits //////////
////////////////////////////////////////
/datum/design/circuit/pacman
	name = "P.A.C.M.A.N.-type Portable Generator"
	desc = "Allows for the construction of circuit boards used to build a P.A.C.M.A.N.-type portable generator."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/power_storage = 3, /decl/tech/programming = 3, /decl/tech/plasma = 3)
	reliability_base = 79
	build_path = /obj/item/circuitboard/pacman

/datum/design/circuit/superpacman
	name = "S.U.P.E.R.P.A.C.M.A.N.-type Portable Generator"
	desc = "Allows for the construction of circuit boards used to build a S.U.P.E.R.P.A.C.M.A.N.-type portable generator."
	req_tech = alist(/decl/tech/engineering = 4, /decl/tech/power_storage = 4, /decl/tech/programming = 3)
	reliability_base = 76
	build_path = /obj/item/circuitboard/pacman/super

/datum/design/circuit/mrspacman
	name = "M.R.S.P.A.C.M.A.N.-type Portable Generator"
	desc = "Allows for the construction of circuit boards used to build a M.R.S.P.A.C.M.A.N.-type portable generator."
	req_tech = alist(/decl/tech/engineering = 5, /decl/tech/power_storage = 5, /decl/tech/programming = 3)
	reliability_base = 74
	build_path = /obj/item/circuitboard/pacman/mrs

////////////////////////////////////////////
////////// Power Storage Circuits //////////
////////////////////////////////////////////
/datum/design/circuit/cell_rack
	name = "CRES"
	desc = "Allows for the construction of circuit boards used to build a cell rack energy storage unit."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/power_storage = 3)
	build_path = /obj/item/circuitboard/cell_rack

/////////////////////////////////////
////////// Office Circuits //////////
/////////////////////////////////////
/datum/design/circuit/photocopier
	name = "Photocopier"
	desc = "Allows for the construction of circuit boards used to build a photocopier."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/photocopier

/datum/design/circuit/fax_machine
	name = "Fax Machine"
	desc = "Allows for the construction of circuit boards used to build a fax machine."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/fax_machine

//////////////////////////////////////////
////////// Engineering Circuits //////////
//////////////////////////////////////////
/datum/design/circuit/gas_cooler
	name = "Gas Cooling System"
	desc = "Allows for the construction of circuit boards used to build a gas cooling system."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/power_storage = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/gas_cooler

/datum/design/circuit/gas_heater
	name = "Gas Heating System"
	desc = "Allows for the construction of circuit boards used to build a gas heating system."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/power_storage = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/gas_heater

/datum/design/circuit/space_heater
	name = "Space Heater"
	desc = "Allows for the construction of circuit boards used to build a space heater."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/power_storage = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/space_heater

/datum/design/circuit/suit_storage_unit
	name = "Suit Storage Unit"
	desc = "Allows for the construction of circuit boards used to build a suit storage unit."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/engineering = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/suit_storage_unit

/datum/design/circuit/suit_cycler
	name = "Suit Cycler"
	desc = "Allows for the construction of circuit boards used to build a suit cycler."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/engineering = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/suit_cycler

/datum/design/circuit/emitter
	name = "Emitter"
	desc = "Allows for the construction of circuit boards used to build an emitter."
	req_tech = alist(/decl/tech/engineering = 5, /decl/tech/power_storage = 5, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/emitter

/datum/design/circuit/field_generator
	name = "Field Generator"
	desc = "Allows for the construction of circuit boards used to build a field generator."
	req_tech = alist(/decl/tech/engineering = 5, /decl/tech/power_storage = 5, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/field_generator

//////////////////////////////////////
////////// Medical Circuits //////////
//////////////////////////////////////
/datum/design/circuit/chem_dispenser
	name = "Chem Dispenser"
	desc = "Allows for the construction of circuit boards used to build a chem dispenser."
	req_tech = alist(/decl/tech/materials = 4, /decl/tech/biotech = 4, /decl/tech/programming = 4)
	build_path = /obj/item/circuitboard/chem_dispenser

/datum/design/circuit/chem_master
	name = "ChemMaster 3000"
	desc = "Allows for the construction of circuit boards used to build a ChemMaster 3000."
	req_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/chem_master

/datum/design/circuit/reagentgrinder
	name = "All-In-One Grinder"
	desc = "Allows for the construction of circuit boards used to build an All-In-One Grinder."
	req_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/reagentgrinder

/datum/design/circuit/cryo_cell
	name = "Cryo Cell"
	desc = "Allows for the construction of circuit boards used to build a cryo cell."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/biotech = 4, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/cryo_cell

/datum/design/circuit/disease_incubator
	name = "Pathogenic Incubator"
	desc = "Allows for the construction of circuit boards used to build a pathogenic incubator."
	req_tech = alist(/decl/tech/biotech = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/disease_incubator

/datum/design/circuit/disease_analyser
	name = "Disease Analyser"
	desc = "Allows for the construction of circuit boards used to build a disease analyser."
	req_tech = alist(/decl/tech/biotech = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/disease_analyser

/////////////////////////////////////////
////////// Excavation Circuits //////////
/////////////////////////////////////////
/datum/design/circuit/radiocarbon_spectrometer
	name = "Radiocarbon Spectrometer"
	desc = "Allows for the construction of circuit boards used to build a radiocarbon spectrometer."
	req_tech = alist(/decl/tech/magnets = 3, /decl/tech/engineering = 2, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/radiocarbon_spectrometer

/datum/design/circuit/suspension_generator
	name = "Suspension Field Generator"
	desc = "Allows for the construction of circuit boards used to build a suspension field generator."
	req_tech = alist(/decl/tech/magnets = 3, /decl/tech/engineering = 2, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/suspension_generator

/datum/design/circuit/anomaly_analyser
	name = "Anomaly Analyser"
	desc = "Allows for the construction of circuit boards used to build an anomaly analyser."
	req_tech = alist(/decl/tech/magnets = 4, /decl/tech/engineering = 3, /decl/tech/programming = 4, /decl/tech/bluespace = 2)
	build_path = /obj/item/circuitboard/anomaly_analyser

/datum/design/circuit/anomaly_scanner_pad
	name = "Anomaly Scanner Pad"
	desc = "Allows for the construction of circuit boards used to build an anomaly scanner pad."
	req_tech = alist(/decl/tech/magnets = 4, /decl/tech/engineering = 3, /decl/tech/programming = 4, /decl/tech/bluespace = 2)
	build_path = /obj/item/circuitboard/anomaly_scanner_pad

/datum/design/circuit/particle_harvester
	name = "Exotic Particle Harvester"
	desc = "Allows for the construction of circuit boards used to build an exotic particle harvester."
	req_tech = alist(/decl/tech/magnets = 4, /decl/tech/engineering = 3, /decl/tech/programming = 4, /decl/tech/bluespace = 2)
	build_path = /obj/item/circuitboard/particle_harvester

/datum/design/circuit/telepad
	name = "Telepad"
	desc = "Allows for the construction of circuit boards used to build a telepad."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/programming = 4, /decl/tech/bluespace = 4)
	build_path = /obj/item/circuitboard/telepad

/datum/design/circuit/telescience_console
	name = "Telepad Control Console"
	desc = "Allows for the construction of circuit boards used to build a telepad control console."
	req_tech = alist(/decl/tech/engineering = 3, /decl/tech/programming = 4, /decl/tech/bluespace = 4)
	build_path = /obj/item/circuitboard/telescience_console

/////////////////////////////////////
////////// Supply Circuits //////////
/////////////////////////////////////
/datum/design/circuit/unloading_machine
	name = "Unloading Machine"
	desc = "Allows for the construction of circuit boards used to build an unloading machine."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/unloading_machine

/datum/design/circuit/ore_furnace
	name = "Furnace"
	desc = "Allows for the construction of circuit boards used to build a furnace."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/processing_unit

/datum/design/circuit/ore_furnace_console
	name = "Production Machine Console"
	desc = "Allows for the construction of circuit boards used to build a production machine console."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/processing_unit_console

/datum/design/circuit/stacking_machine
	name = "Stacking Machine"
	desc = "Allows for the construction of circuit boards used to build a stacking machine."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/stacking_machine

/datum/design/circuit/stacking_machine_console
	name = "Stacking Machine Console"
	desc = "Allows for the construction of circuit boards used to build a stacking machine console."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/stacking_unit_console

/datum/design/circuit/coin_press
	name = "Coin Press"
	desc = "Allows for the construction of circuit boards used to build a coin press."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/coin_press

//////////////////////////////////////
////////// Service Circuits //////////
//////////////////////////////////////
/datum/design/circuit/soda_dispenser
	name = "Soda Fountain"
	desc = "Allows for the construction of circuit boards used to build a soda fountain."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/biotech = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/chem_dispenser/soda

/datum/design/circuit/booze_dispenser
	name = "Booze Dispenser"
	desc = "Allows for the construction of circuit boards used to build a booze dispenser."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/biotech = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/chem_dispenser/booze

/datum/design/circuit/condimaster
	name = "CondiMaster 3000"
	desc = "Allows for the construction of circuit boards used to build a CondiMaster 3000."
	req_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/chem_master/condimaster

/datum/design/circuit/microwave
	name = "Microwave"
	desc = "Allows for the construction of circuit boards used to build a microwave."
	req_tech = alist(/decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/microwave

/datum/design/circuit/processor
	name = "Food Processor"
	desc = "Allows for the construction of circuit boards used to build a food processor."
	req_tech = alist(/decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/processor

/datum/design/circuit/juicer
	name = "Juicer"
	desc = "Allows for the construction of circuit boards used to build a juicer."
	req_tech = alist(/decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/juicer

/datum/design/circuit/gibber
	name = "Gibber"
	desc = "Allows for the construction of circuit boards used to build a gibber."
	req_tech = alist(/decl/tech/materials = 2, /decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/gibber

/datum/design/circuit/smartfridge
	name = "SmartFridge"
	desc = "Allows for the construction of circuit boards used to build a SmartFridge."
	req_tech = alist(/decl/tech/engineering = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/smartfridge

/datum/design/circuit/hydroponics
	name = "Hydroponics Tray"
	desc = "Allows for the construction of circuit boards used to build a hydroponics tray."
	req_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/hydroponics

/datum/design/circuit/seed_extractor
	name = "Seed Extractor"
	desc = "Allows for the construction of circuit boards used to build a seed extractor."
	req_tech = alist(/decl/tech/biotech = 2, /decl/tech/programming = 2)
	build_path = /obj/item/circuitboard/seed_extractor

/datum/design/circuit/biogenerator
	name = "Biogenerator"
	desc = "Allows for the construction of circuit boards used to build a biogenerator."
	req_tech = alist(/decl/tech/materials = 3, /decl/tech/biotech = 3, /decl/tech/programming = 3)
	build_path = /obj/item/circuitboard/biogenerator

/datum/design/circuit/washing_machine
	name = "Washing Machine"
	desc = "Allows for the construction of circuit boards used to build a washing machine."
	req_tech = alist(/decl/tech/engineering = 2)
	build_path = /obj/item/circuitboard/washing_machine