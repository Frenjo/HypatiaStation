/**
 * Multitool -- A multitool is used for hacking electronic devices.
 * TO-DO -- Using it as a power measurement tool for cables etc. Nannek.
 *
 */
/obj/item/debugger
	icon = 'icons/obj/items/devices/hacktool.dmi'
	name = "debugger"
	desc = "Used to debug electronic equipment."
	icon_state = "hacktool-g"
	obj_flags = OBJ_FLAG_CONDUCT
	force = 5.0
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 5.0
	throw_range = 15
	throw_speed = 3
	desc = "You can use this on airlocks or APCs to try to hack them without cutting wires."
	matter_amounts = alist(/decl/material/plastic = 50, /decl/material/glass = 20)
	origin_tech = alist(/decl/tech/magnets = 1, /decl/tech/engineering = 1)

	var/obj/machinery/telecoms/buffer // simple machine buffer for device linkage

/obj/item/debugger/is_used_on(obj/O, mob/user)
	if(istype(O, /obj/machinery/power/apc))
		var/obj/machinery/power/apc/A = O
		if(A.emagged || A.malfhack)
			to_chat(user, SPAN_WARNING("There is a software error with the device."))
		else
			to_chat(user, SPAN_INFO("The device's software appears to be fine."))
		return TRUE
	if(istype(O, /obj/machinery/door))
		var/obj/machinery/door/D = O
		if(D.operating == -1)
			to_chat(user, SPAN_WARNING("There is a software error with the device."))
		else
			to_chat(user, SPAN_INFO("The device's software appears to be fine."))
		return TRUE
	else if(istype(O, /obj/machinery))
		var/obj/machinery/A = O
		if(A.emagged)
			to_chat(user, SPAN_WARNING("There is a software error with the device."))
		else
			to_chat(user, SPAN_INFO("The device's software appears to be fine."))
		return TRUE