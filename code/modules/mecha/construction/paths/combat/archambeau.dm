// Archambeau Chassis
/datum/component/construction/unordered/mecha_chassis/durand/archambeau
	result = /datum/component/construction/mecha/combat/archambeau

// Archambeau
/datum/component/construction/mecha/combat/archambeau
	result = /obj/mecha/combat/durand/archambeau

	base_icon_state = "durand"

	central_circuit = /obj/item/circuitboard/mecha/archambeau/main
	peripherals_circuit = /obj/item/circuitboard/mecha/archambeau/peripherals
	optional_circuit = /obj/item/circuitboard/mecha/archambeau/targeting

	scanning_module = /obj/item/stock_part/scanning_module/phasic
	capacitor = /obj/item/stock_part/capacitor/super

	internal_armour = /obj/item/stack/sheet/steel
	external_armour = /obj/item/mecha_part/part/durand/armour/archambeau

/datum/component/construction/mecha/combat/archambeau/spawn_result()
	. = ..()
	feedback_inc("mecha_archambeau_created", 1)