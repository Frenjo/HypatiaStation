/obj/machinery/computer/crew
	name = "crew monitoring computer"
	desc = "Used to monitor active health sensors built into most of the crew's uniforms."
	icon_state = "crew"
	board_path = /obj/item/circuitboard/crew

	power_usage = alist(
		USE_POWER_IDLE = 250,
		USE_POWER_ACTIVE = 500
	)

	light_color = "#315ab4"

/obj/machinery/computer/crew/attack_ai(mob/user)
	attack_hand(user)
	ui_interact(user)

/obj/machinery/computer/crew/attack_hand(mob/user)
	add_fingerprint(user)
	if(stat & (BROKEN|NOPOWER))
		return
	ui_interact(user)

/obj/machinery/computer/crew/update_icon()
	if(stat & BROKEN)
		icon_state = "crewb"
	else
		if(stat & NOPOWER)
			src.icon_state = "c_unpowered"
			stat |= NOPOWER
		else
			icon_state = initial(icon_state)
			stat &= ~NOPOWER

/obj/machinery/computer/crew/Topic(href, href_list)
	if(..())
		return
	if(isremotelevel(z))
		to_chat(usr, SPAN_WARNING("<b>Unable to establish a connection</b>: ") + "\black You're too far away from the station!")
		return FALSE
	if(href_list["update"])
		src.updateDialog()
		return TRUE

/obj/machinery/computer/crew/interact(mob/user)
	ui_interact(user)

/obj/machinery/computer/crew/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	if(stat & (BROKEN|NOPOWER))
		return
	user.set_machine(src)
	open_crew_monitor(user, src, z, ui_key, ui)

/*
 * Crew Monitor
 *
 * Opens or updates the window which lists everybody on the provided Z-level whose suit sensors are on.
 * The source is whatever the window belongs to, which its ui_interact() should call this from.
 */
/proc/open_crew_monitor(mob/user, datum/source, z_level, ui_key, datum/nanoui/ui)
	var/alist/data = alist("crewmembers" = get_crew_monitor_data(z_level))
	ui = global.PCnanoui.try_update_ui(user, source, ui_key, ui, data)
	if(isnull(ui))
		ui = new /datum/nanoui(user, source, ui_key, "crew_monitor.tmpl", "Crew Monitoring Computer", 900, 600)
		ui.set_initial_data(data)
		ui.open()
		ui.set_auto_update()

/proc/get_crew_monitor_data(z_level)
	RETURN_TYPE(/list)

	. = list()
	for(var/mob/living/carbon/human/crewmember in GLOBL.mob_list)
		var/obj/item/clothing/under/uniform = crewmember.wear_uniform
		if(!uniform?.has_sensor || !uniform.sensor_mode)
			continue
		var/turf/position = GET_TURF(crewmember)
		if(position?.z != z_level)
			continue

		var/area/crew_area = GET_AREA(crewmember)
		. += list(alist(
			"sensor_type" = uniform.sensor_mode,
			"dead" = crewmember.stat == DEAD,
			"oxy" = round(crewmember.getOxyLoss(), 1),
			"tox" = round(crewmember.getToxLoss(), 1),
			"fire" = round(crewmember.getFireLoss(), 1),
			"brute" = round(crewmember.getBruteLoss(), 1),
			"name" = isnotnull(crewmember.id_store) ? crewmember.id_store.name : "Unknown",
			"area" = crew_area.name,
			"x" = position.x,
			"y" = position.y
		))
	return sortByKey(., "name")