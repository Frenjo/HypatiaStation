/*
 * Air Alarm Wires
 *
 * ID scanner: Pulsing unlocks the interface for 30 seconds. Cutting locks it and stops IDs unlocking it.
 * Power: Pulsing shorts the alarm for 2 minutes. Cutting shorts it (and may shock) until mended.
 * Syphon: Pulsing sets the alarm to replacement mode. Cutting sets it to panic mode.
 * AI control: Pulsing blocks AI control for a second. Cutting blocks it until mended.
 * Air alarm: Pulsing clears the area's atmos alert. Cutting raises it.
 *
 * Cutting every wire unwires the alarm, back to buildstage 1.
 */
/datum/wires/alarm
	holder_type = /obj/machinery/air_alarm
	wire_count = 5

/datum/wires/alarm/CanUse(mob/living/L)
	var/obj/machinery/air_alarm/A = holder
	return A.wiresexposed && A.buildstage == 2

/datum/wires/alarm/GetInteractWindow()
	var/obj/machinery/air_alarm/A = holder
	. = ..()
	. += "<br>\n[A.locked ? "The Air Alarm is locked." : "The Air Alarm is unlocked."]"
	. += "<br>\n[(A.shorted || (A.stat & (NOPOWER | BROKEN))) ? "The Air Alarm is offline." : "The Air Alarm is working properly!"]"
	. += "<br>\n[A.aidisabled ? "The 'AI control allowed' light is off." : "The 'AI control allowed' light is on."]"

/datum/wires/alarm/UpdatePulsed(index)
	var/obj/machinery/air_alarm/A = holder
	switch(index)
		if(AIR_ALARM_WIRE_IDSCAN)
			A.locked = FALSE
			spawn(30 SECONDS)
				A.locked = TRUE

		if(AIR_ALARM_WIRE_POWER)
			A.shorted = TRUE
			spawn(2 MINUTES)
				if(A.shorted && !IsIndexCut(AIR_ALARM_WIRE_POWER))
					A.shorted = FALSE
					A.update_icon()

		if(AIR_ALARM_WIRE_AI_CONTROL)
			A.aidisabled = TRUE
			spawn(1 SECOND)
				if(!IsIndexCut(AIR_ALARM_WIRE_AI_CONTROL))
					A.aidisabled = FALSE

		if(AIR_ALARM_WIRE_SYPHON)
			A.apply_mode(/decl/air_alarm_mode/replacement)

		if(AIR_ALARM_WIRE_AALARM)
			if(A.alarm_area.trigger_alert(ALERT_ATMOS, 0, A))
				A.apply_danger_level(0)

	A.update_icon()
	A.updateDialog()

/datum/wires/alarm/UpdateCut(index, mended)
	var/obj/machinery/air_alarm/A = holder
	switch(index)
		if(AIR_ALARM_WIRE_IDSCAN)
			if(!mended)
				A.locked = TRUE

		if(AIR_ALARM_WIRE_POWER)
			A.shorted = !mended
			A.shock(usr, 50)

		if(AIR_ALARM_WIRE_AI_CONTROL)
			A.aidisabled = !mended

		if(AIR_ALARM_WIRE_SYPHON)
			if(!mended)
				A.apply_mode(/decl/air_alarm_mode/panic)

		if(AIR_ALARM_WIRE_AALARM)
			if(!mended && A.alarm_area.trigger_alert(ALERT_ATMOS, 2, A))
				A.apply_danger_level(2)

	if(IsAllCut())
		if(isnotnull(usr))
			to_chat(usr, SPAN_NOTICE("You cut the last of the wires inside [A]."))
		A.buildstage = 1
	A.update_icon()
	A.updateDialog()
