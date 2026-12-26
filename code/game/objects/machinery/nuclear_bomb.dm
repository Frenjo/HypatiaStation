#define MELTDOWN_TIME (2 MINUTES) // How long the crew has to get away, or to take the bomb somewhere else.
#define MELTDOWN_ALARM_TIME (10 SECONDS)

var/bomb_set

/obj/machinery/nuclearbomb
	name = "\improper nuclear fission explosive"
	desc = "Uh oh. RUN!!!!"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "nuclearbomb0"
	density = TRUE

	power_state = USE_POWER_OFF

	var/deployable = 0.0
	var/extended = 0.0
	var/lighthack = 0
	var/opened = 0.0
	var/timeleft = 60.0
	var/timing = 0.0
	var/r_code = "ADMIN"
	var/code = ""
	var/yes_code = 0.0
	var/safety = 1.0
	var/obj/item/disk/nuclear/auth = null
	var/list/wires
	var/light_wire
	var/safety_wire
	var/timing_wire
	var/removal_stage = 0	// 0 is no removal, 1 is covers removed, 2 is covers open,
							// 3 is sealant open, 4 is unwrenched, 5 is removed from bolts.
	var/meltdown_time = 0 // When we'll melt down, or 0 if we aren't going to.
	COOLDOWN_DECLARE(meltdown_alarm)

/obj/machinery/nuclearbomb/New()
	. = ..()
	r_code = "[rand(10000, 99999)]" // This can't wait for initialise(), as that would replace the code that the Syndicate give to their bomb.

/obj/machinery/nuclearbomb/initialise()
	. = ..()
	wires = list(
		"Red" = 0,
		"Blue" = 0,
		"Green" = 0,
		"Marigold" = 0,
		"Fuschia" = 0,
		"Black" = 0,
		"Pearl" = 0
	)

	var/list/w = list(
		"Red",
		"Blue",
		"Green",
		"Marigold",
		"Black",
		"Fuschia",
		"Pearl"
	)
	light_wire = pick(w)
	w.Remove(light_wire)
	timing_wire = pick(w)
	w.Remove(timing_wire)
	safety_wire = pick(w)
	w.Remove(safety_wire)

/obj/machinery/nuclearbomb/get_examine_text()
	. = ..()
	if(meltdown_time)
		. += SPAN_DANGER("It's too hot to touch, and it's only getting hotter.")

/obj/machinery/nuclearbomb/process()
	if(meltdown_time)
		if(world.time >= meltdown_time)
			melt_down()
			return
		if(COOLDOWN_FINISHED(src, meltdown_alarm))
			COOLDOWN_START(src, meltdown_alarm, MELTDOWN_ALARM_TIME)
			playsound(src, 'sound/machines/Alarm.ogg', 100, 0, 5)

	if(src.timing)
		bomb_set = 1 //So long as there is one nuke timing, it means one nuke is armed.
		src.timeleft--
		if(src.timeleft <= 0)
			explode()
		for(var/mob/M in viewers(1, src))
			if((M.client && M.machine == src))
				src.attack_hand(M)
	return

