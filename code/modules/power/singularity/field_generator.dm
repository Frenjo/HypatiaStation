//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:33


/*
field_generator power level display
   The icon used for the field_generator need to have 'num_power_levels' number of icon states
   named 'Field_Gen +p[num]' where 'num' ranges from 1 to 'num_power_levels'

   The power level is displayed using overlays. The current displayed power level is stored in 'powerlevel'.
   The overlay in use and the powerlevel variable must be kept in sync.  A powerlevel equal to 0 means that
   no power level overlay is currently in the overlays list.
   -Aygar
*/

#define FIELD_GENERATOR_MAX_POWER 250

/obj/machinery/field_generator
	name = "field generator"
	desc = "A large thermal battery that projects a high amount of energy when powered."
	icon = 'icons/obj/machines/field_generator.dmi'
	icon_state = "Field_Gen"
	anchored = FALSE
	density = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/field_generator

	power_state = USE_POWER_OFF

	var/const/num_power_levels = 6	// Total number of power level icon has
	var/Varedit_start = 0
	var/Varpower = 0
	var/active = 0
	var/power = 20  // Current amount of power
	var/state = 0
	var/warming_up = 0
	var/list/obj/machinery/containment_field/fields
	var/list/obj/machinery/field_generator/connected_gens
	var/clean_up = 0

/obj/machinery/field_generator/New()
	..()
	fields = list()
	connected_gens = list()
	return

/obj/machinery/field_generator/Destroy()
	cleanup()
	return ..()

/obj/machinery/field_generator/can_dismantle(mob/user)
	if(state != 0)
		to_chat(user, SPAN_WARNING("\The [src] needs to be unfastened from the floor first."))
		return FALSE
	return ..()

/obj/machinery/field_generator/update_icon()
	cut_overlays()
	if(!active)
		if(warming_up)
			add_overlay("+a[warming_up]")
	if(length(fields))
		add_overlay("+on")
	// Power level indicator
	// Scale % power to % num_power_levels and truncate value
	var/level = round(num_power_levels * power / FIELD_GENERATOR_MAX_POWER)
	// Clamp between 0 and num_power_levels for out of range power values
	level = clamp(level, 0, num_power_levels)
	if(level)
		add_overlay("+p[level]")

	return

/obj/machinery/field_generator/process()
	if(Varedit_start == 1)
		if(active == 0)
			active = 1
			state = 2
			power = FIELD_GENERATOR_MAX_POWER
			anchored = TRUE
			warming_up = 3
			start_fields()
			update_icon()
		Varedit_start = 0

	if(src.active == 2)
		calc_power()
		update_icon()
	return

/obj/machinery/field_generator/attack_hand(mob/user)
	if(state == 2)
		if(in_range(src, user))//Need to actually touch the thing to turn it on
			if(src.active >= 1)
				to_chat(user, "You are unable to turn off the [src.name] once it is online.")
				return TRUE
			else
				user.visible_message(
					"[user.name] turns on the [src.name].",
					"You turn on the [src.name].",
					"You hear heavy droning."
				)
				turn_on()
				investigate_log("<font color='green'>activated</font> by [user.key].","singulo")

				src.add_fingerprint(user)
	else
		to_chat(user, "\The [src] needs to be firmly secured to the floor first.")
		return

/obj/machinery/field_generator/attack_tool(obj/item/tool, mob/user)
	if(active && (iswrench(tool) || iswelder(tool)))
		to_chat(user, "\The [src] needs to be off.")
		return TRUE

	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		switch(state)
			if(0)
				if(wrench.do_job(
					tool, user, src,
					message = "You secure the external reinforcing bolts to the floor.",
					others_message = "[user.name] secures [src.name] to the floor.",
					heard_message = "You hear a ratchet.",
					volume = 75
				))
					anchored = TRUE
					state = 1
			if(1)
				if(wrench.do_job(
					tool, user, src,
					message = "You undo the external reinforcing bolts.",
					others_message = "[user.name] unsecures [src.name] reinforcing bolts from the floor.",
					heard_message = "You hear a ratchet.",
					volume = 75
				))
					anchored = FALSE
					state = 0
			if(2)
				to_chat(user, SPAN_WARNING("The [src.name] needs to be unwelded from the floor."))
		return TRUE

	if(iswelder(tool))
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		switch(state)
			if(0)
				to_chat(user, SPAN_WARNING("The [src.name] needs to be wrenched to the floor."))
			if(1)
				if(welder.do_job(
					tool, user, src, 2 SECONDS,
					message = "You start to weld \the [src] to the floor.",
					others_message = "[user.name] starts to weld the [src.name] to the floor.",
					heard_message = SPAN_WARNING("You hear welding.")
				) && state == 1)
					state = 2
					to_chat(user, "You weld the field generator to the floor.")
			if(2)
				if(welder.do_job(
					tool, user, src, 2 SECONDS,
					message = "You start to cut \the [src] free from the floor.",
					others_message = "[user.name] starts to cut the [src.name] free from the floor.",
					heard_message = SPAN_WARNING("You hear welding.")
				) && state == 2 && !active)
					state = 1
					to_chat(user, "You cut \the [src] free from the floor.")
		return TRUE

	return ..()

/obj/machinery/field_generator/attack_by(obj/item/I, mob/user)
	if(active)
		to_chat(user, "\The [src] needs to be off.")
		return TRUE

	return ..()

/obj/machinery/field_generator/emp_act()
	return FALSE

/obj/machinery/field_generator/blob_act()
	if(active)
		return FALSE
	else
		..()

/obj/machinery/containment_field/meteorhit()
	return FALSE

