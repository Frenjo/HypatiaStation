/obj/item/belt
	name = "belt"
	desc = "Can hold various things."
	icon = 'icons/obj/items/clothing/belts.dmi'
	icon_state = "utilitybelt"
	item_state = "utility"
	slot_flags = SLOT_BELT
	attack_verb = list("whipped", "lashed", "disciplined")

	storage_type = /datum/storage

/obj/item/belt/utility
	name = "tool-belt" //Carn: utility belt is nicer, but it bamboozles the text parsing.
	desc = "Can hold various tools."
	icon_state = "utilitybelt"
	item_state = "utility"
	storage_type = /datum/storage/belt/utility

/obj/item/belt/utility/full
	starts_with = list(
		/obj/item/crowbar,
		/obj/item/screwdriver,
		/obj/item/welding_torch,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/multitool
	)

/obj/item/belt/utility/full/New()
	. = ..()
	new /obj/item/stack/cable_coil(src, 30, pick("red", "yellow", "orange"))

/obj/item/belt/utility/atmostech
	starts_with = list(
		/obj/item/crowbar,
		/obj/item/screwdriver,
		/obj/item/welding_torch,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/t_scanner,
		/obj/item/gas_analyser
	)

/obj/item/belt/medical
	name = "medical belt"
	desc = "Can hold various medical equipment."
	icon_state = "medicalbelt"
	item_state = "medical"
	storage_type = /datum/storage/belt/medical

/obj/item/belt/security
	name = "security belt"
	desc = "Can hold security gear like handcuffs and flashes."
	icon_state = "securitybelt"
	item_state = "security"//Could likely use a better one.
	storage_type = /datum/storage/belt/security

/obj/item/belt/soulstone
	name = "soul stone belt"
	desc = "Designed for ease of access to the shards during a fight, as to not let a single enemy spirit slip away"
	icon_state = "soulstonebelt"
	item_state = "soulstonebelt"
	storage_type = /datum/storage/belt/soulstone

/obj/item/belt/soulstone/full
	starts_with = list(
		/obj/item/soulstone = 6
	)

/obj/item/belt/champion
	name = "championship belt"
	desc = "Proves to the world that you are the strongest!"
	icon_state = "championbelt"
	item_state = "champion"
	storage_type = /datum/storage/belt/champion

/obj/item/belt/inflatable
	name = "inflatable duck"
	desc = "No bother to sink or swim when you can just float!"
	icon_state = "inflatable"
	item_state = "inflatable"

/obj/item/belt/security/tactical
	name = "combat belt"
	desc = "Can hold security gear like handcuffs and flashes, with more pouches for more storage."
	icon_state = "swatbelt"
	item_state = "swatbelt"
	storage_type = /datum/storage/belt/security/tactical