// Durand Chassis
/datum/component/construction/unordered/mecha_chassis/durand
	result = /datum/component/construction/mecha/combat/durand
	steps = list(
		/obj/item/mecha_part/part/durand/torso,
		/obj/item/mecha_part/part/durand/head,
		/obj/item/mecha_part/part/durand/left_arm,
		/obj/item/mecha_part/part/durand/right_arm,
		/obj/item/mecha_part/part/durand/left_leg,
		/obj/item/mecha_part/part/durand/right_leg
	)

// Durand
/datum/component/construction/mecha/combat/durand
	result = /obj/mecha/combat/durand

	base_icon_state = "durand"

	central_circuit = /obj/item/circuitboard/mecha/durand/main
	peripherals_circuit = /obj/item/circuitboard/mecha/durand/peripherals
	optional_circuit = /obj/item/circuitboard/mecha/durand/targeting

	scanning_module = /obj/item/stock_part/scanning_module/adv
	capacitor = /obj/item/stock_part/capacitor/adv

	internal_armour = /obj/item/stack/sheet/steel
	external_armour = /obj/item/mecha_part/part/durand/armour

/datum/component/construction/mecha/combat/durand/spawn_result()
	. = ..()
	feedback_inc("mecha_durand_created", 1)