/obj/machinery/nuclearbomb/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		add_fingerprint(user)
		if(!auth && !opened)
			to_chat(user, SPAN_WARNING("\The [src] emits a buzzing noise and the panel stays locked in."))
			flick("nuclearbombc", src)
			return TRUE

		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("You [opened ? "screw" : "unscrew"] the control panel of \the [src][opened ? " back on" : ""].")))
			opened = !opened
			if(opened)
				add_overlay("npanel_open")
			else
				remove_overlay("npanel_open")
			if(!auth)
				flick("nuclearbombc", src)
		return TRUE

	if(iswirecutter(tool) || ismultitool(tool))
		if(opened)
			nukehack_win(user)
			return TRUE

	if(anchored)
		switch(removal_stage)
			if(0)
				if(iswelder(tool))
					var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
					if(welder.do_job(
						tool, user, src, 4 SECONDS,
						message = SPAN_NOTICE("You start cutting loose the anchoring bolt covers with \the [tool]..."),
						others_message = SPAN_NOTICE("[user] starts cutting loose the anchoring bolt covers on \the [src]..."),
						heard_message = SPAN_WARNING("You hear welding."),
						amount = 5
					) && removal_stage == 0 && welder.use_up(tool, 5))
						user.visible_message(
							SPAN_NOTICE("[user] cuts through the bolt covers on \the [src]."),
							SPAN_NOTICE("You cut through the bolt cover.")
						)
						removal_stage = 1
					return TRUE

			if(1)
				if(iscrowbar(tool))
					var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
					if(crowbar.do_job(
						tool, user, src, 1.5 SECONDS,
						message = SPAN_NOTICE("You start forcing open the anchoring bolt covers with \the [tool]..."),
						others_message = SPAN_NOTICE("[user] starts forcing open the bolt covers on \the [src]...")
					) && removal_stage == 1)
						user.visible_message(
							SPAN_NOTICE("[user] forces open the bolt covers on \the [src]."),
							SPAN_NOTICE("You force open the bolt covers.")
						)
						removal_stage = 2
					return TRUE

			if(2)
				if(iswelder(tool))
					var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
					if(welder.do_job(
						tool, user, src, 4 SECONDS,
						message = SPAN_NOTICE("You start cutting apart the anchoring system's sealant with \the [tool]..."),
						others_message = SPAN_NOTICE("[user] starts cutting apart the anchoring system sealant on \the [src]..."),
						heard_message = SPAN_WARNING("You hear welding."),
						amount = 5
					) && removal_stage == 2 && welder.use_up(tool, 5))
						user.visible_message(
							SPAN_NOTICE("[user] cuts apart the anchoring system sealant on \the [src]."),
							SPAN_NOTICE("You cut apart the anchoring system's sealant.")
						)
						removal_stage = 3
					return TRUE

			if(3)
				if(iswrench(tool))
					var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
					if(wrench.do_job(
						tool, user, src, 5 SECONDS,
						message = SPAN_NOTICE("You begin unwrenching the anchoring bolts..."),
						others_message = SPAN_NOTICE("[user] begins unwrenching the anchoring bolts on \the [src]..."),
						heard_message = SPAN_INFO("You hear a ratchet.")
					) && removal_stage == 3)
						user.visible_message(
							SPAN_NOTICE("[user] unwrenches the anchoring bolts on \the [src]."),
							SPAN_NOTICE("You unwrench the anchoring bolts.")
						)
						removal_stage = 4
					return TRUE

			if(4)
				if(iscrowbar(tool))
					var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
					if(crowbar.do_job(
						tool, user, src, 8 SECONDS,
						message = SPAN_NOTICE("You begin lifting the device off the anchors..."),
						others_message = SPAN_NOTICE("[user] begins lifting \the [src] off of the anchors...")
					) && removal_stage == 4)
						user.visible_message(
							SPAN_NOTICE("[user] crowbars \the [src] off of the anchors. It can now be moved."),
							SPAN_NOTICE("You jam the crowbar under the nuclear device and lift it off its anchors. You can now move it!")
						)
						anchored = FALSE
						removal_stage = 5
					return TRUE

	return ..()

/obj/machinery/nuclearbomb/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/disk/nuclear))
		if(extended)
			user.drop_item()
			I.forceMove(src)
			auth = I
			add_fingerprint(user)
		return TRUE
	return ..()

