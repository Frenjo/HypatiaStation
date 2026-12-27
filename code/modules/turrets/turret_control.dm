/*
 * Turret Control Panel
 *
 * Switches every AI turret in its area on or off, and between stun and lethal.
 */
/obj/machinery/turretid
	name = "turret deactivation control"
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "motion3"
	anchored = TRUE
	density = FALSE
	var/enabled = 1
	var/lethal = 0
	var/locked = 1
	var/control_area //can be area name, path or nothing.
	var/ailock = 0 // AI cannot use this
	req_access = list(ACCESS_AI_UPLOAD)

/obj/machinery/turretid/New()
	..()
	if(!control_area)
		var/area/CA = GET_AREA(src)
		//if(CA.master && CA.master != CA)
		//	control_area = CA.master
		//else
		//	control_area = CA
		control_area = CA
	else if(istext(control_area))
		for_no_type_check(var/area/A, GLOBL.area_list)
			if(A.name && A.name == control_area)
				control_area = A
				break
	//don't have to check if control_area is path, since get_area_all_atoms can take path.
	return

/obj/machinery/turretid/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(stat & (BROKEN | NOPOWER))
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE

	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE
	to_chat(user, SPAN_WARNING("You short out the turret control's access analysis module."))
	emagged = TRUE
	locked = FALSE
	updateUsrDialog()
	return TRUE

/obj/machinery/turretid/attack_by(obj/item/I, mob/user)
	if(stat & BROKEN)
		return ..()
	if(issilicon(user))
		attack_hand(user)
		return TRUE

	if(get_dist(src, user) == 0) // Trying to unlock the interface.
		if(allowed(user))
			if(emagged)
				to_chat(user, SPAN_NOTICE("The turret control is unresponsive."))
				return TRUE

			locked = !locked
			to_chat(user, SPAN_NOTICE("You [locked ? "lock" : "unlock"] the panel."))
			if(locked)
				if(user.machine == src)
					user.unset_machine()
					CLOSE_BROWSER(user, "window=turretid")
			else
				if(user.machine == src)
					attack_hand(user)
		else
			FEEDBACK_ACCESS_DENIED(user)
		return TRUE

	return ..()

/obj/machinery/turretid/attack_ai(mob/user)
	if(!ailock)
		return attack_hand(user)
	else
		to_chat(user, SPAN_NOTICE("There seems to be a firewall preventing you from accessing this device."))

/obj/machinery/turretid/attack_hand(mob/user)
	if(get_dist(src, user) > 0)
		if(!issilicon(user))
			to_chat(user, SPAN_NOTICE("You are too far away."))
			user.unset_machine()
			CLOSE_BROWSER(user, "window=turretid")
			return

	user.set_machine(src)
	var/atom/loc = src.loc
	if(isturf(loc))
		loc = loc.loc
	if(!isarea(loc))
		to_chat(user, "Turret badly positioned - loc.loc is [loc].")
		return
	var/area/area = loc
	var/t = "<html><body><TT><B>Turret Control Panel</B> ([area.name])<HR>"

	if(src.locked && (!issilicon(user)))
		t += "<I>(Swipe ID card to unlock control panel.)</I><BR>"
	else
		t += "Turrets [src.enabled?"activated":"deactivated"] - <A href='byond://?src=\ref[src];toggleOn=1'>[src.enabled?"Disable":"Enable"]?</a><br>\n"
		t += "Currently set for [src.lethal?"lethal":"stun repeatedly"] - <A href='byond://?src=\ref[src];toggleLethal=1'>Change to [src.lethal?"Stun repeatedly":"Lethal"]?</a><br>\n"

	t += "</body></html>"
	SHOW_BROWSER(user, t, "window=turretid")
	onclose(user, "turretid")

/obj/machinery/turretid/Topic(href, href_list)
	..()
	if(src.locked)
		if(!issilicon(usr))
			to_chat(usr, "Control panel is locked!")
			return
	if(get_dist(src, usr) == 0 || issilicon(usr))
		if(href_list["toggleOn"])
			src.enabled = !src.enabled
			src.updateTurrets()
		else if(href_list["toggleLethal"])
			src.lethal = !src.lethal
			src.updateTurrets()
	src.attack_hand(usr)

/obj/machinery/turretid/proc/updateTurrets()
	if(control_area)
		for(var/obj/machinery/turret/ai/aTurret in get_area_all_atoms(control_area))
			aTurret.setState(enabled, lethal)
	src.update_icons()

/obj/machinery/turretid/proc/update_icons()
	if(src.enabled)
		if(src.lethal)
			icon_state = "motion1"
		else
			icon_state = "motion3"
	else
		icon_state = "motion0"
																				//CODE FIXED BUT REMOVED
//	if(control_area)															//USE: updates other controls in the area
//		for (var/obj/machinery/turretid/Turret_Control in GLOBL.machines)		//I'm not sure if this is what it was
//			if( Turret_Control.control_area != src.control_area )	continue	//supposed to do. Or whether the person
//			Turret_Control.icon_state = icon_state								//who coded it originally was just tired
//			Turret_Control.enabled = enabled									//or something. I don't see  any situation
//			Turret_Control.lethal = lethal										//in which this would be used on the current map.
																				//If he wants it back he can uncomment it