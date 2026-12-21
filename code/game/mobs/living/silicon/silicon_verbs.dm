/*
 * Silicon Verbs
 *
 * These are verbs common to all silicon types unless explicitly removed.
 */
GLOBAL_GLOBL_LIST_INIT(silicon_verbs_default, list(
	/mob/living/silicon/verb/show_station_manifest,
	/mob/living/silicon/verb/set_sensor_augmentation,
	/mob/living/silicon/verb/show_laws_verb
))

/mob/living/silicon/proc/add_silicon_verbs()
	verbs |= GLOBL.silicon_verbs_default
	if(!on_station_network) // These use the station's own records.
		verbs.Remove(/mob/living/silicon/verb/show_station_manifest, /mob/living/silicon/verb/set_sensor_augmentation)

/mob/living/silicon/proc/remove_silicon_verbs()
	verbs.Remove(GLOBL.silicon_verbs_default)

/*
 * Show Alerts
 */
// AI
/mob/living/silicon/ai/verb/ai_alerts()
	set category = PANEL_SILICON_COMMANDS
	set name = "Show Alerts"

	show_alerts()

// Robot
/mob/living/silicon/robot/verb/robot_alerts()
	set category = PANEL_SILICON_COMMANDS
	set name = "Show Alerts"

	show_alerts()

/*
 * Show Station Manifest
 *
 * This verb lets silicons see the station's manifest.
 */
/mob/living/silicon/verb/show_station_manifest()
	set category = PANEL_SILICON_COMMANDS
	set name = "Show Station Manifest"

	GLOBL.data_core.show_manifest_to(usr, TRUE)

/*
 * Set Sensor Augmentation
 *
 * Medical/Security HUD controller for silicons.
 */
/mob/living/silicon/verb/set_sensor_augmentation()
	set category = PANEL_SILICON_COMMANDS
	set name = "Set Sensor Augmentation"
	set desc = "Augment visual feed with internal sensor overlays."

	var/sensor_type = input(src, "Please select sensor type.", "Sensor Integration", null) in list("Security", "Medical", "Disable")
	switch(sensor_type)
		if("Security")
			sensor_mode = SILICON_HUD_SECURITY
			to_chat(src, SPAN_NOTICE("Security records overlay enabled."))
		if("Medical")
			sensor_mode = SILICON_HUD_MEDICAL
			to_chat(src, SPAN_NOTICE("Life signs monitor overlay enabled."))
		if("Disable")
			sensor_mode = 0
			to_chat(src, "Sensor augmentations disabled.")

/*
 * Show Laws
 */
/mob/living/silicon/verb/show_laws_verb()
	set category = PANEL_SILICON_COMMANDS
	set name = "Show Laws"

	show_laws()

/*
 * State Laws
 */
/mob/living/silicon/verb/state_laws_verb() // Gives you a link-driven interface for deciding what laws the state_laws() proc will share with the crew. --NeoFite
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