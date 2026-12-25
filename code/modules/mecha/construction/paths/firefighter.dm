// Firefighter Chassis
/datum/component/construction/unordered/mecha_chassis/firefighter
	result = /datum/component/construction/mecha/firefighter
	steps = list(
		/obj/item/mecha_part/part/ripley/torso,
		/obj/item/mecha_part/part/ripley/left_arm,
		/obj/item/mecha_part/part/ripley/right_arm,
		/obj/item/mecha_part/part/ripley/left_leg,
		/obj/item/mecha_part/part/ripley/right_leg,
		/obj/item/clothing/suit/fire
	)

/datum/component/construction/unordered/mecha_chassis/firefighter/custom_action(key, obj/item/used_item, mob/living/user)
	var/atom/holder = parent_datum
	// This has to be very special snowflake for player-facing neatness reasons.
	var/is_firesuit = key == /obj/item/clothing/suit/fire
	holder.balloon_alert_visible("[is_firesuit ? "added" : "connected"] [used_item.name]")
	var/icon_to_use = is_firesuit ? 'icons/obj/mecha/parts/ripley.dmi' : used_item.icon
	var/state_to_use = "[is_firesuit ? "firesuit" : used_item.icon_state]+o"
	holder.add_overlay(image(icon_to_use, state_to_use))
	user.drop_item()
	qdel(used_item)
	return TRUE

// Firefighter
/datum/component/construction/mecha/firefighter
	result = /obj/mecha/working/ripley/firefighter
	steps = list(
		// 9
		list(
			"desc" = MECHA_DESC_PERIPHERAL_MODULE_SECURED,
			"key" = /obj/item/stack/sheet/plasteel,
			"amount" = 5,
			"message" = "installed internal armour layer",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened peripherals control module"
		),
		// 10
		list(
			"desc" = MECHA_DESC_INTERNAL_ARMOUR_INSTALLED,
			"key" = /decl/tool/wrench,
			"message" = "wrenched internal armour layer",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed internal armour layer",
		),
		// 11
		list(
			"desc" = MECHA_DESC_INTERNAL_ARMOUR_WRENCHED,
			"key" = /decl/tool/welder,
			"message" = "welded internal armour layer",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened internal armour layer"
		),
		// 12
		list(
			"desc" = MECHA_DESC_INTERNAL_ARMOUR_WELDED,
			"key" = /obj/item/stack/sheet/plasteel,
			"amount" = 5,
			"message" = "installed external armour layer",
			"back_key" = /decl/tool/welder,
			"back_message" = "cut away internal armour layer"
		),
		// 13
		list(
			"desc" = "The external armour layer is partially installed.",
			"key" = /obj/item/stack/sheet/plasteel,
			"amount" = 5,
			"message" = "reinforced external armour layer",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed external armour layer"
		),
		// 14
		list(
			"desc" = "The external armour layer is fully installed.",
			"key" = /decl/tool/wrench,
			"message" = "wrenched external armour layer",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed external armour layer"
		),
		// 15
		list(
			"desc" = "The external reinforced armour layer is secured.",
			"key" = /decl/tool/welder,
			"message" = "welded external armour layer",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened external armour layer"
		)
	)

	base_icon_state = "fireripley"

	central_circuit = /obj/item/circuitboard/mecha/ripley/main
	peripherals_circuit = /obj/item/circuitboard/mecha/ripley/peripherals

/datum/component/construction/mecha/firefighter/spawn_result()
	. = ..()
	feedback_inc("mecha_firefighter_created", 1)