/obj/machinery/nuclearbomb/attack_hand(mob/user)
	if(src.extended)
		if(!ishuman(user) || !user.is_advanced_tool_user())
			FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
			return TRUE

		user.set_machine(src)
		var/dat = "<TT><B>Nuclear Fission Explosive</B><BR>\nAuth. Disk: <A href='byond://?src=\ref[src];auth=1'>[(src.auth ? "++++++++++" : "----------")]</A><HR>"
		if(src.auth)
			if(src.yes_code)
				dat += "\n<B>Status</B>: [(src.timing ? "Func/Set" : "Functional")]-[(src.safety ? "Safe" : "Engaged")]<BR>\n<B>Timer</B>: [src.timeleft]<BR>\n<BR>\nTimer: [(src.timing ? "On" : "Off")] <A href='byond://?src=\ref[src];timer=1'>Toggle</A><BR>\nTime: <A href='byond://?src=\ref[src];time=-10'>-</A> <A href='byond://?src=\ref[src];time=-1'>-</A> [src.timeleft] <A href='byond://?src=\ref[src];time=1'>+</A> <A href='byond://?src=\ref[src];time=10'>+</A><BR>\n<BR>\nSafety: [(src.safety ? "On" : "Off")] <A href='byond://?src=\ref[src];safety=1'>Toggle</A><BR>\nAnchor: [(src.anchored ? "Engaged" : "Off")] <A href='byond://?src=\ref[src];anchor=1'>Toggle</A><BR>\n"
			else
				dat += "\n<B>Status</B>: Auth. S2-[(src.safety ? "Safe" : "Engaged")]<BR>\n<B>Timer</B>: [src.timeleft]<BR>\n<BR>\nTimer: [(src.timing ? "On" : "Off")] Toggle<BR>\nTime: - - [src.timeleft] + +<BR>\n<BR>\nSafety: [(src.safety ? "On" : "Off")] Toggle<BR>\nAnchor: [(src.anchored ? "Engaged" : "Off")] Toggle<BR>\n"
		else
			if(src.timing)
				dat += "\n<B>Status</B>: Set-[(src.safety ? "Safe" : "Engaged")]<BR>\n<B>Timer</B>: [src.timeleft]<BR>\n<BR>\nTimer: [(src.timing ? "On" : "Off")] Toggle<BR>\nTime: - - [src.timeleft] + +<BR>\n<BR>\nSafety: [(src.safety ? "On" : "Off")] Toggle<BR>\nAnchor: [(src.anchored ? "Engaged" : "Off")] Toggle<BR>\n"
			else
				dat += "\n<B>Status</B>: Auth. S1-[(src.safety ? "Safe" : "Engaged")]<BR>\n<B>Timer</B>: [src.timeleft]<BR>\n<BR>\nTimer: [(src.timing ? "On" : "Off")] Toggle<BR>\nTime: - - [src.timeleft] + +<BR>\n<BR>\nSafety: [(src.safety ? "On" : "Off")] Toggle<BR>\nAnchor: [(src.anchored ? "Engaged" : "Off")] Toggle<BR>\n"
		var/message = "AUTH"
		if(src.auth)
			message = "[src.code]"
			if(src.yes_code)
				message = "*****"
		dat += "<HR>\n>[message]<BR>\n<A href='byond://?src=\ref[src];type=1'>1</A>-<A href='byond://?src=\ref[src];type=2'>2</A>-<A href='byond://?src=\ref[src];type=3'>3</A><BR>\n<A href='byond://?src=\ref[src];type=4'>4</A>-<A href='byond://?src=\ref[src];type=5'>5</A>-<A href='byond://?src=\ref[src];type=6'>6</A><BR>\n<A href='byond://?src=\ref[src];type=7'>7</A>-<A href='byond://?src=\ref[src];type=8'>8</A>-<A href='byond://?src=\ref[src];type=9'>9</A><BR>\n<A href='byond://?src=\ref[src];type=R'>R</A>-<A href='byond://?src=\ref[src];type=0'>0</A>-<A href='byond://?src=\ref[src];type=E'>E</A><BR>\n</TT>"
		SHOW_BROWSER(user, dat, "window=nuclearbomb;size=300x400")
		onclose(user, "nuclearbomb")
	else if(src.deployable)
		if(removal_stage < 5)
			src.anchored = TRUE
			visible_message(SPAN_WARNING("With a steely snap, bolts slide out of [src] and anchor it to the flooring!"))
		else
			visible_message(SPAN_WARNING("\The [src] makes a highly unpleasant crunching noise. It looks like the anchoring bolts have been cut."))
		if(!src.lighthack)
			flick("nuclearbombc", src)
			src.icon_state = "nuclearbomb1"
		src.extended = 1
	return

/obj/machinery/nuclearbomb/proc/nukehack_win(mob/user)
	var/dat
	dat += "<TT><B>Nuclear Fission Explosive</B><BR>\nNuclear Device Wires:</A><HR>"
	for(var/wire in src.wires)
		dat += "[wire] Wire: <A href='byond://?src=\ref[src];wire=[wire];act=wire'>[src.wires[wire] ? "Mend" : "Cut"]</A> <A href='byond://?src=\ref[src];wire=[wire];act=pulse'>Pulse</A><BR>"
	dat += "<HR>The device is [src.timing ? "shaking!" : "still"]<BR>"
	dat += "The device is [src.safety ? "quiet" : "whirring"].<BR>"
	dat += "The lights are [src.lighthack ? "static" : "functional"].<BR>"
	SHOW_BROWSER(user, "<HTML><HEAD><TITLE>Bomb Defusion</TITLE></HEAD><BODY>[dat]</BODY></HTML>","window=nukebomb_hack")
	onclose(user, "nukebomb_hack")

