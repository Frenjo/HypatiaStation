/*
 * Buttons
 *
 * Wall-mounted buttons which control something else from a distance, usually anything nearby with the same id.
 */
/obj/machinery/button
	name = "button"
	desc = "A remote control switch."
	icon = 'icons/obj/objects.dmi'
	icon_state = "launcherbtt"
	anchored = TRUE

	power_usage = alist(
		USE_POWER_IDLE = 2,
		USE_POWER_ACTIVE = 4
	)

	var/id = null
	var/active = FALSE // Whether this has just been pressed.
	var/active_icon_state = "launcheract"
	var/press_time = 5 SECONDS // How long this stays active for after it's been pressed.

/obj/machinery/button/update_icon()
	icon_state = active ? active_icon_state : initial(icon_state)

/obj/machinery/button/attack_ai(mob/user)
	return attack_hand(user)

// Buttons can be pressed with anything, apart from scanners.
/obj/machinery/button/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE
	if(istype(I, /obj/item/detective_scanner))
		return FALSE

	attack_hand(user)
	return TRUE

/obj/machinery/button/attack_hand(mob/user)
	add_fingerprint(user)
	if(stat & (NOPOWER | BROKEN))
		return
	if(!can_press(user))
		return

	use_power(5)
	active = TRUE
	update_icon()
	press(user)
	spawn(press_time)
		release()

// Returns TRUE if the user is able to press this right now, otherwise tells them why not.
/obj/machinery/button/proc/can_press(mob/user)
	if(active)
		return FALSE
	if(!allowed(user))
		FEEDBACK_ACCESS_DENIED(user)
		return FALSE
	return TRUE

// What this actually does.
/obj/machinery/button/proc/press(mob/user)
	return

// Called once press_time is up.
/obj/machinery/button/proc/release()
	active = FALSE
	update_icon()