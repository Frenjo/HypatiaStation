// Gygax Chassis
/datum/component/construction/unordered/mecha_chassis/gygax
	result = /datum/component/construction/mecha/combat/gygax
	steps = list(
		/obj/item/mecha_part/part/gygax/torso,
		/obj/item/mecha_part/part/gygax/head,
		/obj/item/mecha_part/part/gygax/left_arm,
		/obj/item/mecha_part/part/gygax/right_arm,
		/obj/item/mecha_part/part/gygax/left_leg,
		/obj/item/mecha_part/part/gygax/right_leg
	)

// Gygax
/datum/component/construction/mecha/combat/gygax
	result = /obj/mecha/combat/gygax

	base_icon_state = "gygax"

	central_circuit = /obj/item/circuitboard/mecha/gygax/main
	peripherals_circuit = /obj/item/circuitboard/mecha/gygax/peripherals
	optional_circuit = /obj/item/circuitboard/mecha/gygax/targeting

	scanning_module = /obj/item/stock_part/scanning_module/adv
	capacitor = /obj/item/stock_part/capacitor/adv

	internal_armour = /obj/item/stack/sheet/steel
	external_armour = /obj/item/mecha_part/part/gygax/armour

/datum/component/construction/mecha/combat/gygax/get_other_steps()
	. = ..()
	. += list(
		// 20
		list(
			"desc" = "The external armour plates are wrenched.",
			"key" = /decl/tool/welder,
			"message" = "welded external armour plates",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened external armour plates"
		)
	)

/datum/component/construction/mecha/combat/gygax/spawn_result()
	. = ..()
	feedback_inc("mecha_gygax_created", 1)