// Dreadnought Chassis
/datum/component/construction/mecha_chassis/ripley/dreadnought
	result = /datum/component/construction/reversible/mecha/dreadnought

// Dreadnought
/datum/component/construction/reversible/mecha/dreadnought
	result = /obj/mecha/working/dreadnought
	steps = list(
		// 9
		list(
			"desc" = MECHA_DESC_PERIPHERAL_MODULE_SECURED,
			"key" = /obj/item/stack/sheet/steel,
			"amount" = 5,
			"message" = "installed internal armour layer",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened peripherals control module"
		),
		// 10
		list(
			"desc" = MECHA_DESC_INTERNAL_ARMOUR_INSTALLED,
			"icon_state" = "durand15",
			"key" = /decl/tool/wrench,
			"message" = "wrenched internal armour layer",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed internal armour layer"
		),
		// 11
		list(
			"desc" = MECHA_DESC_INTERNAL_ARMOUR_WRENCHED,
			"icon_state" = "durand16",
			"key" = /decl/tool/welder,
			"message" = "welded internal armour layer",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened internal armour layer"
		),
		// 12
		list(
			"desc" = MECHA_DESC_INTERNAL_ARMOUR_WELDED,
			"icon_state" = "durand17",
			"key" = /obj/item/stack/sheet/plasteel,
			"amount" = 5,
			"message" = "installed external armour layer",
			"back_key" = /decl/tool/welder,
			"back_message" = "cut away internal armour layer"
		),
		// 13
		list(
			"desc" = MECHA_DESC_EXTERNAL_ARMOUR_INSTALLED,
			"icon_state" = "durand18",
			"key" = /decl/tool/wrench,
			"message" = "wrenched external armour layer",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed external armour layer"
		),
		// 14
		list(
			"desc" = MECHA_DESC_EXTERNAL_ARMOUR_WRENCHED,
			"icon_state" = "dreadnought19",
			"key" = /decl/tool/welder,
			"message" = "welded external armour layer",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened external armour layer"
		)
	)

	base_icon_state = "durand"

	central_circuit = /obj/item/circuitboard/mecha/dreadnought/main
	peripherals_circuit = /obj/item/circuitboard/mecha/dreadnought/peripherals

/datum/component/construction/reversible/mecha/dreadnought/spawn_result()
	. = ..()
	feedback_inc("mecha_dreadnought_created", 1)