/obj/machinery/field_generator/bullet_act(obj/projectile/Proj)
	if(Proj.flag != "bullet")
		power += Proj.damage
		update_icon()
	return 0

/obj/machinery/field_generator/proc/turn_off()
	active = 0
	spawn(1)
		src.cleanup()
	update_icon()

/obj/machinery/field_generator/proc/turn_on()
	active = 1
	warming_up = 1
	spawn(1)
		while (warming_up<3 && active)
			sleep(50)
			warming_up++
			update_icon()
			if(warming_up >= 3)
				start_fields()
	update_icon()

/obj/machinery/field_generator/proc/calc_power()
	if(Varpower)
		return TRUE

	update_icon()
	if(src.power > FIELD_GENERATOR_MAX_POWER)
		src.power = FIELD_GENERATOR_MAX_POWER

	var/power_draw = 2
	for(var/obj/machinery/containment_field/F in fields)
		if(isnull(F))
			continue
		power_draw++
	if(draw_power(round(power_draw / 2, 1)))
		return TRUE
	else
		visible_message(SPAN_WARNING("The [name] shuts down!"))
		turn_off()
		investigate_log("ran out of power and <font color='red'>deactivated</font>", "singulo")
		src.power = 0
		return FALSE

//This could likely be better, it tends to start loopin if you have a complex generator loop setup.  Still works well enough to run the engine fields will likely recode the field gens and fields sometime -Mport
/obj/machinery/field_generator/proc/draw_power(draw = 0, failsafe = 0, obj/machinery/field_generator/G = null, obj/machinery/field_generator/last = null)
	if(Varpower)
		return 1
	if(G && G == src || failsafe >= 8)//Loopin, set fail
		return 0
	else
		failsafe++
	if(src.power >= draw)//We have enough power
		src.power -= draw
		return 1
	else//Need more power
		draw -= src.power
		src.power = 0
		for(var/obj/machinery/field_generator/FG in connected_gens)
			if(isnull(FG))
				continue
			if(FG == last)//We just asked you
				continue
			if(G)//Another gen is askin for power and we dont have it
				if(FG.draw_power(draw, failsafe, G, src))//Can you take the load
					return 1
				else
					return 0
			else//We are askin another for power
				if(FG.draw_power(draw, failsafe, src, src))
					return 1
				else
					return 0

/obj/machinery/field_generator/proc/start_fields()
	if(!src.state == 2 || !anchored)
		turn_off()
		return
	spawn(1)
		setup_field(1)
	spawn(2)
		setup_field(2)
	spawn(3)
		setup_field(4)
	spawn(4)
		setup_field(8)
	src.active = 2

/obj/machinery/field_generator/proc/setup_field(NSEW)
	var/turf/T = src.loc
	var/obj/machinery/field_generator/G
	var/steps = 0
	if(!NSEW)//Make sure its ran right
		return
	for(var/dist in 0 to 9) // checks out to 8 tiles away for another generator
		T = get_step(T, NSEW)
		if(T.density)//We cant shoot a field though this
			return FALSE
		for(var/atom/A in T.contents)
			if(ismob(A))
				continue
			if(!istype(A, /obj/machinery/field_generator))
				if((istype(A, /obj/machinery/door) || istype(A, /obj/machinery/singularity_generator)) && A.density)
					return FALSE
		steps += 1
		G = locate(/obj/machinery/field_generator) in T
		if(isnotnull(G))
			steps -= 1
			if(!G.active)
				return FALSE
			break
	if(isnull(G))
		return
	T = src.loc
	for(var/dist = 0, dist < steps, dist += 1) // creates each field tile
		var/field_dir = get_dir(T,get_step(G.loc, NSEW))
		T = get_step(T, NSEW)
		if(!locate(/obj/machinery/containment_field) in T)
			var/obj/machinery/containment_field/CF = new/obj/machinery/containment_field()
			CF.set_master(src, G)
			fields += CF
			G.fields += CF
			CF.forceMove(T)
			CF.set_dir(field_dir)
	var/listcheck = 0
	for(var/obj/machinery/field_generator/FG in connected_gens)
		if(isnull(FG))
			continue
		if(FG == G)
			listcheck = 1
			break
	if(!listcheck)
		connected_gens.Add(G)
	listcheck = 0
	for(var/obj/machinery/field_generator/FG2 in G.connected_gens)
		if(isnull(FG2))
			continue
		if(FG2 == src)
			listcheck = 1
			break
	if(!listcheck)
		G.connected_gens.Add(src)

/obj/machinery/field_generator/proc/cleanup()
	clean_up = 1
	for (var/obj/machinery/containment_field/F in fields)
		if(isnull(F))
			continue
		qdel(F)
	fields = list()
	for(var/obj/machinery/field_generator/FG in connected_gens)
		if(isnull(FG))
			continue
		FG.connected_gens.Remove(src)
		if(!FG.clean_up)//Makes the other gens clean up as well
			FG.cleanup()
		connected_gens.Remove(FG)
	connected_gens = list()
	clean_up = 0
	update_icon()

	//This is here to help fight the "hurr durr, release singulo cos nobody will notice before the
	//singulo eats the evidence". It's not fool-proof but better than nothing.
	//I want to avoid using global variables.
	spawn(1)
		var/temp = 1 //stops spam
		for(var/obj/singularity/O in global.PCobj.processing_list)
			if(O.last_warning && temp)
				if((world.time - O.last_warning) > 50) //to stop message-spam
					temp = 0
					message_admins("A singulo exists and a containment field has failed.", 1)
					investigate_log("has <font color='red'>failed</font> whilst a singulo exists.", "singulo")
			O.last_warning = world.time

#undef FIELD_GENERATOR_MAX_POWER