// Sets off mounted flashers.
/obj/machinery/button/flasher
	name = "flasher button"
	desc = "A remote control switch for a mounted flasher."

/obj/machinery/button/flasher/press(mob/user)
	FOR_MACHINES_TYPED(flashy, /obj/machinery/flasher)
		if(flashy.id == id)
			spawn(0)
				flashy.flash()