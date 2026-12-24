/*
 * Ears
 *
 * Headsets, earmuffs and tiny objects.
 */
/obj/item/clothing/ears
	name = "ears"
	w_class = WEIGHT_CLASS_TINY
	throwforce = 2
	slot_flags = SLOT_EARS

/obj/item/clothing/ears/attack_hand(mob/user)
	if(isnull(user))
		return

	if(loc != user || !ishuman(user))
		return ..()

	var/mob/living/carbon/human/H = user
	if(H.l_ear != src && H.r_ear != src)
		return ..()

	// If this is only the stand-in for the other ear then the real thing gets taken off instead.
	var/obj/item/clothing/ears/worn = src
	if(istype(src, /obj/item/clothing/ears/offear))
		worn = H.l_ear == src ? H.r_ear : H.l_ear
	if(!worn.can_remove)
		return

	user.drop_from_inventory(worn)
	user.put_in_hands(worn)
	worn.add_fingerprint(user)

/obj/item/clothing/ears/offear
	name = "other ear"
	w_class = WEIGHT_CLASS_HUGE
	icon = 'icons/hud/screen1_Midnight.dmi'
	icon_state = "block"
	slot_flags = SLOT_EARS | SLOT_TWOEARS

	var/destroying = FALSE

/obj/item/clothing/ears/offear/New(obj/O)
	. = ..()
	name = O.name
	desc = O.desc
	icon = O.icon
	icon_state = O.icon_state
	dir = O.dir

/obj/item/clothing/ears/offear/Destroy()
	destroying = TRUE // Stops us calling qdel(src) on dropped().
	return ..()

// This doesn't exist without the thing that it's standing in for.
/obj/item/clothing/ears/offear/dropped(mob/user)
	if(!destroying)
		qdel(src)

/obj/item/clothing/ears/earmuffs
	name = "earmuffs"
	desc = "Protects your hearing from loud noises, and quiet ones as well."
	icon_state = "earmuffs"
	item_state = "earmuffs"
	slot_flags = SLOT_EARS | SLOT_TWOEARS