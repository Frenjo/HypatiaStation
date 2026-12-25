/obj/machinery/computer
	name = "computer"
	icon = 'icons/obj/machines/computer.dmi'
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_CAN_DISMANTLE // This only does anything if it has a board_path.
	dismantling_type = /datum/component/construction/machinery/dismantling/computer

	power_usage = alist(
		USE_POWER_IDLE = 300,
		USE_POWER_ACTIVE = 300
	)

	var/processing = 0

	var/light_range_on = 3
	var/light_power_on = 1

/obj/machinery/computer/initialise()
	. = ..()
	power_change()

/obj/machinery/computer/meteorhit(obj/O)
	for(var/x in verbs)
		verbs.Remove(x)
	set_broken()
	make_smoke(5, FALSE, src)

/obj/machinery/computer/emp_act(severity)
	if(prob(20 / severity))
		set_broken()
	..()

/obj/machinery/computer/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(25))
				qdel(src)
				return
			if(prob(50))
				for(var/x in verbs)
					verbs -= x
				set_broken()
		if(EX_ACT_LIGHT)
			if(prob(25))
				for(var/x in verbs)
					verbs -= x
				set_broken()
		else

/obj/machinery/computer/bullet_act(obj/projectile/bullet)
	if(prob(bullet.damage))
		if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
			set_broken()
	return ..()

/obj/machinery/computer/blob_act()
	if (prob(75))
		for(var/x in verbs)
			verbs -= x
		set_broken()
		density = FALSE

/obj/machinery/computer/update_icon()
	..()
	icon_state = initial(icon_state)
	// Broken
	if(stat & BROKEN)
		icon_state += "b"

	// Powered
	else if(stat & NOPOWER)
		icon_state = initial(icon_state)
		icon_state += "0"

/obj/machinery/computer/power_change()
	. = ..()
	update_icon()
	if(stat & NOPOWER)
		set_light(0)
	else
		set_light(light_range_on, light_power_on)

/obj/machinery/computer/proc/set_broken()
	stat |= BROKEN
	update_icon()

/obj/machinery/computer/attack_by(obj/item/I, mob/user)
	. = attack_hand(user)
	if(!.)
		. = ..()