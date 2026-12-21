/*
 * FIRE ALARM CIRCUIT
 * Just an object used in constructing fire alarms.
*/
/obj/item/firealarm_electronics
	name = "fire alarm electronics"
	icon = 'icons/obj/doors/door_assembly.dmi'
	icon_state = "door_electronics"
	desc = "A circuit. It has a label on it, it says \"Can handle heat levels up to 40 degrees celsius!\""
	w_class = WEIGHT_CLASS_SMALL
	matter_amounts = /datum/design/autolathe/fire_alarm_electronics::materials

/*
 * Fire Alarm
 */
/obj/machinery/fire_alarm
	name = "fire alarm"
	desc = "<i>\"Pull this in case of emergency\"</i>. Thus, keep pulling it forever."
	icon = 'icons/obj/machines/monitors.dmi'
	icon_state = "fire0"
	anchored = TRUE

	power_channel = ENVIRON
	power_usage = alist(
		USE_POWER_IDLE = 2,
		USE_POWER_ACTIVE = 6
	)

	var/detecting = 1.0
	var/working = 1.0
	var/time = 10.0
	var/timing = 0.0
	var/lockdownbyai = 0

	var/last_process = 0
	var/wiresexposed = 0
	var/buildstage = 2 // 2 = complete, 1 = no wires,  0 = circuit gone

/obj/machinery/fire_alarm/New(loc, dir, building)
	name = "fire alarm"
	. = ..()
	if(isnotnull(loc))
		forceMove(loc)

	if(isnotnull(dir))
		set_dir(dir)

	if(building)
		buildstage = 0
		wiresexposed = 1
		pixel_x = (dir & 3)? 0 : (dir == 4 ? -24 : 24)
		pixel_y = (dir & 3)? (dir ==1 ? -24 : 24) : 0

/obj/machinery/fire_alarm/initialise()
	. = ..()
	if(iscontactlevel(z))
		if(isnotnull(GLOBL.security_level))
			add_overlay(image('icons/obj/machines/monitors.dmi', "overlay_[GLOBL.security_level.name]"))
		else
			add_overlay(image('icons/obj/machines/monitors.dmi', "overlay_green"))
	update_icon()

/obj/machinery/fire_alarm/update_icon()
	if(wiresexposed)
		switch(buildstage)
			if(2)
				icon_state = "fire_b2"
			if(1)
				icon_state = "fire_b1"
			if(0)
				icon_state = "fire_b0"

		return

	if(stat & BROKEN)
		icon_state = "firex"
	else if(stat & NOPOWER)
		icon_state = "firep"
	else if(!detecting)
		icon_state = "fire1"
	else
		icon_state = "fire0"

/obj/machinery/fire_alarm/fire_act(datum/gas_mixture/air, temperature, volume)
	if(detecting)
		if(temperature > T0C + 200)
			alarm()			// added check of detector status here

/obj/machinery/fire_alarm/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/fire_alarm/bullet_act(BLAH)
	return alarm()

/obj/machinery/fire_alarm/emp_act(severity)
	if(prob(50 / severity))
		alarm()
	..()

/obj/machinery/fire_alarm/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool) && buildstage == 2)
		add_fingerprint(user)
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src))
			wiresexposed = !wiresexposed
			update_icon()
		return TRUE

	if(!wiresexposed)
		return ..()

	switch(buildstage)
		if(2)
			if(ismultitool(tool))
				add_fingerprint(user)
				var/decl/tool/multitool/multitool = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(multitool.do_job(
					tool, user, src,
					message = "You have [detecting ? "disconnected" : "reconnected"] [src]'s detecting unit.",
					others_message = SPAN_WARNING("[user] has [detecting ? "disconnected" : "reconnected"] [src]'s detecting unit!")
				))
					detecting = !detecting
				return TRUE

		if(1)
			if(iscable(tool))
				add_fingerprint(user)
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(tool, user, src, message = "You wire \the [src]!", amount = 5) && cable.use_up(tool, 5))
					buildstage = 2
					update_icon()
				return TRUE

			if(iscrowbar(tool))
				add_fingerprint(user)
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, 2 SECONDS, "You start prying out the circuit.") && buildstage == 1)
					to_chat(user, "You pry out the circuit!")
					new /obj/item/firealarm_electronics(user.loc)
					buildstage = 0
					update_icon()
				return TRUE

		if(0)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, message = "You remove the fire alarm assembly from the wall!"))
					new /obj/item/frame/firealarm(user.loc)
					qdel(src)
				return TRUE

	return ..()

/obj/machinery/fire_alarm/attack_by(obj/item/I, mob/user)
	add_fingerprint(user)

	if(!wiresexposed)
		alarm() // Touching it with anything else sets it off, but the item can still be used as normal.
		return ..()

	if(buildstage == 0 && istype(I, /obj/item/firealarm_electronics))
		to_chat(user, "You insert the circuit!")
		qdel(I)
		buildstage = 1
		update_icon()
		return TRUE

	return ..()

