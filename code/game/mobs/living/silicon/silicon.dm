/mob/living/silicon
	gender = NEUTER
	voice_name = "synthesized voice"

	immune_to_ssd = TRUE

	var/syndicate = 0
	var/datum/ai_laws/laws = null	//Now... THEY ALL CAN ALL HAVE LAWS
	var/default_law_type = BASE_LAW_TYPE // The type of laws that this starts with.

	var/alist/hud_list
	var/list/speech_synthesizer_langs //which languages can be vocalized by the speech synthesizer

	var/obj/item/radio/radio = null // What we talk into when using a radio key.
	var/local_transmit //If set, can only speak to others of the same type within a short range.

	var/custom_sprite = FALSE // Whether we're using a sprite from config/custom_sprites.txt.

	var/on_station_network = TRUE // Whether we get the station's alarms, records and shuttle times. Robots need a working link to use robot talk, but the rest of us just need this.

	var/mob/living/silicon/robot/deployed_shell = null // The shell that our player is remotely controlling, if any.
	var/release_icon_state = "ai_core" // The picture on the button which brings our player back from a shell.

	var/sensor_mode = 0 //Determines the current HUD.

	// Whether each law is "Yes" or "No" for being stated, which is read with get_law_check().
	var/list/lawcheck = list() // Starts from law zero, so this is always one ahead of the law's number.
	var/list/ioncheck = list()

/mob/living/silicon/New()
	LAZYINITALIST(hud_list)
	speech_synthesizer_langs = list()
	. = ..()
	add_silicon_verbs()

// Returns the body that our player is using, which is different from us while they're controlling a shell.
/mob/living/silicon/proc/get_active_body()
	RETURN_TYPE(/mob/living/silicon)

	return deployed_shell || src

// Returns TRUE if we're allowed to use something that requires access.
// This is only called by /atom/movable/proc/allowed(), so use that to check somebody's access instead.
/mob/living/silicon/proc/can_access(atom/movable/thing)
	return TRUE // Most silicons are trusted with the whole station.

// Returns TRUE if we can use an airlock's AI panel.
/mob/living/silicon/proc/can_control_airlock(obj/machinery/door/airlock/airlock)
	return TRUE

// Warns every AI that something's being hacked, and which area it's in.
/proc/warn_ais_of_hacking(atom/location)
	var/turf/place = GET_TURF(location)
	if(isnotnull(place?.loc))
		alert_ais(SPAN_DANGER("Network Alert: Brute-force encryption crack in progress in [place.loc]."))
	else
		alert_ais(SPAN_DANGER("Network Alert: Brute-force encryption crack in progress. Unable to pinpoint location."))

// Tells every AI something, in whichever body it's using.
/proc/alert_ais(message)
	for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
		to_chat(ai.get_active_body(), message)

// Returns TRUE if we have a player, whether they're in this body or controlling a shell.
/mob/living/silicon/proc/has_player()
	return isnotnull(get_active_body().client)

// Returns every silicon on the station's network which has a player, including those whose player is controlling a shell.
/proc/get_player_silicons()
	RETURN_TYPE(/list/mob/living/silicon)

	. = list()
	for(var/mob/living/silicon/player in GLOBL.player_list)
		if(!player.on_station_network)
			continue
		var/mob/living/silicon/robot/shell = player
		if(istype(shell) && isnotnull(shell.shell_controller))
			. += shell.shell_controller // This is the player's own body.
		else
			. += player

// Creates all of the images which are shown to people with HUDs.
/mob/living/silicon/proc/create_hud_images(status_icon_state = "hudblank")
	var/static/list/blank_huds = list(
		HEALTH_HUD, ID_HUD, WANTED_HUD, IMPSHIELD_HUD, IMPLOYAL_HUD,
		IMPCHEM_HUD, IMPTRACK_HUD, SPECIALROLE_HUD
	)
	for(var/hud_index in blank_huds)
		hud_list[hud_index] = image('icons/hud/hud.dmi', src, "hudblank")
	hud_list[STATUS_HUD] = image('icons/hud/hud.dmi', src, status_icon_state)

// Switches us to the custom sprites if our player has one for our current name.
// Every line in the file is a ckey and then a name, with a separator between them.
/mob/living/silicon/proc/check_custom_sprite(separator)
	for(var/line in splittext(file2text("config/custom_sprites.txt"), "\n"))
		var/list/entry = splittext(line, separator)
		if(length(entry) < 2)
			continue
		if(trim(entry[1]) == ckey && trim(entry[2]) == real_name)
			custom_sprite = TRUE
			icon = 'icons/mob/silicon/custom-synthetic.dmi'
	return custom_sprite

/mob/living/silicon/drop_item()
	return

/mob/living/silicon/restrained()
	return FALSE

/mob/living/silicon/emp_act(severity)
	switch(severity)
		if(1)
			take_organ_damage(20)
			Stun(rand(5, 10))
		if(2)
			take_organ_damage(10)
			Stun(rand(1, 5))
	flash_screen("noise")
	to_chat(src, SPAN_DANGER("*BZZZT*"))
	to_chat(src, SPAN_WARNING("Warning: Electromagnetic pulse detected."))
	..()

/mob/living/silicon/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/advanced_tool_user, /decl/trait/literate)
	return innate_traits

/mob/living/silicon/blob_act()
	if(stat != DEAD)
		adjustBruteLoss(60)
		updatehealth()
		return TRUE
	return FALSE

