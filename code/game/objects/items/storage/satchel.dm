/*
 * Satchel Types
 */
/obj/item/satchel
	name = "leather satchel"
	desc = "It's a very fancy satchel made with fine leather."
	icon = 'icons/obj/storage/satchel.dmi'
	icon_state = "satchel"
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = SLOT_BACK
	storage_type = /datum/storage/backpack

/obj/item/satchel/withwallet
	starts_with = list(
		/obj/item/wallet/random
	)

/obj/item/satchel/norm
	name = "satchel"
	desc = "A trendy looking satchel."
	icon_state = "satchel-norm"

/obj/item/satchel/eng
	name = "industrial satchel"
	desc = "A tough satchel with extra pockets."
	icon_state = "satchel-eng"
	item_state = "engiepack"

/obj/item/satchel/med
	name = "medical satchel"
	desc = "A sterile satchel used in medical departments."
	icon_state = "satchel-med"
	item_state = "medicalpack"

/obj/item/satchel/vir
	name = "virology satchel"
	desc = "A sterile satchel in virology colours."
	icon_state = "satchel-vir"

/obj/item/satchel/chem
	name = "chemistry satchel"
	desc = "A sterile satchel in chemistry colours."
	icon_state = "satchel-chem"

/obj/item/satchel/gen
	name = "genetics satchel"
	desc = "A sterile satchel in genetics colours."
	icon_state = "satchel-gen"

/obj/item/satchel/tox
	name = "science satchel"
	desc = "Useful for holding research materials."
	icon_state = "satchel-tox"

/obj/item/satchel/sec
	name = "security satchel"
	desc = "A robust satchel for security related needs."
	icon_state = "satchel-sec"
	item_state = "securitypack"

/obj/item/satchel/hyd
	name = "hydroponics satchel"
	desc = "A green satchel for plant related work."
	icon_state = "satchel_hyd"

/obj/item/satchel/cap
	name = "captain's satchel"
	desc = "An exclusive satchel for NanoTrasen officers."
	icon_state = "satchel-cap"
	item_state = "captainpack"