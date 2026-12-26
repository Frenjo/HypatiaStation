// Bulwark Chassis
/datum/component/construction/unordered/mecha_chassis/ripley/bulwark
	result = /datum/component/construction/mecha/combat/bulwark

// Bulwark
/datum/component/construction/mecha/combat/bulwark
	result = /obj/mecha/working/dreadnought/bulwark

	base_icon_state = "durand"

	central_circuit = /obj/item/circuitboard/mecha/dreadnought/main
	peripherals_circuit = /obj/item/circuitboard/mecha/dreadnought/peripherals
	optional_circuit = /obj/item/circuitboard/mecha/bulwark/targeting

	scanning_module = /obj/item/stock_part/scanning_module/adv
	capacitor = /obj/item/stock_part/capacitor/adv

	internal_armour = /obj/item/stack/sheet/steel
	external_armour = /obj/item/mecha_part/part/durand/armour

/datum/component/construction/mecha/combat/bulwark/spawn_result()
	. = ..()
	feedback_inc("mecha_bulwark_created", 1)