/mob/living/silicon/bullet_act(obj/projectile/bullet)
	switch(bullet.damage_type)
		if(BRUTE)
			adjustBruteLoss(bullet.damage)
		if(BURN)
			adjustFireLoss(bullet.damage)
	bullet.on_hit(src, 2)

	updatehealth()
	return 2

/mob/living/silicon/apply_effect(effect = 0, effecttype = STUN, blocked = 0)
	return FALSE//The only effect that can hit them atm is flashes and they still directly edit so this works for now
/*
	if(!effect || (blocked >= 2))	return 0
	switch(effecttype)
		if(STUN)
			stunned = max(stunned,(effect/(blocked+1)))
		if(WEAKEN)
			weakened = max(weakened,(effect/(blocked+1)))
		if(PARALYZE)
			paralysis = max(paralysis,(effect/(blocked+1)))
		if(IRRADIATE)
			radiation += min((effect - (effect*getarmor(null, "rad"))), 0)//Rads auto check armor
		if(STUTTER)
			stuttering = max(stuttering,(effect/(blocked+1)))
		if(EYE_BLUR)
			eye_blurry = max(eye_blurry,(effect/(blocked+1)))
		if(DROWSY)
			drowsyness = max(drowsyness,(effect/(blocked+1)))
	updatehealth()
	return 1*/

/mob/living/silicon/ex_act(severity)
	if(!blinded)
		flash_screen()

	switch(severity)
		if(EX_ACT_DEVASTATING)
			if(stat != DEAD)
				adjustBruteLoss(100)
				adjustFireLoss(100)
				if(!anchored)
					gib()
		if(EX_ACT_HEAVY)
			if(stat != DEAD)
				adjustBruteLoss(60)
				adjustFireLoss(60)
		if(EX_ACT_LIGHT)
			if(stat != DEAD)
				adjustBruteLoss(30)

	updatehealth()

// This adds the basic clock, shuttle recall timer, and malf_ai info to all silicon lifeforms
/mob/living/silicon/Stat()
	. = ..()
	statpanel(PANEL_STATUS)
	if(client.statpanel == PANEL_STATUS)
		show_station_time()
		if(on_station_network)
			show_emergency_shuttle_eta()
		show_system_integrity()
		if(on_station_network)
			show_malf_ai()

//Silicon mob language procs
/mob/living/silicon/can_speak(decl/language/speaking)
	return universal_speak || (speaking in speech_synthesizer_langs)	//need speech synthesizer support to vocalize a language

/mob/living/silicon/add_language(language_type, can_speak = TRUE)
	. = ..(language_type)
	if(. && can_speak)
		speech_synthesizer_langs.Add(GET_DECL_INSTANCE(language_type))

/mob/living/silicon/remove_language(language_type)
	. = ..()
	speech_synthesizer_langs.Remove(GET_DECL_INSTANCE(language_type))

/mob/living/silicon/check_languages()
	set category = PANEL_IC
	set name = "Check Known Languages"
	set src = usr

	var/dat = "<b><font size = 5>Known Languages</font></b><br/><br/>"

	for_no_type_check(var/decl/language/L, languages)
		dat += "<b>[L.name] ([LANGUAGE_PREFIX_KEY][L.key])</b><br/>Speech Synthesizer: <i>[(L in speech_synthesizer_langs)? "YES" : "NOT SUPPORTED"]</i><br/>[L.desc]<br/><br/>"

	SHOW_BROWSER(src, dat, "window=checklanguage")

/mob/living/silicon/binarycheck()
	return on_station_network

/proc/islinked(mob/living/silicon/robot/bot, mob/living/silicon/ai/ai)
	if(!istype(bot) || !istype(ai))
		return FALSE
	if(bot.connected_ai == ai)
		return TRUE
	return FALSE

/mob/living/silicon/proc/damage_mob(brute = 0, fire = 0, tox = 0)
	return

// Returns the health that we have to be below to die.
/mob/living/silicon/proc/get_death_health()
	return CONFIG_GET(/decl/configuration_entry/health_threshold_dead)

// Returns the icon state that our HUD's health display uses while we're alive.
/mob/living/silicon/proc/get_health_icon_state()
	switch(health / maxHealth * 100) // As a percentage, because not everything has 100 health.
		if(100 to INFINITY)
			return "health0"
		if(75 to 100)
			return "health1"
		if(50 to 75)
			return "health2"
		if(25 to 50)
			return "health3"
		if(0 to 25)
			return "health4"
	return health > get_death_health() ? "health5" : "health6"

// this function shows the health of the silicon in the Status panel.
/mob/living/silicon/proc/show_system_integrity()
	if(!stat)
		stat(null, "System integrity: [(health / maxHealth) * 100]%")
	else
		stat(null, "Systems nonfunctional")

// This is a pure virtual function, it should be overwritten by all subclasses
/mob/living/silicon/proc/show_malf_ai()
	return FALSE

// this function displays the station time in the status panel
/mob/living/silicon/proc/show_station_time()
	stat(null, "Station Time: [worldtime2text()]")

// this function displays the shuttles ETA in the status panel if the shuttle has been called
/mob/living/silicon/proc/show_emergency_shuttle_eta()
	if(global.PCemergency.departure_held)
		stat(null, "ETD-HELD")
		return

	if(global.PCemergency.online() && !global.PCemergency.returned())
		var/timeleft = global.PCemergency.estimate_arrival_time()
		if(timeleft)
			stat(null, "ETA-[(timeleft / 60) % 60]:[add_zero(num2text(timeleft % 60), 2)]")