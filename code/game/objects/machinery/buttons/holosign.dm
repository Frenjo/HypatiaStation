// Turns holosigns on or off.
/obj/machinery/button/holosign
	name = "holosign switch"
	desc = "A remote control switch for a holosign."
	icon = 'icons/obj/power.dmi'
	icon_state = "light0"

	press_time = 0

	var/on = FALSE

/obj/machinery/button/holosign/update_icon()
	icon_state = "light[on]"

/obj/machinery/button/holosign/press(mob/user)
	on = !on
	update_icon()

	FOR_MACHINES_SUBTYPED(sign, /obj/machinery/holosign)
		if(sign.id == id)
			spawn(0)
				sign.toggle()