// Brigand Chassis
/datum/component/construction/unordered/mecha_chassis/durand/brigand
	result = /datum/component/construction/mecha/combat/brigand

// Brigand
/datum/component/construction/mecha/combat/brigand
	result = /obj/mecha/combat/brigand

	base_icon_state = "durand"

	central_circuit = /obj/item/circuitboard/mecha/brigand/main
	peripherals_circuit = /obj/item/circuitboard/mecha/brigand/peripherals
	optional_circuit = /obj/item/circuitboard/mecha/brigand/targeting

	scanning_module = /obj/item/stock_part/scanning_module/phasic
	capacitor = /obj/item/stock_part/capacitor/super

	internal_armour = /obj/item/stack/sheet/plasteel
	external_armour = /obj/item/mecha_part/part/durand/armour/brigand

/datum/component/construction/mecha/combat/brigand/spawn_result()
	. = ..()
	feedback_inc("mecha_brigand_created", 1)