/obj/machinery/fire_alarm/process()
	if(stat & (NOPOWER|BROKEN))
		return

	if(timing)
		if(time > 0)
			time = time - ((world.timeofday - last_process)/10)
		else
			alarm()
			time = 0
			timing = 0
		updateDialog()
	last_process = world.timeofday

	if(locate(/obj/effect/fire) in loc)
		alarm()

/obj/machinery/fire_alarm/power_change()
	if(powered(ENVIRON))
		stat &= ~NOPOWER
		update_icon()
	else
		spawn(rand(0, 15))
			if(powered(ENVIRON)) // It could have come back by now.
				return
			stat |= NOPOWER
			update_icon()

/obj/machinery/fire_alarm/attack_hand(mob/user)
	if(user.stat || stat & (NOPOWER|BROKEN))
		return

	if(buildstage != 2)
		return

	user.set_machine(src)
	var/area/A = loc
	var/d1
	var/d2
	if(ishuman(user) || issilicon(user))
		A = A.loc
		if(A.fire_alarm)
			d1 = "<A href='byond://?src=\ref[src];reset=1'>Reset - Lockdown</A>"
		else
			d1 = "<A href='byond://?src=\ref[src];alarm=1'>Alarm - Lockdown</A>"
		if(timing)
			d2 = "<A href='byond://?src=\ref[src];time=0'>Stop Time Lock</A>"
		else
			d2 = "<A href='byond://?src=\ref[src];time=1'>Initiate Time Lock</A>"
		var/second = round(time) % 60
		var/minute = (round(time) - second) / 60
		var/dat = "<HTML><HEAD></HEAD><BODY><TT><B>Fire alarm</B> [d1]\n<HR>The current alert level is: [GLOBL.security_level.name]</b><br><br>\nTimer System: [d2]<BR>\nTime Left: [(minute ? "[minute]:" : null)][second] <A href='byond://?src=\ref[src];tp=-30'>-</A> <A href='byond://?src=\ref[src];tp=-1'>-</A> <A href='byond://?src=\ref[src];tp=1'>+</A> <A href='byond://?src=\ref[src];tp=30'>+</A>\n</TT></BODY></HTML>"
		SHOW_BROWSER(user, dat, "window=\ref[src]")
		onclose(user, "\ref[src]")
	else
		A = A.loc
		if(A.fire_alarm)
			d1 = "<A href='byond://?src=\ref[src];reset=1'>[stars("Reset - Lockdown")]</A>"
		else
			d1 = "<A href='byond://?src=\ref[src];alarm=1'>[stars("Alarm - Lockdown")]</A>"
		if(timing)
			d2 = "<A href='byond://?src=\ref[src];time=0'>[stars("Stop Time Lock")]</A>"
		else
			d2 = "<A href='byond://?src=\ref[src];time=1'>[stars("Initiate Time Lock")]</A>"
		var/second = round(time) % 60
		var/minute = (round(time) - second) / 60
		var/dat = "<HTML><HEAD></HEAD><BODY><TT><B>[stars("Fire alarm")]</B> [d1]\n<HR><b>The current alert level is: [stars(GLOBL.security_level.name)]</b><br><br>\nTimer System: [d2]<BR>\nTime Left: [(minute ? "[minute]:" : null)][second] <A href='byond://?src=\ref[src];tp=-30'>-</A> <A href='byond://?src=\ref[src];tp=-1'>-</A> <A href='byond://?src=\ref[src];tp=1'>+</A> <A href='byond://?src=\ref[src];tp=30'>+</A>\n</TT></BODY></HTML>"
		SHOW_BROWSER(user, dat, "window=\ref[src]")
		onclose(user, "\ref[src]")

/obj/machinery/fire_alarm/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(buildstage != 2)
		return FALSE

/obj/machinery/fire_alarm/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("reset"))
		reset()

	else if(topic.has("alarm"))
		alarm()

	else if(topic.has("time"))
		timing = topic.get_num("time")
		last_process = world.timeofday

	else if(topic.has("tp"))
		time += topic.get_num("tp")
		time = min(max(round(time), 0), 120)

	updateUsrDialog()

/obj/machinery/fire_alarm/proc/reset()
	if(!working)
		return
	var/area/A = loc
	A = A.loc
	if(!isarea(A))
		return
	A.reset_alert(ALERT_FIRE)
	update_icon()

/obj/machinery/fire_alarm/proc/alarm()
	if(!working)
		return
	var/area/A = loc
	A = A.loc
	if(!isarea(A))
		return
	A.trigger_alert(ALERT_FIRE)
	update_icon()
	//playsound(src, 'sound/ambience/signal.ogg', 75, 0)