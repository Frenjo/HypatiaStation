// Opens the blast doors, fires the mass driver, then closes the doors again.
/obj/machinery/button/mass_driver
	name = "mass driver button"
	desc = "A remote control switch for a mass driver."

	press_time = 7 SECONDS

/obj/machinery/button/mass_driver/press(mob/user)
	FOR_MACHINES_TYPED(pod_door, /obj/machinery/door/poddoor)
		if(pod_door.id == id)
			spawn(0)
				pod_door.open()

	spawn(2 SECONDS)
		FOR_MACHINES_TYPED(driver, /obj/machinery/mass_driver)
			if(driver.id == id)
				driver.drive()

/obj/machinery/button/mass_driver/release()
	. = ..()
	FOR_MACHINES_TYPED(pod_door, /obj/machinery/door/poddoor)
		if(pod_door.id == id)
			spawn(0)
				pod_door.close()