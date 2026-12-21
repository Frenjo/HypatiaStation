/*
 * Backpack
 */
/obj/item/backpack
	name = "backpack"
	desc = "You wear this on your back and put items into it."
	icon = 'icons/obj/storage/backpack.dmi'
	icon_state = "backpack"
	item_state = "backpack"
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = SLOT_BACK	//ERROOOOO
	storage_type = /datum/storage/backpack

/obj/item/backpack/attack_by(obj/item/I, mob/user)
	if(isnotnull(storage?.use_sound))
		playsound(loc, storage.use_sound, 50, 1, -5)
	return ..()

/obj/item/backpack/equipped(mob/user, slot)
	if(slot == SLOT_ID_BACK && isnotnull(storage?.use_sound))
		playsound(loc, storage.use_sound, 50, 1, -5)
	..(user, slot)

/*
/obj/item/backpack/dropped(mob/user)
	if (loc == user && storage?.use_sound)
		playsound(loc, storage.use_sound, 50, 1, -5)
	..(user)
*/

/*
 * Backpack Types
 */
/obj/item/backpack/santabag
	name = "santa's gift bag"
	desc = "Space Santa uses this to deliver toys to all the nice children in space in Christmas! Wow, it's pretty big!"
	icon_state = "giftbag0"
	item_state = "giftbag"
	storage_type = /datum/storage/backpack/santa_bag

/obj/item/backpack/cultpack
	name = "trophy rack"
	desc = "It's useful for both carrying extra gear and proudly declaring your insanity."
	icon_state = "cultpack"

/obj/item/backpack/clown
	name = "Giggles von Honkerton"
	desc = "It's a backpack made by Honk! Co."
	icon_state = "clownpack"
	item_state = "clownpack"

/obj/item/backpack/medic
	name = "medical backpack"
	desc = "It's a backpack especially designed for use in a sterile environment."
	icon_state = "medicalpack"
	item_state = "medicalpack"

/obj/item/backpack/security
	name = "security backpack"
	desc = "It's a very robust backpack."
	icon_state = "securitypack"
	item_state = "securitypack"

/obj/item/backpack/captain
	name = "captain's backpack"
	desc = "It's a special backpack made exclusively for NanoTrasen officers."
	icon_state = "captainpack"
	item_state = "captainpack"

/obj/item/backpack/industrial
	name = "industrial backpack"
	desc = "It's a tough backpack for the daily grind of station life."
	icon_state = "engiepack"
	item_state = "engiepack"