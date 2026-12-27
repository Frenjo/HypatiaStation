/* Two-handed Weapons
 * Contains:
 * 		Twohanded
 *		Fireaxe
 *		Double-Bladed Energy Swords
 */

/*##################################################################
##################### TWO HANDED WEAPONS BE HERE~ -Agouri :3 ########
####################################################################*/

//Rewrote TwoHanded weapons stuff and put it all here. Just copypasta fireaxe to make new ones ~Carn
//This rewrite means we don't have two variables for EVERY item which are used only by a few weapons.
//It also tidies stuff up elsewhere.

/*
 * Twohanded
 */
// The subtypes of this add their own /datum/component/two_handed.
/obj/item/twohanded/mob_can_equip(mob/M, slot)
	GET_COMPONENT(grip, /datum/component/two_handed)
	if(isnotnull(grip) && !grip.can_equip(M)) // Wielded items can't be equipped.
		return FALSE
	return ..()

/obj/item/twohanded/pickup(mob/user)
	GET_COMPONENT(grip, /datum/component/two_handed)
	grip?.unwield()
	return ..()

/obj/item/twohanded/dropped(mob/user)
	GET_COMPONENT(grip, /datum/component/two_handed)
	grip?.unwield()
	return ..()

/obj/item/twohanded/attack_self(mob/user)
	GET_COMPONENT(grip, /datum/component/two_handed)
	grip?.toggle(user)

/*
 * Fireaxe
 */
/obj/item/twohanded/fireaxe  // DEM AXES MAN, marker -Agouri
	name = "fire axe"
	desc = "Truly, the weapon of a madman. Who would think to fight fire with an axe?"
	icon = 'icons/obj/weapons/weapons.dmi'
	icon_state = "fireaxe0"
	force = 5
	sharp = 1
	edge = 1
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = SLOT_BACK
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut")
	tool_types = alist(/decl/tool/axe = 1)

/obj/item/twohanded/fireaxe/initialise()
	. = ..()
	add_component(/datum/component/two_handed, 10, 40)

/obj/item/twohanded/fireaxe/update_icon()  //Currently only here to fuck with the on-mob icons.
	icon_state = "fireaxe[is_wielded()]"

/obj/item/twohanded/fireaxe/afterattack(atom/A, mob/user, proximity)
	if(!proximity)
		return
	..()
	if(A && is_wielded() && (istype(A, /obj/structure/window) || istype(A, /obj/structure/grille))) //destroys windows and grilles in one hit
		if(istype(A, /obj/structure/window)) //should just make a window.Break() proc but couldn't bother with it
			var/obj/structure/window/W = A

			new /obj/item/shard(W.loc)
			if(W.reinf)
				new /obj/item/stack/rods(W.loc)

			if(W.dir == SOUTHWEST)
				new /obj/item/shard(W.loc)
				if(W.reinf)
					new /obj/item/stack/rods(W.loc)
		qdel(A)


/*
 * Double-Bladed Energy Swords - Cheridan
 */
/obj/item/twohanded/dualsaber
	name = "double-bladed energy sword"
	desc = "Handle with care."
	icon = 'icons/obj/weapons/weapons.dmi'
	icon_state = "dualsaber0"
	force = 3
	throwforce = 5.0
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	item_flags = ITEM_FLAG_NO_SHIELD
	origin_tech = alist(/decl/tech/magnets = 3, /decl/tech/syndicate = 4)
	attack_verb = list("attacked", "slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	sharp = 1
	edge = 1
	hostile_use = TRUE

/obj/item/twohanded/dualsaber/initialise()
	. = ..()
	add_component(/datum/component/two_handed, 3, 30, 'sound/weapons/melee/saberon.ogg', 'sound/weapons/melee/saberoff.ogg')

/obj/item/twohanded/dualsaber/update_icon()
	icon_state = "dualsaber[is_wielded()]"

/obj/item/twohanded/dualsaber/attack(mob/target, mob/living/user)
	..()
	if(is_wielded() && user.fumbles(40))
		to_chat(user, SPAN_WARNING("You twirl around a bit before losing your balance and impaling yourself on the [src]."))
		user.take_organ_damage(20, 25)
		return
	if(is_wielded() && prob(50))
		spawn(0)
			for(var/i in list(1, 2, 4, 8, 4, 2, 1, 2, 4, 8, 4, 2))
				user.set_dir(i)
				sleep(1)

/obj/item/twohanded/dualsaber/IsShield()
	return is_wielded()