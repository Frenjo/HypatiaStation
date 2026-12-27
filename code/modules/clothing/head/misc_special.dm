/*
 * Contents:
 *		Welding mask
 *		Cakehat
 *		Ushanka
 *		Pumpkin head
 *		Kitty ears
 *
 */

/*
 * Welding mask
 */
/obj/item/clothing/head/welding
	name = "welding helmet"
	desc = "A head-mounted face cover designed to protect the wearer completely from space-arc eye."
	icon_state = "welding"
	item_flags = ITEM_FLAG_COVERS_EYES | ITEM_FLAG_COVERS_MOUTH
	item_state = "welding"
	matter_amounts = /datum/design/autolathe/welding_helmet::materials

	armor = list(melee = 10, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 0, rad = 0)
	inv_flags = INV_FLAG_HIDE_MASK | INV_FLAG_HIDE_EARS | INV_FLAG_HIDE_EYES | INV_FLAG_HIDE_FACE
	item_action_types = list(/datum/action/item_action)
	siemens_coefficient = 0.9
	w_class = WEIGHT_CLASS_NORMAL

	var/up = 0

/obj/item/clothing/head/welding/attack_self(mob/user)
	if(user.is_free_to_act())
		if(up)
			up = !up
			SET_ITEM_FLAGS(src, (ITEM_FLAG_COVERS_EYES | ITEM_FLAG_COVERS_MOUTH))
			SET_INV_FLAGS(src, (INV_FLAG_HIDE_MASK | INV_FLAG_HIDE_EARS | INV_FLAG_HIDE_EYES | INV_FLAG_HIDE_FACE))
			icon_state = initial(icon_state)
			to_chat(user, "You flip the [src] down to protect your eyes.")
		else
			up = !up
			UNSET_ITEM_FLAGS(src, (ITEM_FLAG_COVERS_EYES | ITEM_FLAG_COVERS_MOUTH))
			UNSET_INV_FLAGS(src, (INV_FLAG_HIDE_MASK | INV_FLAG_HIDE_EARS | INV_FLAG_HIDE_EYES | INV_FLAG_HIDE_FACE))
			icon_state = "[initial(icon_state)]up"
			to_chat(user, "You push the [src] up out of your face.")
		user.update_inv_head()	//so our mob-overlays update

/*
 * Cakehat
 */
/obj/item/clothing/head/cakehat
	name = "cake-hat"
	desc = "It's tasty looking!"
	icon_state = "cake0"
	item_flags = ITEM_FLAG_COVERS_EYES
	var/onfire = 0
	var/status = 0
	var/fire_resist = T0C + 1300	//this is the max temp it can stand before you start to cook. although it might not burn away, you take damage
	var/processing = 0				//I dont think this is used anywhere.

/obj/item/clothing/head/cakehat/process()
	if(!onfire)
		return PROCESS_KILL

	var/turf/location = src.loc
	if(ishuman(location))
		var/mob/living/carbon/human/M = location
		if(M.l_hand == src || M.r_hand == src || M.head == src)
			location = M.loc

	if(isturf(location))
		location.hotspot_expose(700, 1)

/obj/item/clothing/head/cakehat/attack_self(mob/user)
	if(status > 1)
		return
	onfire = !onfire
	if(onfire)
		force = 3
		damtype = "fire"
		icon_state = "cake1"
		START_PROCESSING(PCobj, src)
	else
		force = null
		damtype = "brute"
		icon_state = "cake0"
	return

/*
 * Ushanka
 */
/obj/item/clothing/head/ushanka
	name = "ushanka"
	desc = "Perfect for winter in Siberia, da?"
	icon_state = "ushankadown"
	item_state = "ushankadown"
	inv_flags = INV_FLAG_HIDE_EARS

/obj/item/clothing/head/ushanka/attack_self(mob/user)
	if(icon_state == "ushankadown")
		icon_state = "ushankaup"
		item_state = "ushankaup"
		to_chat(user, "You raise the ear flaps on the ushanka.")
	else
		icon_state = "ushankadown"
		item_state = "ushankadown"
		to_chat(user, "You lower the ear flaps on the ushanka.")

/*
 * Pumpkin head
 */
/obj/item/clothing/head/pumpkinhead
	name = "carved pumpkin"
	desc = "A jack o' lantern! Believed to ward off evil spirits."
	icon_state = "hardhat0_pumpkin" //Could stand to be renamed
	item_state = "hardhat0_pumpkin"
	item_color = "pumpkin"
	item_flags = ITEM_FLAG_COVERS_EYES | ITEM_FLAG_COVERS_MOUTH
	inv_flags = INV_FLAG_HIDE_MASK | INV_FLAG_HIDE_EARS | INV_FLAG_HIDE_EYES | INV_FLAG_HIDE_FACE | INV_FLAG_BLOCK_HAIR
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/clothing/head/pumpkinhead/initialise()
	. = ..()
	add_component(/datum/component/toggleable_light, 2)

/obj/item/clothing/head/pumpkinhead/update_icon()
	GET_COMPONENT(toggle, /datum/component/toggleable_light)
	var/on = toggle?.is_on()
	icon_state = "hardhat[on]_[item_color]"
	item_state = "hardhat[on]_[item_color]"

/obj/item/clothing/head/pumpkinhead/attack_self(mob/user)
	GET_COMPONENT(toggle, /datum/component/toggleable_light)
	toggle?.toggle(user)

/*
 * Kitty ears
 */
/obj/item/clothing/head/kitty
	name = "kitty ears"
	desc = "A pair of kitty ears. Meow!"
	icon_state = "kitty"
	var/icon/mob
	var/icon/mob2
	siemens_coefficient = 1.5

/obj/item/clothing/head/kitty/equipped(mob/user, slot)
	. = ..()
	if(slot == SLOT_ID_HEAD)
		update_icon(user) // They match whatever colour hair somebody has.

/obj/item/clothing/head/kitty/update_icon(mob/living/carbon/human/user)
	if(!istype(user))
		return
	mob = new/icon("icon" = 'icons/mob/on_mob/head.dmi', "icon_state" = "kitty")
	mob2 = new/icon("icon" = 'icons/mob/on_mob/head.dmi', "icon_state" = "kitty2")
	mob.Blend(rgb(user.r_hair, user.g_hair, user.b_hair), ICON_ADD)
	mob2.Blend(rgb(user.r_hair, user.g_hair, user.b_hair), ICON_ADD)

	var/icon/earbit = new/icon("icon" = 'icons/mob/on_mob/head.dmi', "icon_state" = "kittyinner")
	var/icon/earbit2 = new/icon("icon" = 'icons/mob/on_mob/head.dmi', "icon_state" = "kittyinner2")
	mob.Blend(earbit, ICON_OVERLAY)
	mob2.Blend(earbit2, ICON_OVERLAY)