///SCI TELEPAD///
/obj/machinery/telepad
	name = "telepad"
	desc = "A bluespace telepad used for teleporting objects to and from a location."
	icon = 'icons/obj/telescience.dmi'
	icon_state = "pad-idle"
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/telepad

	power_usage = alist(
		USE_POWER_IDLE = 200,
		USE_POWER_ACTIVE = 5000
	)

/obj/machinery/telepad/initialise()
	. = ..()
	for(var/obj/machinery/computer/telescience/console in range(src, 7))
		if(isnull(console.telepad))
			console.link_telepad()

/obj/machinery/telepad/Destroy()
	for(var/obj/machinery/computer/telescience/console in range(src, 7))
		if(console.telepad == src)
			console.telepad = null
	return ..()

//CARGO TELEPAD//
/obj/machinery/telepad_cargo
	name = "cargo telepad"
	desc = "A telepad used by the Rapid Crate Sender."
	icon = 'icons/obj/telescience.dmi'
	icon_state = "pad-idle"
	anchored = TRUE

	power_usage = alist(
		USE_POWER_IDLE = 20,
		USE_POWER_ACTIVE = 500
	)

	var/stage = 0

/obj/machinery/telepad_cargo/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You [anchored ? "unsecure" : "secure"] \the [src]'s anchoring bolts [anchored ? "from" : "to"] the floor."),
			others_message = SPAN_NOTICE("[user] [anchored ? "unsecures" : "secures"] \the [src]'s anchoring bolts [anchored ? "from" : "to"] the floor."),
			heard_message = SPAN_INFO("You hear a ratchet.")
		))
			anchored = !anchored
		return TRUE

	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You [stage ? "screw in" : "unscrew"] \the [src]'s tracking beacon."),
			others_message = SPAN_NOTICE("[user] [stage ? "screws in" : "unscrews"] \the [src]'s tracking beacon."),
			heard_message = SPAN_INFO("You hear someone using a screwdriver.")
		))
			stage = !stage
		return TRUE

	if(iswelder(tool) && stage == 1)
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You disassemble \the [src]."),
			others_message = SPAN_NOTICE("[user] disassembles \the [src]."),
			heard_message = SPAN_WARNING("You hear welding.")
		))
			new /obj/item/stack/sheet/steel(GET_TURF(src))
			new /obj/item/stack/sheet/glass(GET_TURF(src))
			qdel(src)
		return TRUE

	return ..()

///TELEPAD CALLER///
/obj/item/telepad_beacon
	name = "telepad beacon"
	desc = "Use to warp in a cargo telepad."
	icon = 'icons/obj/items/devices/radio.dmi'
	icon_state = "beacon"
	item_state = "signaler"
	origin_tech = alist(/decl/tech/bluespace = 3)

/obj/item/telepad_beacon/attack_self(mob/user)
	if(user)
		to_chat(user, SPAN_CAUTION("Locked In"))
		new /obj/machinery/telepad_cargo(user.loc)
		playsound(src, 'sound/effects/pop.ogg', 100, 1, 1)
		qdel(src)
	return

///HANDHELD TELEPAD USER///
/obj/item/rcs
	name = "rapid-crate-sender (RCS)"
	desc = "Use this to send crates and closets to cargo telepads."
	icon = 'icons/obj/telescience.dmi'
	icon_state = "rcs"
	obj_flags = OBJ_FLAG_CONDUCT
	force = 10.0
	throwforce = 10.0
	throw_speed = 1
	throw_range = 5
	var/rcharges = 10
	var/obj/machinery/pad = null
	var/last_charge = 30
	var/mode = 0
	var/rand_x = 0
	var/rand_y = 0
	var/emagged = 0
	var/teleporting = 0

/obj/item/rcs/initialise()
	. = ..()
	START_PROCESSING(PCobj, src)

/obj/item/rcs/Destroy()
	pad = null
	STOP_PROCESSING(PCobj, src)
	return ..()

/obj/item/rcs/get_examine_text()
	. = ..()
	. += SPAN_INFO("There are <em>[rcharges]</em> charges left.")

/obj/item/rcs/process()
	if(rcharges > 10)
		rcharges = 10
	if(last_charge == 0)
		rcharges++
		last_charge = 30
	else
		last_charge--

/obj/item/rcs/attack_self(mob/user)
	if(emagged)
		if(mode == 0)
			mode = 1
			playsound(src, 'sound/effects/pop.ogg', 50, 0)
			to_chat(user, SPAN_CAUTION("The telepad locator has become uncalibrated."))
		else
			mode = 0
			playsound(src, 'sound/effects/pop.ogg', 50, 0)
			to_chat(user, SPAN_CAUTION("You calibrate the telepad locator."))

/obj/item/rcs/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged)
		return FALSE
	emagged = TRUE
	make_sparks(5, TRUE, src)
	to_chat(user, SPAN_CAUTION("You emag the RCS. Click on it to toggle between modes."))
	return TRUE