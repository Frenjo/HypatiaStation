// Controls airlocks or blast doors.
/obj/machinery/button/door
	name = "remote door-control"
	desc = "A remote control-switch for a door."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "doorctrl0"

	power_channel = ENVIRON

	active_icon_state = "doorctrl1"
	press_time = 1.5 SECONDS

	var/range = 10
	var/normaldoorcontrol = FALSE
	var/desiredstate = 0 // Zero is closed, 1 is open.
	var/specialfunctions = 1
	/*
	Bitflag, 	1= open
				2= idscan,
				4= bolts
				8= shock
				16= door safties

	*/

	var/exposedwires = FALSE
	var/wires = 3
	/*
	Bitflag,	1=checkID
				2=Network Access
	*/

/obj/machinery/button/door/update_icon()
	if(stat & NOPOWER)
		icon_state = "doorctrl-p"
	else
		..()

/obj/machinery/button/door/power_change()
	..()
	update_icon()

/obj/machinery/button/door/attack_ai(mob/user)
	if(!(wires & 2))
		to_chat(user, "Error, no route to host.")
		return
	return ..()

/obj/machinery/button/door/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE
	req_access = list()
	req_one_access = list()
	playsound(src, "sparks", 100, 1)
	emagged = TRUE
	return TRUE

/obj/machinery/button/door/attack_by(obj/item/I, mob/user)
	/* For later implementation
	if(isscrewdriver(W))
	{
		if(wiresexposed)
			icon_state = "doorctrl0"
			wiresexposed = 0

		else
			icon_state = "doorctrl-open"
			wiresexposed = 1

		return
	}
	*/
	return ..()

// These can be pressed again straight away.
/obj/machinery/button/door/can_press(mob/user)
	if((wires & 1) && !allowed(user))
		FEEDBACK_ACCESS_DENIED(user)
		flick("doorctrl-denied", src)
		return FALSE
	return TRUE

/obj/machinery/button/door/press(mob/user)
	if(normaldoorcontrol)
		for(var/obj/machinery/door/airlock/D in range(range))
			if(D.id_tag == id)
				if(specialfunctions & OPEN)
					if(D.density)
						spawn(0)
							D.open()
							return
					else
						spawn(0)
							D.close()
							return
				if(desiredstate == 1)
					if(specialfunctions & IDSCAN)
						D.aiDisabledIdScanner = TRUE
					if(specialfunctions & BOLTS)
						D.locked = TRUE
						D.update_icon()
					if(specialfunctions & SHOCK)
						D.secondsElectrified = -1
					if(specialfunctions & SAFE)
						D.safe = FALSE
				else
					if(specialfunctions & IDSCAN)
						D.aiDisabledIdScanner = FALSE
					if(specialfunctions & BOLTS)
						if(D.can_raise_bolts())
							D.locked = FALSE
							D.update_icon()
					if(specialfunctions & SHOCK)
						D.secondsElectrified = 0
					if(specialfunctions & SAFE)
						D.safe = TRUE

	else
		FOR_MACHINES_TYPED(pod_door, /obj/machinery/door/poddoor)
			if(pod_door.id == id)
				if(pod_door.density)
					spawn(0)
						pod_door.open()
						return
				else
					spawn(0)
						pod_door.close()
						return

	desiredstate = !desiredstate