// damage and destruction acts
/obj/machinery/power/apc/emp_act(severity)
	if(cell)
		cell.emp_act(severity)
	if(occupant)
		occupant.emp_act(severity)
	lighting = POWERCHAN_OFF
	equipment = POWERCHAN_OFF
	environ = POWERCHAN_OFF
	spawn(600)
		equipment = POWERCHAN_ON_AUTO
		environ = POWERCHAN_ON_AUTO
	..()

/obj/machinery/power/apc/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			if(cell)
				cell.ex_act(EX_ACT_DEVASTATING) // more lags woohoo
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				set_broken()
				if(cell && prob(50))
					cell.ex_act(EX_ACT_HEAVY)
		if(EX_ACT_LIGHT)
			if(prob(25))
				set_broken()
				if(cell && prob(25))
					cell.ex_act(EX_ACT_LIGHT)
	return

/obj/machinery/power/apc/blob_act()
	if(prob(75))
		set_broken()
		if(cell && prob(5))
			cell.blob_act()

/obj/machinery/power/apc/proc/ion_act()
	//intended to be exactly the same as an AI malf attack
	if(!src.malfhack && isstationlevel(src.z))
		if(prob(3))
			src.locked = 1
			if(src.cell.charge > 0)
				//to_world("\red blew APC in [src.loc.loc]")
				src.cell.charge = 0
				cell.corrupt()
				src.malfhack = 1
				update_icon()
				make_smoke(3, FALSE, loc, src)
				make_sparks(3, TRUE, src)
				visible_message(
					SPAN_DANGER("The [src.name] suddenly lets out a blast of smoke and some sparks!"),
					SPAN_DANGER("You hear sizzling electronics.")
				)