/*
 * Turret Cover
 *
 * This is what a turret hides inside of. If the turret can be used through it, everything done to this gets passed on.
 */
/obj/machinery/turret_cover
	name = "pop-up turret cover"
	icon = 'icons/obj/turrets.dmi'
	icon_state = "turretCover"
	anchored = TRUE
	layer = 3.5
	density = FALSE

	var/obj/machinery/turret/host = null

/obj/machinery/turret_cover/Destroy()
	if(host?.cover == src)
		host.cover = null
	host = null
	return ..()

// Returns the turret inside if it can be used through this, or null if not.
/obj/machinery/turret_cover/proc/get_usable_turret()
	RETURN_TYPE(/obj/machinery/turret)

	return host?.usable_through_cover ? host : null

/obj/machinery/turret_cover/attack_hand(mob/user)
	var/obj/machinery/turret/turret = get_usable_turret()
	if(isnull(turret))
		return ..()
	add_fingerprint(user)
	return turret.attack_hand(user)

/obj/machinery/turret_cover/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	var/obj/machinery/turret/turret = get_usable_turret()
	return isnotnull(turret) ? turret.attack_emag(emag, user, uses) : ..()

/obj/machinery/turret_cover/attack_tool(obj/item/tool, mob/user)
	if(get_usable_turret()?.attack_tool(tool, user))
		return TRUE
	return ..()

/obj/machinery/turret_cover/attack_by(obj/item/I, mob/user)
	if(get_usable_turret()?.attack_by(I, user))
		return TRUE
	return ..()

/obj/machinery/turret_cover/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(.)
		get_usable_turret()?.take_weapon_damage(W)