/obj/machinery/nuclearbomb/verb/make_deployable()
	set category = null
	set name = "Make Deployable"
	set src in oview(1)

	if(!usr.is_free_to_act())
		return
	if(!ishuman(usr) || !usr.is_advanced_tool_user())
		FEEDBACK_NOT_ENOUGH_DEXTERITY(usr)
		return TRUE

	if(src.deployable)
		to_chat(usr, SPAN_WARNING("You close several panels to make [src] undeployable."))
		src.deployable = 0
	else
		to_chat(usr, SPAN_WARNING("You adjust some panels to make [src] deployable."))
		src.deployable = 1
	return


/obj/machinery/nuclearbomb/Topic(href, href_list)
	..()
	if(!usr.is_free_to_act())
		return
	if(usr.contents.Find(src) || (in_range(src, usr) && isturf(src.loc)))
		usr.set_machine(src)
		if(href_list["act"])
			var/temp_wire = href_list["wire"]
			if(href_list["act"] == "pulse")
				if(!ismultitool(usr.get_active_hand()))
					to_chat(usr, "You need a multitool!")
				else
					if(src.wires[temp_wire])
						to_chat(usr, "You can't pulse a cut wire.")
					else
						if(src.light_wire == temp_wire)
							src.lighthack = !src.lighthack
							spawn(100) src.lighthack = !src.lighthack
						if(src.timing_wire == temp_wire)
							if(src.timing)
								explode()
						if(src.safety_wire == temp_wire)
							src.safety = !src.safety
							spawn(100) src.safety = !src.safety
							if(src.safety == 1)
								visible_message(SPAN_INFO("The [src] quiets down."))
								if(!src.lighthack)
									if(src.icon_state == "nuclearbomb2")
										src.icon_state = "nuclearbomb1"
							else
								visible_message(SPAN_INFO("The [src] emits a quiet whirling noise!"))
			if(href_list["act"] == "wire")
				if(!iswirecutter(usr.get_active_hand()))
					to_chat(usr, "You need wirecutters!")
				else
					wires[temp_wire] = !wires[temp_wire]
					if(src.safety_wire == temp_wire)
						if(src.timing)
							explode()
					if(src.timing_wire == temp_wire)
						if(!src.lighthack)
							if(src.icon_state == "nuclearbomb2")
								src.icon_state = "nuclearbomb1"
						src.timing = 0
						bomb_set = 0
					if(src.light_wire == temp_wire)
						src.lighthack = !src.lighthack

		if(href_list["auth"])
			if(src.auth)
				auth.forceMove(loc)
				src.yes_code = 0
				src.auth = null
			else
				var/obj/item/I = usr.get_active_hand()
				if(istype(I, /obj/item/disk/nuclear))
					usr.drop_item()
					I.forceMove(src)
					src.auth = I
		if(src.auth)
			if(href_list["type"])
				if(href_list["type"] == "E")
					if(src.code == src.r_code)
						src.yes_code = 1
						src.code = null
					else
						src.code = "ERROR"
				else
					if(href_list["type"] == "R")
						src.yes_code = 0
						src.code = null
					else
						src.code += "[href_list["type"]]"
						if(length(src.code) > 5)
							src.code = "ERROR"
			if(src.yes_code)
				if(href_list["time"])
					var/time = text2num(href_list["time"])
					src.timeleft += time
					src.timeleft = min(max(round(src.timeleft), 60), 600)
				if(href_list["timer"])
					if(src.timing == -1.0)
						return
					if(src.safety)
						to_chat(usr, SPAN_WARNING("The safety is still on."))
						return
					src.timing = !src.timing
					if(src.timing)
						if(!src.lighthack)
							src.icon_state = "nuclearbomb2"
						if(!src.safety)
							bomb_set = 1//There can still be issues with this reseting when there are multiple bombs. Not a big deal tho for Nuke/N
							set_security_level(/decl/security_level/delta) // Trigger alert level delta when the bomb is activated. -Frenjo
						else
							bomb_set = 0
					else
						bomb_set = 0
						set_security_level(/decl/security_level/red) // Lower to level red when the timer's stopped. -Frenjo
						if(!src.lighthack)
							src.icon_state = "nuclearbomb1"
				if(href_list["safety"])
					src.safety = !src.safety
					if(safety)
						src.timing = 0
						bomb_set = 0
						set_security_level(/decl/security_level/red) // Lower to level red when the safety's put back on. -Frenjo
				if(href_list["anchor"])
					if(removal_stage == 5)
						src.anchored = FALSE
						visible_message(SPAN_WARNING("\The [src] makes a highly unpleasant crunching noise. It looks like the anchoring bolts have been cut."))
						return

					src.anchored = !src.anchored
					if(src.anchored)
						visible_message(SPAN_WARNING("With a steely snap, bolts slide out of [src] and anchor it to the flooring."))
					else
						visible_message(SPAN_WARNING("The anchoring bolts slide back into the depths of [src]."))

		src.add_fingerprint(usr)
		for(var/mob/M in viewers(1, src))
			if((M.client && M.machine == src))
				src.attack_hand(M)
	else
		CLOSE_BROWSER(usr, "window=nuclearbomb")
		return
	return


