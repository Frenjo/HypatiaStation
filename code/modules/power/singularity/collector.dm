//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:33
GLOBAL_GLOBL_LIST_NEW(rad_collectors)

/obj/machinery/power/rad_collector
	name = "radiation collector array"
	desc = "A device which uses Hawking Radiation and plasma to produce power."
	icon = 'icons/obj/singularity.dmi'
	icon_state = "ca"
	anchored = FALSE
	density = TRUE
	req_access = list(ACCESS_ENGINE_EQUIP)
//	use_power = 0
	var/obj/item/tank/plasma/P = null
	var/last_power = 0
	var/active = 0
	var/locked = 0
	var/drainratio = 1

/obj/machinery/power/rad_collector/New()
	. = ..()
	GLOBL.rad_collectors.Add(src)

/obj/machinery/power/rad_collector/Destroy()
	QDEL_NULL(P)
	GLOBL.rad_collectors.Remove(src)
	return ..()

/obj/machinery/power/rad_collector/process()
	if(P)
		if(P.air_contents.gas[/decl/xgm_gas/plasma] == 0)
			investigate_log("<font color='red'>out of fuel</font>.","singulo")
			eject()
		else
			P.air_contents.adjust_gas(/decl/xgm_gas/plasma, -0.001 * drainratio)
	return

/obj/machinery/power/rad_collector/attack_hand(mob/user)
	if(anchored)
		if(!locked)
			toggle_power()
			user.visible_message(
				SPAN_INFO("[user.name] turns \the [src] [active ? "on" : "off"]."),
				SPAN_INFO("You turn \the [src] [active ? "on" : "off"].")
			)
			investigate_log("turned [active?"<font color='green'>on</font>":"<font color='red'>off</font>"] by [user.key]. [P?"Fuel: [round(P.air_contents.gas[/decl/xgm_gas/plasma]/0.29)]%":"<font color='red'>It is empty</font>"].","singulo")
			return
		else
			FEEDBACK_CONTROLS_LOCKED(user)
			return
	..()

/obj/machinery/power/rad_collector/attack_tool(obj/item/tool, mob/user)
	if(iscrowbar(tool) && isnotnull(P) && !locked)
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(crowbar.do_job(tool, user, src))
			eject()
		return TRUE

	if(iswrench(tool))
		if(isnotnull(P))
			to_chat(user, SPAN_INFO("Remove the plasma tank first."))
			return TRUE
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You [anchored ? "undo" : "secure"] the external bolts."),
			others_message = SPAN_NOTICE("[user] [anchored ? "unsecures" : "secures"] \the [src]."),
			heard_message = SPAN_INFO("You hear a ratchet."),
			volume = 75
		))
			anchored = !anchored
			if(anchored)
				connect_to_network()
			else
				disconnect_from_network()
		return TRUE

	return ..()

/obj/machinery/power/rad_collector/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/gas_analyser))
		to_chat(user, SPAN_INFO("\The [I] detects that [last_power]W were recently produced."))
		return TRUE

	if(istype(I, /obj/item/tank/plasma))
		if(!anchored)
			to_chat(user, SPAN_WARNING("\The [src] needs to be secured to the floor first."))
			return TRUE
		if(isnotnull(P))
			to_chat(user, SPAN_WARNING("There's already a plasma tank loaded."))
			return TRUE
		user.drop_item()
		P = I
		I.forceMove(src)
		update_icons()
		return TRUE

	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda))
		if(allowed(user))
			if(active)
				locked = !locked
				FEEDBACK_TOGGLE_CONTROLS_LOCK(user, locked)
			else
				locked = 0 //just in case it somehow gets locked
				FEEDBACK_ONLY_LOCK_CONTROLS_WHEN_ACTIVE(user)
		else
			FEEDBACK_ACCESS_DENIED(user)
		return TRUE

	return ..()

/obj/machinery/power/rad_collector/ex_act(severity)
	switch(severity)
		if(2, 3)
			eject()
	return ..()

/obj/machinery/power/rad_collector/proc/eject()
	locked = 0
	var/obj/item/tank/plasma/Z = src.P
	if(!Z)
		return
	Z.forceMove(GET_TURF(src))
	Z.reset_plane_and_layer()
	src.P = null
	if(active)
		toggle_power()
	else
		update_icons()

/obj/machinery/power/rad_collector/proc/receive_pulse(pulse_strength)
	if(P && active)
		var/power_produced = 0
		power_produced = P.air_contents.gas[/decl/xgm_gas/plasma] * pulse_strength * 20
		add_avail(power_produced)
		last_power = power_produced
		return

/obj/machinery/power/rad_collector/proc/update_icons()
	cut_overlays()
	if(P)
		add_overlay("ptank")
	if(stat & (NOPOWER|BROKEN))
		return
	if(active)
		add_overlay("on")

/obj/machinery/power/rad_collector/proc/toggle_power()
	active = !active
	if(active)
		icon_state = "ca_on"
		flick("ca_active", src)
	else
		icon_state = "ca"
		flick("ca_deactive", src)
	update_icons()
	return