/*
 * Area
 *
 * This file is a mass merge of area.dm, areas.dm and lighting_area.dm.
 *
 * This folder contains a list of definitions for all the areas in your station.
 *
 * Areas are organised into files by category or descriptor, and the format for adding new areas is as follows:
 *	/area/CATEGORY/OR/DESCRIPTOR/NAME	(you can make as many subdivisions as you want)
 *		name = "NICE NAME"			(not required but makes things really nice)
 *		icon = "ICON FILENAME"		(defaults to areas.dmi)
 *		icon_state = "NAME OF ICON"	(defaults to "unknown" (blank))
 *		requires_power = FALSE		(defaults to TRUE)
 *
 * I love places that make you realise how tiny you and your problems are. ~ Anonymous
*/
/area
	name = "Unknown"
	icon = 'icons/turf/areas.dmi'
	icon_state = "unknown"
	plane = DEFAULT_PLANE
	layer = DEFAULT_AREA_LAYER
	mouse_opacity = FALSE
	level = null

	/*
	 * Unique ID
	 */
	VAR_PRIVATE/static/_static_uid = 0
	var/uid

	/*
	 * Misc
	 */
	// Stores area-specific bitflag values.
	// Overridden on subtypes or manipulated with *_AREA_FLAGS(AREA, FLAGS) macros.
	var/area_flags
	// The base turf type of the area, which can be used to override the z-level's base turf.
	var/turf/base_turf
	// The list containing all turfs in the area, or null for space. Use get_area_turfs() if the area could be either.
	var/list/turf/turf_list = list()
	// The list containing all machines in the area.
	var/list/obj/machinery/machines_list = list()
	var/list/doors_list = list() // Added by Strumpetplaya - Alarm Change - Contains a list of doors adjacent to this area.

	/*
	 * Alerts / Alarms
	 */
	var/power_alarm = 1
	var/atmos_alarm = 0
	var/air_doors_activated = FALSE
	var/fire_alarm = FALSE
	var/evac_alarm = FALSE
	var/party_alarm = FALSE
	var/destruct_alarm = FALSE // Added this to make use of unused sprites. -Frenjo

	/*
	 * Power
	 */
	var/requires_power = TRUE
	// If set to TRUE, APCs and some other power-dependent objects can't be built here.
	var/always_unpowered = FALSE
	var/obj/machinery/power/apc/apc = null
	var/alist/power_channels = alist(EQUIP = TRUE, LIGHT = TRUE, ENVIRON = TRUE)
	// The total power that this area's machines constantly use, see power_use_change().
	var/alist/power_used = alist(EQUIP = 0, LIGHT = 0, ENVIRON = 0)
	// Any extra power used since the APC last processed, this gets cleared every time.
	var/alist/power_used_oneoff = alist(EQUIP = 0, LIGHT = 0, ENVIRON = 0)

	/*
	 * Light Switch / Gravity
	 */
	var/lightswitch = TRUE
	var/has_gravity = TRUE

	/*
	 * Ambience
	 */
	var/list/ambience = list(
		'sound/ambience/general/ambigen1.ogg',
		'sound/ambience/general/ambigen3.ogg',
		'sound/ambience/general/ambigen4.ogg',
		'sound/ambience/general/ambigen5.ogg',
		'sound/ambience/general/ambigen6.ogg',
		'sound/ambience/general/ambigen7.ogg',
		'sound/ambience/general/ambigen8.ogg',
		'sound/ambience/general/ambigen9.ogg',
		'sound/ambience/general/ambigen10.ogg',
		'sound/ambience/general/ambigen11.ogg',
		'sound/ambience/general/ambigen12.ogg',
		'sound/ambience/general/ambigen14.ogg'
	)

/area/New()
	icon_state = ""
	uid = ++_static_uid

	. = ..()
	GLOBL.area_list.Add(src)

/area/initialise()
	. = ..()
	if(!requires_power || isnull(apc))
		for(var/channel in power_channels)	//rastaf0
			power_channels[channel] = FALSE
	power_change()		// all machines set to current power level, also updates lighting icon

/area/proc/updateicon()
	if((fire_alarm || evac_alarm || party_alarm || destruct_alarm) && (!requires_power ? !requires_power : power_channels[ENVIRON]))
		if(fire_alarm && !evac_alarm && !party_alarm && !destruct_alarm)
			icon_state = "blue"
		else if(atmos_alarm && !fire_alarm && !evac_alarm && !party_alarm && !destruct_alarm)
			icon_state = "bluenew"
		else if(evac_alarm && !fire_alarm && !party_alarm && !destruct_alarm)
			icon_state = "red"
		else if(party_alarm && !fire_alarm && !evac_alarm && !destruct_alarm)
			icon_state = "party"
		else if(destruct_alarm && !fire_alarm && !party_alarm)
			icon_state = "_rednew"
		else
			icon_state = "blue-red"
	else
	//	new lighting behaviour with obj lights
		icon_state = null

/area/Entered(A)
	var/musVolume = 25
	var/sound = 'sound/ambience/general/ambigen1.ogg'

	if(!isliving(A))
		return

	var/mob/living/L = A
	if(isnull(L.ckey))
		return

	if(isnull(L.lastarea))
		L.lastarea = GET_AREA(L)
	var/area/newarea = GET_AREA(L)
	var/area/oldarea = L.lastarea
	if(!oldarea.has_gravity && newarea.has_gravity && IS_RUNNING(L)) // Being ready when you change areas gives you a chance to avoid falling all together.
		L.thunk()

	L.lastarea = newarea

	// Ambience goes down here -- make sure to list each area seperately for ease of adding things in later, thanks!
	// Note: areas adjacent to each other should have the same sounds to prevent cutoff when possible.- LastyScratch
	if(isnull(L?.client) || !(L.client.prefs.toggles & SOUND_AMBIENCE))
		return

	if(!L.client.ambience_playing)
		L.client.ambience_playing = TRUE
		SOUND_TO(L, sound('sound/ambience/shipambience.ogg', repeat = TRUE, wait = FALSE, channel = 2, volume = 35))

	if(length(ambience) && prob(35))
		sound = pick(ambience)

		if(world.time > L.client.played + 600)
			SOUND_TO(L, sound(sound, repeat = FALSE, wait = FALSE, channel = 1, volume = musVolume))
			L.client.played = world.time

/area/proc/set_gravity(new_gravity = FALSE)
	has_gravity = new_gravity
	if(!new_gravity)
		return
	for(var/mob/living/carbon/human/M in src)
		M.thunk()