/mob/living/silicon/robot/New(loc, new_frame_type)
	if(isnotnull(new_frame_type))
		frame_type = new_frame_type
	if(frame_type::can_hover)
		set_up_flying()
	. = ..()

	wires = new /datum/wires/robot(src)

	spark_system = new /datum/effect/system/spark_spread()
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

	ident = get_new_ident()

	laws = new default_law_type()
	if(should_link_to_ai())
		set_connected_ai(select_active_ai_with_fewest_borgs())
		lawsync()

	if(isnull(radio))
		radio = new /obj/item/radio/borg(src)
	if(!scrambledcodes && isnull(camera))
		create_camera()

	transform_to_model(starting_model_type)
	updateicon()

	if(isnull(cell))
		cell = new starting_cell_type(src)
	create_components()
	update_hovering()

	create_hud_images("hudhealth100")

	play_startup_sound()

// Returns the number that we're given when we're created.
/mob/living/silicon/robot/proc/get_new_ident()
	return rand(1, 999)

// Returns TRUE if we should be linked to an AI when we're created.
/mob/living/silicon/robot/proc/should_link_to_ai()
	return lawupdate

// Links us to an AI instead of any that we already have, or just unlinks us if it's null.
/mob/living/silicon/robot/proc/set_connected_ai(mob/living/silicon/ai/new_ai)
	connected_ai?.connected_robots.Remove(src)
	connected_ai = new_ai
	connected_ai?.connected_robots.Add(src)

// Returns TRUE if we're shown on, and can be controlled by, robotics consoles.
/mob/living/silicon/robot/proc/is_on_robotics_console()
	return !scrambledcodes

// Returns TRUE if the robotics console shows us. It can only control us if we're on it too.
/mob/living/silicon/robot/proc/is_listed_on_robotics_console()
	return is_on_robotics_console()

// Creates the camera which lets other people see what we're seeing.
/mob/living/silicon/robot/proc/create_camera()
	camera = new /obj/machinery/camera(src)
	camera.c_tag = real_name
	camera.network = list("SS13", "Robots")
	if(wires.IsIndexCut(BORG_WIRE_CAMERA))
		camera.status = 0

// Creates all of our components and installs their parts.
/mob/living/silicon/robot/proc/create_components()
	initialize_components()
	for(var/component_name in components)
		var/datum/robot_component/component = components[component_name]
		component.installed = ROBOT_COMPONENT_INSTALLED
		var/part_type = get_starting_part_type(component_name)
		component.wrapped = isnotnull(part_type) ? new part_type() : cell // Only the power cell has no external type.
		component.get_part()?.on_fit(src)

// Plays the sound which is heard when we're created.
/mob/living/silicon/robot/proc/play_startup_sound()
	playsound(loc, 'sound/voice/liveagain.ogg', 75, 1)

//If there's an MMI in the robot, have it ejected when the mob goes away. --NEO
//Improved /N
/mob/living/silicon/robot/Destroy()
	shell_controller?.return_from_shell("The connection to your [shell_noun] has been lost!")
	if(isnotnull(mmi) && isnotnull(mind)) // Safety for when a cyborg gets dust()ed. Or there is no MMI inside.
		var/turf/T = GET_TURF(src) // To hopefully prevent run time errors.
		if(isnotnull(T))
			mmi.forceMove(T)
		if(isnotnull(mmi.brainmob))
			mind.transfer_to(mmi.brainmob)
		else
			to_chat(src, SPAN_DANGER("Oops! Something went very wrong, your MMI was unable to receive your mind. You have been ghosted. Please make a bug report so we can fix this bug."))
			ghostize()
			// ERROR("A borg has been destroyed, but its MMI lacked a brainmob, so the mind could not be transferred. Player: [ckey].")
		mmi = null
	set_connected_ai(null)
	for(var/component_name in components)
		var/datum/robot_component/component = components[component_name]
		var/obj/item/robot_part/component/part = component.get_part()
		if(isnotnull(part))
			component.remove()
			qdel(part)
	return ..()

// this function shows information about the malf_ai gameplay type in the status screen
/mob/living/silicon/robot/show_malf_ai()
	. = ..()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(connected_ai?.get_active_body().mind?.has_special_role(/decl/special_role/malf_ai))
		if(length(malf_role.hacked_apcs) >= malf_role.apcs_needed)
			stat(null, "Time until station control secured: [malf_role.get_takeover_time()] seconds")
	else if(malf_role.takeover_declared)
		stat(null, "Time left: [malf_role.get_takeover_time()]")
	return FALSE

// update the status screen display
/mob/living/silicon/robot/Stat()
	. = ..()
	statpanel(PANEL_STATUS)
	if(client.statpanel == PANEL_STATUS)
		show_cell_power()
		show_jetpack_pressure()

