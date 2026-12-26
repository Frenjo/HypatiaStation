/obj/machinery/cell_charger
	//name = "cell charger"
	//desc = "It charges power cells."
	name = "heavy-duty cell charger"
	desc = "A much more powerful version of the standard recharger that is specially designed for charging power cells."
	icon = 'icons/obj/power.dmi'
	icon_state = "ccharger0"
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/cell_charger

	power_usage = alist(
		USE_POWER_IDLE = 5,
		USE_POWER_ACTIVE = 60
	)

	var/obj/item/cell/charging = null
	var/chargelevel = -1
	var/power_rating = 40000	//40 kW. A measure of how powerful this charger is for charging cells (this the power drawn when charging)

/obj/machinery/cell_charger/proc/updateicon()
	icon_state = "ccharger[charging ? 1 : 0]"

	if(isnotnull(charging) && !(stat & (BROKEN | NOPOWER)))
		var/newlevel = 	round(charging.percent() * 4.0 / 99)
		//to_world("nl: [newlevel]")
		if(chargelevel != newlevel)
			cut_overlays()
			add_overlay("ccharger-o[newlevel]")

			chargelevel = newlevel
	else
		cut_overlays()

/obj/machinery/cell_charger/get_examine_text()
	. = ..()
	. += SPAN_INFO("There's <em>[charging ? "\a [charging]" : "no cell"]</em> in the charger.")
	if(isnotnull(charging))
		. += SPAN_INFO("Current charge: <em>[charging.charge]</em>.")

/obj/machinery/cell_charger/can_dismantle(mob/user)
	if(isnotnull(charging))
		to_chat(user, SPAN_WARNING("Remove the cell first!"))
		return FALSE
	return ..()

/obj/machinery/cell_charger/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		if(isnotnull(charging))
			to_chat(user, SPAN_WARNING("Remove the cell first!"))
			return TRUE
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You [anchored ? "detach" : "attach"] \the [src] [anchored ? "from" : "to"] the ground."),
			others_message = SPAN_NOTICE("[user] [anchored ? "detaches" : "attaches"] \the [src] [anchored ? "from" : "to"] the ground."),
			heard_message = SPAN_INFO("You hear a ratchet."),
			volume = 75
		))
			anchored = !anchored
		return TRUE

	return ..()

/obj/machinery/cell_charger/attack_by(obj/item/I, mob/user)
	if(stat & BROKEN)
		return ..()

	if(istype(I, /obj/item/cell) && anchored)
		if(isnotnull(charging))
			to_chat(user, SPAN_WARNING("There is already a cell in the charger."))
			return TRUE

		var/area/a = loc.loc // Gets our locations location, like a dream within a dream
		if(!isarea(a))
			return TRUE
		if(!a.powered(EQUIP)) // There's no APC in this area, don't try to cheat power!
			to_chat(user, SPAN_WARNING("\The [src] blinks red as you try to insert the cell!"))
			return TRUE

		user.drop_item()
		I.forceMove(src)
		charging = I
		user.visible_message(
			SPAN_INFO("[user] inserts a cell into \the [src]."),
			SPAN_INFO("You insert a cell into \the [src].")
		)
		chargelevel = -1
		updateicon()
		return TRUE

	return ..()

/obj/machinery/cell_charger/attack_hand(mob/user)
	if(isnotnull(charging))
		user.put_in_hands(charging)
		charging.add_fingerprint(user)
		charging.updateicon()

		charging = null
		user.visible_message(
			SPAN_INFO("[user] removes the cell from \the [src]."),
			SPAN_INFO("You remove the cell from \the [src].")
		)
		chargelevel = -1
		updateicon()

/obj/machinery/cell_charger/attack_ai(mob/user)
	return

/obj/machinery/cell_charger/emp_act(severity)
	if(stat & (BROKEN | NOPOWER))
		return
	if(charging)
		charging.emp_act(severity)
	..(severity)

/obj/machinery/cell_charger/process()
	//to_world("ccpt [charging] [stat]")
	if(isnull(charging) || (stat & (BROKEN | NOPOWER)) || !anchored)
		return

	//use_power(200)		//this used to use CELLRATE, but CELLRATE is fucking awful. feel free to fix this properly!
	//charging.give(175)	//inefficiency.
	if(!charging.fully_charged())
		var/charge_used = charging.give(power_rating * CELLRATE)
		use_power(charge_used / CELLRATE) //It's only while charging something, so I'm going to say use_power() is fine here...

	updateicon()