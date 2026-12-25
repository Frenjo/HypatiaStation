/*
 * Silicon Verbs
 *
 * AIs have buttons for everything apart from Show Laws, and robots have a panel for all of it. Anything else needs verbs for the rest.
 */
/mob/living/silicon/proc/get_silicon_verbs()
	RETURN_TYPE(/list)

	return list(/mob/living/silicon/proc/show_laws_verb)

/mob/living/silicon/robot/get_silicon_verbs()
	return list()

/mob/living/silicon/pai/get_silicon_verbs()
	return ..() + list(
		/mob/living/silicon/proc/show_station_manifest,
		/mob/living/silicon/proc/set_sensor_augmentation,
		/mob/living/silicon/proc/state_laws_verb
	)

/mob/living/silicon/hivebot_mainframe/get_silicon_verbs()
	return ..() + /mob/living/silicon/proc/state_laws_verb

/mob/living/silicon/proc/add_silicon_verbs()
	verbs |= get_silicon_verbs()

/mob/living/silicon/proc/remove_silicon_verbs()
	verbs.Remove(get_silicon_verbs())

/*
 * Show Station Manifest
 *
 * This verb lets silicons see the station's manifest.
 */
/mob/living/silicon/proc/show_station_manifest()
	set category = PANEL_SILICON_COMMANDS
	set name = "Show Station Manifest"

	GLOBL.data_core.show_manifest_to(usr, TRUE)

/*
 * Set Sensor Augmentation
 *
 * Medical/Security HUD controller for silicons.
 */
/mob/living/silicon/proc/set_sensor_augmentation()
	set category = PANEL_SILICON_COMMANDS
	set name = "Set Sensor Augmentation"
	set desc = "Augment visual feed with internal sensor overlays."

	var/sensor_type = input(src, "Please select sensor type.", "Sensor Integration", null) in list("Security", "Medical", "Disable")
	switch(sensor_type)
		if("Security")
			set_sensor_mode(SILICON_HUD_SECURITY)
		if("Medical")
			set_sensor_mode(SILICON_HUD_MEDICAL)
		if("Disable")
			set_sensor_mode(0)

/mob/living/silicon/proc/set_sensor_mode(new_mode)
	sensor_mode = new_mode
	switch(sensor_mode)
		if(SILICON_HUD_SECURITY)
			to_chat(src, SPAN_NOTICE("Security records overlay enabled."))
		if(SILICON_HUD_MEDICAL)
			to_chat(src, SPAN_NOTICE("Life signs monitor overlay enabled."))
		else
			to_chat(src, "Sensor augmentations disabled.")

/*
 * Show Laws
 */
/mob/living/silicon/proc/show_laws_verb()
	set category = PANEL_SILICON_COMMANDS
	set name = "Show Laws"

	show_laws()

/*
 * State Laws
 */
/mob/living/silicon/proc/state_laws_verb() // Gives you a link-driven interface for deciding what laws the state_laws() proc will share with the crew. --NeoFite
	set category = PANEL_SILICON_COMMANDS
	set name = "State Laws"

	var/list = "<b>Which laws do you want to include when stating them for the crew?</b><br><br>"

	if(isnotnull(laws.zeroth))
		// Given Law 0's usual nature, it defaults to NOT getting reported. --NeoFite
		list += {"<A href='byond://?src=\ref[src];lawc=0'>[get_law_check(lawcheck, 1, "No")] 0:</A> [laws.zeroth]<BR>"}

	for(var/index in 1 to length(laws.ion))
		var/law = laws.ion[index]
		if(length(law) > 0)
			list += {"<A href='byond://?src=\ref[src];lawi=[index]'>[get_law_check(ioncheck, index)] [ionnum()]:</A> [law]<BR>"}

	var/number = 1
	for(var/index in 1 to length(laws.inherent))
		var/law = laws.inherent[index]
		if(length(law) > 0)
			list += {"<A href='byond://?src=\ref[src];lawc=[number]'>[get_law_check(lawcheck, number + 1)] [number]:</A> [law]<BR>"}
			number++

	for(var/index in 1 to length(laws.supplied))
		var/law = laws.supplied[index]
		if(length(law) > 0)
			list += {"<A href='byond://?src=\ref[src];lawc=[number]'>[get_law_check(lawcheck, number + 1)] [number]:</A> [law]<BR>"}
			number++
	list += {"<br><br><A href='byond://?src=\ref[src];laws=1'>State Laws</A>"}
	SHOW_BROWSER(usr, list, "window=laws")