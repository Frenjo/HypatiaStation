/*
 * Jetpack
 *
 * This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32
 */
/obj/item/tank/jetpack
	name = "jetpack (empty)"
	desc = "A tank of compressed gas for use as propulsion in zero-gravity areas. Use with caution."
	icon_state = "jetpack"
	item_state = "jetpack"
	w_class = WEIGHT_CLASS_BULKY
	distribute_pressure = ONE_ATMOSPHERE * O2STANDARD
	item_action_types = list(
		/datum/action/item_action/jetpack,
		/datum/action/item_action/jetpack_stabilisation,
		/datum/action/item_action/tank_valve
	)

	alert_gas_amount = 10

	var/datum/effect/system/ion_trail_follow/ion_trail
	var/on = FALSE
	var/stabilization_on = 0
	var/volume_rate = 500				//Needed for borg jetpack transfer

/obj/item/tank/jetpack/New()
	. = ..()
	ion_trail = new /datum/effect/system/ion_trail_follow()
	ion_trail.set_up(src)

/obj/item/tank/jetpack/ui_action_click(mob/living/user)
	toggle()

/obj/item/tank/jetpack/verb/toggle_rockets()
	set category = null
	set name = "Toggle Jetpack Stabilization"

	stabilization_on = !stabilization_on
	to_chat(usr, "You toggle the stabilization [stabilization_on ? "on" : "off"].")
	update_item_actions()

/obj/item/tank/jetpack/verb/toggle()
	set category = null
	set name = "Toggle Jetpack"

	on = !on
	if(on)
		icon_state = "[icon_state]-on"
//		item_state = "[item_state]-on"
		ion_trail.start()
	else
		icon_state = initial(icon_state)
//		item_state = initial(item_state)
		ion_trail.stop()
	update_item_actions()

	// The jetpack also looks different on the back of whoever's wearing it.
	var/mob/living/wearer = loc
	if(istype(wearer) && wearer.back == src)
		wearer.update_inv_back()

/obj/item/tank/jetpack/proc/allow_thrust(num, mob/living/user)
	if(!on)
		return FALSE
	if(num < 0.005 || air_contents.total_moles < num)
		ion_trail.stop()
		return FALSE

	var/datum/gas_mixture/G = air_contents.remove(num)

	if(G.total_moles >= 0.005)
		return TRUE

	qdel(G)

/*
 * Thrust Action
 */
/datum/action/item_action/jetpack/is_active()
	var/obj/item/tank/jetpack/jetpack = target
	return jetpack.on

/*
 * Stabilisation Action
 */
/datum/action/item_action/jetpack_stabilisation
	name = "Toggle Jetpack Stabilization"
	button_symbol = "stabilisation"

/datum/action/item_action/jetpack_stabilisation/is_active()
	var/obj/item/tank/jetpack/jetpack = target
	return jetpack.stabilization_on

/datum/action/item_action/jetpack_stabilisation/use_item(obj/item/tank/jetpack/item)
	item.toggle_rockets()