/obj/machinery/nuclearbomb/ex_act(severity)
	return

/obj/machinery/nuclearbomb/blob_act()
	if(src.timing == -1.0)
		return
	else
		return ..()

#define NUKERANGE 80
/obj/machinery/nuclearbomb/proc/explode()
	if(src.safety)
		src.timing = 0
		return
	src.timing = -1.0
	src.yes_code = 0
	src.safety = 1
	if(!src.lighthack)
		src.icon_state = "nuclearbomb3"
	playsound(src,'sound/machines/Alarm.ogg', 100, 0, 5)
	global.PCticker?.mode?.explosion_in_progress = 1
	sleep(100)

	var/off_station = 0
	var/turf/bomb_location = GET_TURF(src)
	if(isnotnull(bomb_location) && isstationlevel(bomb_location.z))
		if(bomb_location.x < (128 - NUKERANGE) || bomb_location.x > (128 + NUKERANGE) || bomb_location.y < (128 - NUKERANGE) || bomb_location.y > (128 + NUKERANGE))
			off_station = 1
	else
		off_station = 2

	if(!off_station)
		GLOBL.enter_allowed = FALSE

	if(global.PCticker)
		var/decl/special_role/operative/operative_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		var/obj/machinery/computer/shuttle_control/multi/syndicate/syndie_location = locate(/obj/machinery/computer/shuttle_control/multi/syndicate)
		if(syndie_location)
			operative_role.syndies_didnt_escape = isstationlevel(syndie_location.z)	//muskets will make me change this, but it will do for now
		operative_role.nuke_off_station = off_station
		global.PCticker.station_explosion_cinematic(off_station, null)
		if(isnotnull(global.PCticker.mode))
			global.PCticker.mode.explosion_in_progress = 0
			if(!off_station) // A miss doesn't end the round, as there's still a station left.
				global.PCticker.mode.station_was_nuked = TRUE
				if(!IS_GAME_MODE(/datum/game_mode/nuclear))
					to_world("<B>The station was destoyed by the nuclear blast!</B>")

	if(off_station)
		bomb_set = 0
		qdel(src) // It's already gone off, so nobody can use it again.
#undef NUKERANGE

/*
 * Meltdowns
 *
 * This only destroys whatever is nearby, and leaves fallout across the rest of the station. It doesn't end the round, unlike detonating it.
 */
/obj/machinery/nuclearbomb/proc/start_meltdown()
	if(meltdown_time)
		return
	meltdown_time = world.time + MELTDOWN_TIME
	icon_state = "nuclearbomb3"
	var/area/place = GET_AREA(src)
	priority_announce("[station_name()]'s nuclear device has become unstable, and will partially detonate in two minutes. Evacuate the area around it, or move it away from the station. Location: [place.name].", "Radiation Alert")

/obj/machinery/nuclearbomb/proc/melt_down()
	var/turf/place = GET_TURF(src)
	if(timing)
		bomb_set = 0
	qdel(src)
	if(isnull(place))
		return
	explosion(place, 10, 16, 24, 32)
	if(isstationlevel(place.z))
		new /datum/round_event/storm/fallout()

#undef MELTDOWN_TIME
#undef MELTDOWN_ALARM_TIME

/obj/item/disk/nuclear/Destroy()
	var/obj/item/disk/nuclear/D = null
	if(length(GLOBL.blobstart))
		D = new /obj/item/disk/nuclear(pick(GLOBL.blobstart))
		message_admins("[src] has been destroyed. Spawning [D] at ([D.x], [D.y], [D.z]).")
		log_game("[src] has been destroyed. Spawning [D] at ([D.x], [D.y], [D.z]).")
	// Any pinpointers that were looking for us have to look for the new one instead.
	for(var/obj/item/pinpointer/pointer in GLOBL.movable_atom_list)
		if(pointer.thing_to_find == src)
			pointer.thing_to_find = D
	return ..()