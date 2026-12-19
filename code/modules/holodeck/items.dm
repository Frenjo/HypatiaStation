// Contains: Holographic Items
// Boxing Gloves
/obj/item/clothing/gloves/boxing/holo
	name = "boxing gloves"
	desc = "Because you really needed another excuse to punch your crewmates."
	icon_state = "boxing"
	item_state = "boxing"

// Base
/obj/item/holo
	damtype = HALLOSS

// Energy Sword
/obj/item/holo/esword
	desc = "May the force be within you. Sorta."
	icon = 'icons/obj/weapons/weapons.dmi'
	icon_state = "sword0"
	force = 3.0
	throw_speed = 1
	throw_range = 5
	throwforce = 0
	w_class = WEIGHT_CLASS_SMALL
	item_flags = ITEM_FLAG_NO_SHIELD

// The holodeck makes these by copying others, which doesn't call initialise() or copy components, so this uses New() instead.
/obj/item/holo/esword/New()
	. = ..()
	item_color = pick("red", "blue", "green", "purple")
	add_component(/datum/component/extendable_weapon, 30, WEIGHT_CLASS_BULKY, 'sound/weapons/melee/saberon.ogg', 'sound/weapons/melee/saberoff.ogg')

/obj/item/holo/esword/update_icon()
	icon_state = is_extended() ? "sword[item_color]" : "sword0"

/obj/item/holo/esword/attack_self(mob/living/user)
	if(toggle_extended(user))
		to_chat(user, SPAN_INFO("[src] is now active."))
	else
		to_chat(user, SPAN_INFO("[src] can now be concealed."))

/obj/item/holo/esword/IsShield()
	return is_extended()

/obj/item/holo/esword/green/New()
	. = ..()
	item_color = "green"

/obj/item/holo/esword/red/New()
	. = ..()
	item_color = "red"