/*
 * Exosuit Controls
 *
 * These are called by action buttons and the stats window, which both check that the user is the pilot.
 */
/obj/mecha/proc/toggle_port()
	if(isnull(internal_tank))
		return

	if(isnotnull(connected_port))
		disconnect()
		occupant_message(SPAN_INFO("\The [src] disconnects from the port."))
	else
		var/obj/machinery/atmospherics/unary/portables_connector/possible_port = locate() in loc
		if(isnull(possible_port))
			occupant_message(SPAN_WARNING("Nothing happens."))
			return
		if(!connect(possible_port))
			occupant_message(SPAN_WARNING("\The [src] fails to connect to the port."))
			return
		occupant_message(SPAN_INFO("\The [src] connects to the port."))
	send_byjax(occupant, "exosuit.browser", "port_command", "[connected_port ? "Disconnect From" : "Connect To"] Port")
	update_actions()

/obj/mecha/proc/toggle_lights()
	lights = !lights
	if(lights)
		set_light(luminosity + lights_power)
	else
		set_light(luminosity - lights_power)
	occupant_message(SPAN_INFO("Toggled lights [lights ? "on" : "off"]."))
	log_message("Toggled lights [lights ? "on" : "off"].")
	update_actions()

/obj/mecha/proc/toggle_internal_tank()
	use_internal_tank = !use_internal_tank
	occupant_message(SPAN_INFO("Now taking air from [use_internal_tank ? "internal air tank" : "environment"]."))
	log_message("Now taking air from [use_internal_tank ? "internal air tank" : "environment"].")
	update_actions()

/obj/mecha/proc/view_stats()
	//pr_update_stats.start()
	SHOW_BROWSER(occupant, get_stats_html(), "window=exosuit")

/obj/mecha/proc/eject()
	add_fingerprint(occupant)
	go_out()

/obj/mecha/proc/go_out()
	if(isnull(occupant))
		return FALSE
	var/atom/movable/mob_container
	if(ishuman(occupant) || isswarmer(occupant))
		mob_container = occupant
	else if(isbrain(occupant))
		var/mob/living/brain/brain = occupant
		mob_container = brain.container
	else
		return FALSE
	if(mob_container.forceMove(loc))//ejecting mob container
	/*
		if(ishuman(occupant) && (return_pressure() > HAZARD_HIGH_PRESSURE))
			use_internal_tank = 0
			var/datum/gas_mixture/environment = get_turf_air()
			if(environment)
				var/env_pressure = environment.return_pressure()
				var/pressure_delta = (cabin.return_pressure() - env_pressure)
		//Can not have a pressure delta that would cause environment pressure > tank pressure

				var/transfer_moles = 0
				if(pressure_delta > 0)
					transfer_moles = pressure_delta*environment.volume/(cabin.return_temperature() * R_IDEAL_GAS_EQUATION)

			//Actually transfer the gas
					var/datum/gas_mixture/removed = cabin.air_contents.remove(transfer_moles)
					loc.assume_air(removed)

			occupant.SetStunned(5)
			occupant.SetWeakened(5)
			occupant << "You were blown out of the mech!"
	*/
		log_message("[mob_container] moved out.")
		occupant.reset_view()
		/*
		if(isnotnull(occupant.client))
			occupant.client.eye = occupant.client.mob
			occupant.client.perspective = MOB_PERSPECTIVE
		*/
		CLOSE_BROWSER(occupant, "window=exosuit")
		if(isMMI(mob_container)) // This should also cover /obj/item/mmi/posibrain.
			var/obj/item/mmi/mmi = mob_container
			if(isnotnull(mmi.brainmob))
				occupant.forceMove(mmi)
			occupant.canmove = FALSE
		if(custom_cursor)
			occupant.client.mouse_pointer_icon = initial(occupant.client.mouse_pointer_icon)
		remove_actions()
		occupant = null
		icon_state = initial(icon_state) + "-open"
		set_dir(entry_direction)
		return TRUE
	return FALSE