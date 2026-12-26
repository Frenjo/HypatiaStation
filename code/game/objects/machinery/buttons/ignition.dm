// Sets off sparkers, and turns igniters on or off.
/obj/machinery/button/ignition
	name = "ignition switch"
	desc = "A remote control switch for a mounted igniter."

/obj/machinery/button/ignition/press(mob/user)
	FOR_MACHINES_TYPED(sparky, /obj/machinery/sparker)
		if(sparky.id == id)
			spawn(0)
				sparky.ignite()

	FOR_MACHINES_TYPED(ignis, /obj/machinery/igniter)
		if(ignis.id == id)
			use_power(50)
			ignis.on = !ignis.on
			ignis.update_icon()