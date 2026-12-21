/*
 * Airlock Wires
 *
 * ID scanner: Pulsing flashes the deny light (if powered). Cutting stops the door recognising IDs.
 * Main power (x2): Pulsing trips a breaker, cutting power for a while. Cutting disables main power (and may shock).
 * Backup power (x2): As main power, but only matters if main power is also down.
 * Door bolts: Pulsing drops the bolts, or raises them if powered. Cutting drops them, mending doesn't raise them.
 * Open door: Pulsing opens/closes the door if it doesn't need an ID. Cutting stops it opening on its own power.
 * AI control: Pulsing blocks AI control for a second. Cutting blocks it until the AI hacks back in.
 * Electrify: Pulsing electrifies the door for 30 seconds. Cutting electrifies it until mended.
 * Safety: Pulsing toggles the safeties. Cutting disables them, so the door can close on people.
 * Speed: Pulsing toggles the timing. Cutting stops the door closing on its own.
 * Bolt lights: Pulsing toggles the bolt lights. Cutting turns them off.
 */
/datum/wires/airlock
	holder_type = /obj/machinery/door/airlock
	wire_count = 12
	window_y = 570

/datum/wires/airlock/CanUse(mob/living/L)
	var/obj/machinery/door/airlock/A = holder
	return A.panel_open && !L.has_trait(/decl/trait/small)

/datum/wires/airlock/GetInteractWindow()
	var/obj/machinery/door/airlock/A = holder
	. = ..()
	. += "<br>\n[A.locked ? "The door bolts have fallen!" : "The door bolts look up."]"
	. += "<br>\n[A.lights ? "The door bolt lights are on." : "The door bolt lights are off!"]"
	. += "<br>\n[A.has_power() ? "The test light is on." : "The test light is off!"]"
	var/ai_control_allowed = A.aiControlDisabled == AIRLOCK_AI_CONTROL_ENABLED || A.aiControlDisabled == AIRLOCK_AI_CONTROL_BYPASSED
	. += "<br>\n[ai_control_allowed ? "The 'AI control allowed' light is on." : "The 'AI control allowed' light is off."]"
	. += "<br>\n[A.safe ? "The 'Check Wiring' light is off." : "The 'Check Wiring' light is on."]"
	. += "<br>\n[A.normalspeed ? "The 'Check Timing Mechanism' light is off." : "The 'Check Timing Mechanism' light is on."]"
	. += "<br>\n[A.requiresID() ? "The IDScan light is on." : "The IDScan light is off."]"

/datum/wires/airlock/UpdatePulsed(index)
	var/obj/machinery/door/airlock/A = holder
	switch(index)
		if(AIRLOCK_WIRE_IDSCAN)
			if(A.has_power())
				A.do_animate("deny")

		if(AIRLOCK_WIRE_MAIN_POWER1, AIRLOCK_WIRE_MAIN_POWER2)
			A.loseMainPower()

		if(AIRLOCK_WIRE_DOOR_BOLTS)
			// Drops the bolts if they're up, raises them if they're down (only if powered).
			if(!A.locked)
				A.locked = TRUE
			else if(A.arePowerSystemsOn())
				A.locked = FALSE
			else
				return
			for(var/mob/M in range(1, A))
				to_chat(M, "You hear a click from the bottom of the door.")
			A.update_icon()

		if(AIRLOCK_WIRE_BACKUP_POWER1, AIRLOCK_WIRE_BACKUP_POWER2)
			A.loseBackupPower()

		if(AIRLOCK_WIRE_AI_CONTROL)
			A.block_ai_control()
			spawn(1 SECOND)
				A.restore_ai_control()

		if(AIRLOCK_WIRE_ELECTRIFY)
			if(A.secondsElectrified == 0)
				A.electrify(30, usr)

		if(AIRLOCK_WIRE_OPEN_DOOR)
			// Only works if the ID wire is cut or the door doesn't need access.
			if(!A.requiresID() || A.check_access(null))
				if(A.density)
					A.open()
				else
					A.close()

		if(AIRLOCK_WIRE_SAFETY)
			A.safe = !A.safe
			if(!A.density)
				A.close()

		if(AIRLOCK_WIRE_SPEED)
			A.normalspeed = !A.normalspeed

		if(AIRLOCK_WIRE_LIGHT)
			A.lights = !A.lights
			A.update_icon()

/datum/wires/airlock/UpdateCut(index, mended)
	var/obj/machinery/door/airlock/A = holder
	switch(index)
		if(AIRLOCK_WIRE_MAIN_POWER1, AIRLOCK_WIRE_MAIN_POWER2)
			if(!mended)
				A.loseMainPower()
				A.shock(usr, 50)
			else if(!IsIndexCut(AIRLOCK_WIRE_MAIN_POWER1) && !IsIndexCut(AIRLOCK_WIRE_MAIN_POWER2))
				A.regainMainPower()
				A.shock(usr, 50)

		if(AIRLOCK_WIRE_BACKUP_POWER1, AIRLOCK_WIRE_BACKUP_POWER2)
			if(!mended)
				A.loseBackupPower()
				A.shock(usr, 50)
			else if(!IsIndexCut(AIRLOCK_WIRE_BACKUP_POWER1) && !IsIndexCut(AIRLOCK_WIRE_BACKUP_POWER2))
				A.regainBackupPower()
				A.shock(usr, 50)

		if(AIRLOCK_WIRE_DOOR_BOLTS)
			// Cutting drops the bolts, mending doesn't raise them.
			if(!mended && !A.locked)
				A.locked = TRUE
				A.update_icon()

		if(AIRLOCK_WIRE_AI_CONTROL)
			if(mended)
				A.restore_ai_control()
			else
				A.block_ai_control()

		if(AIRLOCK_WIRE_ELECTRIFY)
			if(!mended)
				if(A.secondsElectrified != -1)
					A.electrify(-1, usr)
			else if(A.secondsElectrified == -1)
				A.secondsElectrified = 0

		if(AIRLOCK_WIRE_SAFETY)
			A.safe = mended

		if(AIRLOCK_WIRE_SPEED)
			A.autoclose = mended
			if(mended && !A.density)
				A.close()

		if(AIRLOCK_WIRE_LIGHT)
			A.lights = mended
			A.update_icon()