/mob/living/silicon/robot/meteorhit(obj/O)
	visible_message(SPAN_DANGER("[src] has been hit by [O]!"))
	if(health > 0)
		adjustBruteLoss(30)
		if((O.icon_state == "flaming"))
			adjustFireLoss(40)
		updatehealth()

/mob/living/silicon/robot/bullet_act(obj/projectile/proj)
	..(proj)
	if(prob(75) && proj.damage > 0)
		spark_system.start()
	return 2

/mob/living/silicon/robot/triggerAlarm(class, area/A, list/cameralist, source)
	if(stat == DEAD)
		return
	. = ..()

/mob/living/silicon/robot/cancelAlarm(class, area/A, obj/origin)
	var/has_alarm = ..()

	if(!has_alarm)
		queueAlarm("--- [class] alarm in [A.name] has been cleared.", class, 0)
//		if (viewalerts) show_alerts()
	return has_alarm

// Call when target overlay should be added/removed.
/mob/living/silicon/robot/update_targeted()
	if(!targeted_by && target_locked)
		qdel(target_locked)
	updateicon()
	if(targeted_by && target_locked)
		add_overlay(target_locked)

// setup the PDA and its name
/mob/living/silicon/robot/proc/setup_PDA()
	if(isnull(rbPDA))
		rbPDA = new /obj/item/pda/ai(src)
	rbPDA.set_name_and_job(custom_name, "[model.display_name] [braintype]")

/mob/living/silicon/robot/proc/updatename()
	if(is_shell)
		braintype = initial(braintype)
	else if(istype(mmi, /obj/item/mmi/digital/positronic))
		braintype = "Android"
	else if(istype(mmi, /obj/item/mmi/digital/robot))
		braintype = "Robot"
	else
		braintype = "Cyborg"

	var/changed_name = ""
	if(custom_name)
		changed_name = custom_name
	else if(isnotnull(shell_controller))
		changed_name = "[shell_controller.real_name] Shell-[num2text(ident)]"
	else
		changed_name = "[model.display_name] [braintype]-[num2text(ident)]"
	notify_ai(3, real_name, changed_name)
	real_name = changed_name
	name = real_name

	// if we've changed our name, we also need to update the display name for our PDA
	setup_PDA()

	//We also need to update name of internal camera.
	if(isnotnull(camera))
		camera.c_tag = changed_name

	if(!custom_sprite && check_custom_sprite("-") && icon_state == "robot")
		icon_state = "[ckey]-Standard"

// this function displays jetpack pressure in the stat panel
/mob/living/silicon/robot/proc/show_jetpack_pressure()
	// if you have a jetpack, show the internal tank pressure
	var/obj/item/tank/jetpack/current_jetpack = installed_jetpack()
	if(isnotnull(current_jetpack))
		stat("Internal Atmosphere Info", current_jetpack.name)
		stat("Tank Pressure", current_jetpack.air_contents.return_pressure())

// this function returns the robots jetpack, if one is installed
/mob/living/silicon/robot/proc/installed_jetpack()
	RETURN_TYPE(/obj/item/tank/jetpack)

	if(isnotnull(model))
		return (locate(/obj/item/tank/jetpack) in model.modules)
	return null

// this function displays the cyborgs current cell charge in the stat panel
/mob/living/silicon/robot/proc/show_cell_power()
	if(isnotnull(cell))
		stat(null, "Charge Left: [cell.charge]/[cell.maxcharge]")
	else
		stat(null, "No Cell Inserted!")

/mob/living/silicon/robot/proc/radio_menu()
	radio.interact(src) // Just use the radio's Topic() instead of bullshit special-snowflake code.

/mob/living/silicon/robot/proc/self_destruct()
	gib()

// Tells our AI about something that's happened to us.
/mob/living/silicon/robot/proc/notify_ai(notify_type, old_name = "", new_name = "")
	if(isnull(connected_ai) || is_shell || !is_on_robotics_console())
		return
	if(notify_type != 1 && isnull(mind)) // We're still being set up, so it'll be told about us once we're finished.
		return
	if(notify_type == 3 && old_name == new_name)
		return

	var/mob/living/silicon/listener = connected_ai.get_active_body()

	switch(notify_type)
		if(1) // New Cyborg
			to_chat(listener, "<br><br>[SPAN_NOTICE("NOTICE - New cyborg connection detected: <a href='byond://?src=\ref[connected_ai];track2=\ref[connected_ai];track=\ref[src]'>[name]</a>")]<br>")
		if(2) // New Module
			to_chat(listener, "<br><br>[SPAN_NOTICE("NOTICE - Cyborg module change detected: [name] has loaded the [model.display_name] model.")]<br>")
		if(3) // New Name
			to_chat(listener, "<br><br>[SPAN_NOTICE("NOTICE - Cyborg reclassification detected: [old_name] is now designated as [new_name].")]<br>")