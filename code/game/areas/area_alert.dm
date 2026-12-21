/*
 * Alert-related /area procs
 */

#define ALERT_POWER 1
#define ALERT_ATMOS 2
#define ALERT_FIRE 3
#define ALERT_EVAC 4
#define ALERT_PARTY 5
#define ALERT_DESTRUCT 6

/area/proc/trigger_alert(alert_type, level = null, obj/source = null)
	switch(alert_type)
		if(ALERT_POWER)
			if(isnull(level) || level == power_alarm)
				return FALSE
			power_alert(level, source)

		if(ALERT_ATMOS)
			if(level == atmos_alarm)
				return FALSE
			atmos_alert(level)

		if(ALERT_FIRE)
			if(fire_alarm)
				return FALSE
			fire_alert()

		if(ALERT_EVAC)
			if(evac_alarm)
				return FALSE
			evac_alarm = TRUE
			updateicon()

		if(ALERT_PARTY)
			if(party_alarm)
				return FALSE
			party_alarm = TRUE
			updateicon()
			mouse_opacity = FALSE

		if(ALERT_DESTRUCT)
			if(destruct_alarm)
				return FALSE
			destruct_alarm = TRUE
			updateicon()

	return TRUE

// Power
/area/proc/power_alert(state, obj/source)
	PRIVATE_PROC(TRUE)

	power_alarm = state
	if(!istype(source)) // Only report power alarms on the z-level where the source is located.
		return

	var/list/cameras = list()
	for(var/obj/machinery/camera/C in machines_list)
		cameras.Add(C)
		if(state == 1)
			C.network.Remove("Power Alarms")
		else
			C.network.Add("Power Alarms")
	for_no_type_check(var/mob/living/silicon/aiPlayer, get_player_silicons())
		if(aiPlayer.z == source.z)
			if(state == 1)
				aiPlayer.cancelAlarm("Power", src, source)
			else
				aiPlayer.triggerAlarm("Power", src, cameras, source)
	FOR_MACHINES_TYPED(computer, /obj/machinery/computer/station_alert)
		if(computer.z == source.z)
			if(state == 1)
				computer.cancelAlarm("Power", src, source)
			else
				computer.triggerAlarm("Power", src, cameras, source)

/area/proc/atmos_alert(danger_level)
	PRIVATE_PROC(TRUE)

	if(danger_level == 2)
		var/list/cameras = list()
		for(var/obj/machinery/camera/C in machines_list)
			cameras.Add(C)
			C.network.Add("Atmosphere Alarms")
		for_no_type_check(var/mob/living/silicon/aiPlayer, get_player_silicons())
			aiPlayer.triggerAlarm("Atmosphere", src, cameras, src)
		FOR_MACHINES_TYPED(computer, /obj/machinery/computer/station_alert)
			computer.triggerAlarm("Atmosphere", src, cameras, src)
	else if(atmos_alarm == 2)
		for(var/obj/machinery/camera/C in machines_list)
			C.network.Remove("Atmosphere Alarms")
		for_no_type_check(var/mob/living/silicon/aiPlayer, get_player_silicons())
			aiPlayer.cancelAlarm("Atmosphere", src, src)
		FOR_MACHINES_TYPED(computer, /obj/machinery/computer/station_alert)
			computer.cancelAlarm("Atmosphere", src, src)
	atmos_alarm = danger_level

/area/proc/fire_alert()
	PRIVATE_PROC(TRUE)

	fire_alarm = TRUE
	updateicon()
	mouse_opacity = FALSE
	for(var/obj/machinery/door/firedoor/D in doors_list)
		if(!D.blocked)
			if(D.operating)
				D.nextstate = DOOR_CLOSED
			else if(!D.density)
				spawn()
					D.close()
	var/list/cameras = list()
	for(var/obj/machinery/camera/C in machines_list)
		cameras.Add(C)
		C.network.Add("Fire Alarms")
	for(var/mob/living/silicon/ai/aiPlayer in get_player_silicons())
		aiPlayer.triggerAlarm("Fire", src, cameras, src)
	FOR_MACHINES_TYPED(computer, /obj/machinery/computer/station_alert)
		computer.triggerAlarm("Fire", src, cameras, src)

/area/proc/reset_alert(alert_type)
	switch(alert_type)
		if(ALERT_FIRE)
			if(!fire_alarm)
				return FALSE
			fire_reset()

		if(ALERT_EVAC)
			if(!evac_alarm)
				return FALSE
			evac_alarm = FALSE
			updateicon()

		if(ALERT_PARTY)
			if(!party_alarm)
				return FALSE
			party_alarm = FALSE
			mouse_opacity = FALSE
			updateicon()
			for(var/obj/machinery/door/firedoor/D in doors_list)
				if(!D.blocked)
					if(D.operating)
						D.nextstate = OPEN
					else if(D.density)
						spawn()
							D.open()

		if(ALERT_DESTRUCT)
			if(!destruct_alarm)
				return FALSE
			destruct_alarm = FALSE
			updateicon()

	return TRUE

/area/proc/fire_reset()
	PRIVATE_PROC(TRUE)

	fire_alarm = FALSE
	mouse_opacity = FALSE
	updateicon()
	for(var/obj/machinery/door/firedoor/D in doors_list)
		if(!D.blocked)
			if(D.operating)
				D.nextstate = OPEN
			else if(D.density)
				spawn()
					D.open()
	for(var/obj/machinery/camera/C in machines_list)
		C.network.Remove("Fire Alarms")
	for(var/mob/living/silicon/ai/aiPlayer in get_player_silicons())
		aiPlayer.cancelAlarm("Fire", src, src)
	FOR_MACHINES_TYPED(computer, /obj/machinery/computer/station_alert)
		computer.cancelAlarm("Fire", src, src)