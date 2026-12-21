/obj/machinery/space_heater
	name = "space heater"
	desc = "Made by Space Amish using traditional space techniques, this heater is guaranteed not to set the station on fire."
	icon = 'icons/obj/atmospherics/atmos.dmi'
	icon_state = "sheater0"

	anchored = FALSE
	density = TRUE

	var/obj/item/cell/cell
	var/on = 0
	var/open = 0
	var/set_temperature = 50		// in celcius, add T0C for kelvin
	var/heating_power = 40000

/obj/machinery/space_heater/New()
	. = ..()
	cell = new /obj/item/cell(src)
	update_icon()

/obj/machinery/space_heater/update_icon()
	cut_overlays()
	icon_state = "sheater[on]"
	if(open)
		overlays  += "sheater-open"
	return

/obj/machinery/space_heater/get_examine_text()
	. = ..()
	. += SPAN_INFO("It is <em>[on ? "on" : "off"]</em> and the hatch is <em>[open ? "open" : "closed"]</em>.")
	if(open)
		. += SPAN_INFO("The power cell is <em>[cell ? "installed" : "missing"]</em>.")
	else
		. += SPAN_INFO("The charge meter reads <em>[cell ? round(cell.percent(), 1) : 0]%</em>.")

/obj/machinery/space_heater/emp_act(severity)
	if(stat & (BROKEN|NOPOWER))
		..(severity)
		return
	if(cell)
		cell.emp_act(severity)
	..(severity)

/obj/machinery/space_heater/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(
			tool, user, src,
			message = SPAN_INFO("You [open ? "close" : "open"] the hatch on \the [src]."),
			others_message = SPAN_INFO("[user] [open ? "closes" : "opens"] the hatch on \the [src].")
		))
			open = !open
			update_icon()
			if(!open && user.machine == src)
				CLOSE_BROWSER(user, "window=spaceheater")
				user.unset_machine()
		return TRUE

	return ..()

/obj/machinery/space_heater/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/cell))
		if(!open)
			to_chat(user, "The hatch must be open to insert a power cell.")
			return TRUE
		if(isnotnull(cell))
			to_chat(user, "There is already a power cell inside.")
			return TRUE

		// insert cell
		user.drop_item()
		cell = I
		I.forceMove(src)
		I.add_fingerprint(user)
		user.visible_message(
			SPAN_INFO("[user] inserts a power cell into [src]."),
			SPAN_INFO("You insert the power cell into [src].")
		)
		return TRUE

	return ..()

/obj/machinery/space_heater/attack_hand(mob/user)
	src.add_fingerprint(user)
	interact(user)

/obj/machinery/space_heater/interact(mob/user)
	if(open)
		var/dat
		dat = "Power cell: "
		if(cell)
			dat += "<A href='byond://?src=\ref[src];op=cellremove'>Installed</A><BR>"
		else
			dat += "<A href='byond://?src=\ref[src];op=cellinstall'>Removed</A><BR>"

		dat += "Power Level: [cell ? round(cell.percent(),1) : 0]%<BR><BR>"

		dat += "Set Temperature: "

		dat += "<A href='byond://?src=\ref[src];op=temp;val=-5'>-</A>"

		dat += " [set_temperature]&deg;C "
		dat += "<A href='byond://?src=\ref[src];op=temp;val=5'>+</A><BR>"

		user.set_machine(src)
		SHOW_BROWSER(user, "<HEAD><TITLE>Space Heater Control Panel</TITLE></HEAD><TT>[dat]</TT>", "window=\ref[src]")
		onclose(user, "\ref[src]")
	else
		on = !on
		user.visible_message(
			SPAN_INFO("[user] switches [on ? "on" : "off"] the [src]."),
			SPAN_INFO("You switch [on ? "on" : "off"] the [src].")
		)
		update_icon()
	return

/obj/machinery/space_heater/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("op"))
		switch(topic.get_str("op"))
			if("temp")
				var/value = topic.get_num("val")
				// limit to 20-90 degC
				set_temperature = dd_range(0, 90, set_temperature + value)

			if("cellremove")
				if(open && isnotnull(cell) && !user.get_active_hand())
					cell.updateicon()
					user.put_in_hands(cell)
					cell.add_fingerprint(user)
					cell = null
					user.visible_message(
						SPAN_INFO("[user] removes the power cell from \the [src]."),
						SPAN_INFO("You remove the power cell from \the [src].")
					)

			if("cellinstall")
				if(open && isnull(cell))
					var/obj/item/cell/C = user.get_active_hand()
					if(istype(C))
						user.drop_item()
						cell = C
						C.forceMove(src)
						C.add_fingerprint(user)
						user.visible_message(
							SPAN_INFO("[user] inserts a power cell into \the [src]."),
							SPAN_INFO("You insert the power cell into \the [src].")
						)

	updateDialog()

/obj/machinery/space_heater/process()
	if(on)
		if(cell && cell.charge > 0)
			var/turf/open/L = loc
			if(istype(L))
				var/datum/gas_mixture/env = L.return_air()
				if(env.temperature != set_temperature + T0C)
					var/transfer_moles = 0.25 * env.total_moles

					var/datum/gas_mixture/removed = env.remove(transfer_moles)

					//to_world("got [transfer_moles] moles at [removed.temperature]")

					if(removed)
						var/heat_capacity = removed.heat_capacity()
						//to_world("heating ([heat_capacity])")
						if(heat_capacity) // Added check to avoid divide by zero (oshi-) runtime errors -- TLE
							if(removed.temperature < set_temperature + T0C)
								removed.temperature = min(removed.temperature + heating_power / heat_capacity, 1000) // Added min() check to try and avoid wacky superheating issues in low gas scenarios -- TLE
							else
								removed.temperature = max(removed.temperature - heating_power / heat_capacity, TCMB)
							cell.use(heating_power / 20000)

						//to_world("now at [removed.temperature]")

					env.merge(removed)

					//to_world("turf now at [env.temperature]")
		else
			on = 0
			update_icon()
	return