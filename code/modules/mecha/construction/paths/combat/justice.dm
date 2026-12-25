// Justice Chassis
/datum/component/construction/unordered/mecha_chassis/justice
	result = /datum/component/construction/mecha/combat/justice
	steps = list(
		/obj/item/mecha_part/part/justice/torso,
		/obj/item/mecha_part/part/justice/left_arm,
		/obj/item/mecha_part/part/justice/right_arm,
		/obj/item/mecha_part/part/justice/left_leg,
		/obj/item/mecha_part/part/justice/right_leg
	)

// Justice
/datum/component/construction/mecha/combat/justice
	result = /obj/mecha/combat/justice

	base_icon_state = "justice"

	scanning_module = /obj/item/stock_part/scanning_module/adv
	capacitor = /obj/item/stock_part/capacitor/adv

// This one is a weirdo and has no peripherals board.
/datum/component/construction/mecha/combat/justice/get_circuit_steps()
	. = list(
		list(
			"desc" = "The wiring is adjusted.",
			"key" = /obj/item/circuitboard/mecha/justice/main,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed central control module",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "disconnected wiring"
		),
		list(
			"desc" = "The central control module is installed.",
			"key" = /decl/tool/screwdriver,
			"message" = "secured central control module",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed central control module"
		),
		list(
			"desc" = "The central control module is secured.",
			"key" = /obj/item/circuitboard/mecha/justice/targeting,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed targeting module",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened central control module"
		),
		list(
			"desc" = "The targeting module is installed.",
			"key" = /decl/tool/screwdriver,
			"message" = "secured targeting module",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed targeting module"
		)
	)

/datum/component/construction/mecha/combat/justice/get_other_steps()
	. = list(
		list(
			"desc" = "The [capacitor::name] is secured.",
			"key" = /obj/item/bluespace_crystal/artificial,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed artificial bluespace crystal",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened [capacitor::name]"
		),
		list(
			"desc" = "An artificial bluespace crystal is installed.",
			"key" = /obj/item/mecha_part/part/justice/armour,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed external armour plates",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "removed artificial bluespace crystal"
		),
		list(
			"desc" = "The external armour plates are installed.",
			"key" = /decl/tool/wrench,
			"message" = "wrenched external armour plates",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed external armour plates"
		),
		list(
			"desc" = "The external armour plates are wrenched.",
			"key" = /decl/tool/welder,
			"message" = "welded external armour plates",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened external armour plates"
		)
	)

/datum/component/construction/mecha/combat/justice/spawn_result()
	. = ..()
	feedback_inc("mecha_justice_created", 1)