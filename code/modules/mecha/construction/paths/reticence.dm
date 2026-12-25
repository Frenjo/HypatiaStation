// Chassis
/datum/component/construction/unordered/mecha_chassis/reticence
	result = /datum/component/construction/mecha/reticence
	steps = list(
		/obj/item/mecha_part/part/reticence/torso,
		/obj/item/mecha_part/part/reticence/head,
		/obj/item/mecha_part/part/reticence/left_arm,
		/obj/item/mecha_part/part/reticence/right_arm,
		/obj/item/mecha_part/part/reticence/left_leg,
		/obj/item/mecha_part/part/reticence/right_leg
	)

// Reticence
// This has its own steps instead of the usual ones, none of which can be undone.
/datum/component/construction/mecha/reticence
	result = /obj/mecha/combat/reticence
	steps = list(
		list(
			"key" = /obj/item/toy/crayon/mime,
			"message" = "..."
		),
		list(
			"key" = /obj/item/circuitboard/mecha/reticence/main,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed central control module"
		),
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "secured central control module"
		),
		list(
			"key" = /obj/item/circuitboard/mecha/reticence/peripherals,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed peripherals control module"
		),
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "secured peripherals control module"
		),
		list(
			"key" = /obj/item/circuitboard/mecha/reticence/targeting,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed targeting module"
		),
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "secured targeting module"
		),
		list(
			"key" = /obj/item/clothing/suit/suspenders,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "added suspenders"
		),
		list(
			"key" = /obj/item/toy/crayon/mime,
			"message" = "..."
		),
		list(
			"key" = /obj/item/clothing/mask/gas/mime,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "added mime mask"
		),
		list(
			"key" = /obj/item/toy/crayon/mime,
			"message" = "..."
		),
		list(
			"key" = /obj/item/clothing/head/beret,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "added beret"
		),
		list(
			"key" = /obj/item/toy/crayon/mime,
			"message" = "..."
		)
	)

/datum/component/construction/mecha/reticence/get_steps()
	return steps

/datum/component/construction/mecha/reticence/spawn_result()
	. = ..()
	feedback_inc("mecha_reticence_created", 1)