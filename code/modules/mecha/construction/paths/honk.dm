// H.O.N.K Chassis
/datum/component/construction/unordered/mecha_chassis/honk
	result = /datum/component/construction/mecha/honk
	steps = list(
		/obj/item/mecha_part/part/honk/torso,
		/obj/item/mecha_part/part/honk/head,
		/obj/item/mecha_part/part/honk/left_arm,
		/obj/item/mecha_part/part/honk/right_arm,
		/obj/item/mecha_part/part/honk/left_leg,
		/obj/item/mecha_part/part/honk/right_leg
	)

// H.O.N.K
// This has its own steps instead of the usual ones, none of which can be undone.
/datum/component/construction/mecha/honk
	result = /obj/mecha/combat/honk
	steps = list(
		list(
			"key" = /obj/item/bikehorn,
			"message" = "HONK!"
		),
		list(
			"key" = /obj/item/circuitboard/mecha/honk/main,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed central control module"
		),
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "secured central control module"
		),
		list(
			"key" = /obj/item/circuitboard/mecha/honk/peripherals,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed peripherals control module"
		),
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "secured peripherals control module"
		),
		list(
			"key" = /obj/item/circuitboard/mecha/honk/targeting,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed targeting module"
		),
		list(
			"key" = /decl/tool/screwdriver,
			"message" = "secured targeting module"
		),
		list(
			"key" = /obj/item/clothing/mask/gas/clown_hat,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "added clown wig and mask"
		),
		list(
			"key" = /obj/item/bikehorn,
			"message" = "HONK!"
		),
		list(
			"key" = /obj/item/clothing/shoes/clown_shoes,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "added clown shoes"
		),
		list(
			"key" = /obj/item/bikehorn,
			"message" = "HONK!"
		)
	)

/datum/component/construction/mecha/honk/get_steps()
	return steps

/datum/component/construction/mecha/honk/custom_action(diff, obj/item/used_item, mob/living/user)
	. = ..()
	if(. && istype(used_item, /obj/item/bikehorn))
		playsound(parent_datum, 'sound/items/bikehorn.ogg', 50, 1)

/datum/component/construction/mecha/honk/spawn_result()
	. = ..()
	feedback_inc("mecha_honk_created", 1)