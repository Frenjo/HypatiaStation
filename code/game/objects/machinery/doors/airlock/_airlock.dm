/*
	New methods:
	canAIControl - 1 if the AI can control the airlock, 0 if not (then check canAIHack to see if it can hack in)
	canAIHack - 1 if the AI can hack into the airlock to recover control, 0 if not. Also returns 0 if the AI does not *need* to hack it.
	arePowerSystemsOn - 1 if the main or backup power are functioning, 0 if not. Does not check whether the power grid is charged or an APC has equipment on or anything like that. (Check (stat & NOPOWER) for that)
	requiresIDs - 1 if the airlock is requiring IDs, 0 if not
	isAllPowerCut - 1 if the main and backup power both have cut wires.
	regainMainPower - handles the effect of main power coming back on.
	loseMainPower - handles the effect of main power going offline. Usually (if one isn't already running) spawn a thread to count down how long it will be offline - counting down won't happen if main power was completely cut along with backup power, though, the thread will just sleep.
	loseBackupPower - handles the effect of backup power going offline.
	regainBackupPower - handles the effect of main power coming back on.
	shock - has a chance of electrocuting its target.
*/
/obj/machinery/door/airlock
	name = "Airlock"
	icon = 'icons/obj/doors/interior.dmi'
	icon_state = "door_closed"

	power_channel = ENVIRON

	machinery_flags = MACHINERY_FLAG_HAS_PANEL

	secondsElectrified = 0 //How many seconds remain until the door is no longer electrified. -1 if it is permanently electrified until someone fixes it.
	autoclose = TRUE
	normalspeed = TRUE

	// See __airlock_defines.dm.
	var/aiControlDisabled = AIRLOCK_AI_CONTROL_ENABLED
	var/hackProof = FALSE // If TRUE, this door can't be hacked by the AI.
	var/aiHacking = FALSE
	var/aiDisabledIdScanner = FALSE

	var/secondsMainPowerLost = 0 //The number of seconds until power is restored.
	var/secondsBackupPowerLost = 0 //The number of seconds until power is restored.
	var/spawnPowerRestoreRunning = 0

	var/welded = null
	var/locked = FALSE
	var/lights = TRUE // bolt lights show by default
	var/datum/wires/airlock/wires = null

	var/obj/machinery/door/airlock/closeOther = null
	var/closeOtherId = null
	var/lockdownbyai = 0

	var/assembly_type = /obj/structure/door_assembly
	var/mineral = null
	var/justzap = FALSE
	var/safe = TRUE

	var/obj/item/airlock_electronics/electronics = null
	var/hasShocked = 0 //Prevents multiple shocks from happening

	// If set, the airlock is layered: a base door with tinted overlays on top.
	// The other colours use door_colour if they're not set.
	var/door_colour = null
	var/trim_colour = null // The panel outlines.
	var/stripe_colour = null
	var/stripe_right_colour = null // The right panel's stripe, if it's different from the left's.
	var/stripe_highlight_colour = null // The line along the middle of the stripe.
	var/stripe_base = "stripe" // How strongly the stripe is shaded: "stripe", "stripe_light" or "stripe_dark". Null for no stripe.
	var/symbol_state = null // The department letter's overlay, if it has one.
	var/symbol_colour = null
	var/overlays_file = 'icons/obj/doors/station/door_overlays.dmi'

	// A layered airlock's lights are colourless sprites, tinted these colours.
	var/opening_light_colour = "#45ff24"
	var/deny_light_colour = "#ff2600"
	var/bolts_light_colour = "#ff2600"
	var/emergency_light_colour = "#ffbe1b"
	var/has_control_light = TRUE // If TRUE, the control box on the door lights up too.

	var/sound_path = 'sound/machines/airlock.ogg'
	var/sound_volume = 30
	var/additional_sound_path = null
	var/additional_sound_volume = 30

/obj/machinery/door/airlock/New()
	. = ..()
	wires = new /datum/wires/airlock(src)
	GLOBL.airlocks_list.Add(src)

/obj/machinery/door/airlock/initialise()
	. = ..()
	if(isnotnull(closeOtherId))
		for_no_type_check(var/obj/machinery/door/airlock/A, GLOBL.airlocks_list)
			if(A.closeOtherId == closeOtherId && A != src)
				closeOther = A
				break

/obj/machinery/door/airlock/Destroy()
	GLOBL.airlocks_list.Remove(src)
	QDEL_NULL(wires)
	return ..()

/obj/machinery/door/airlock/bumpopen(mob/living/user) //Airlocks now zap you when you 'bump' them open when they're electrified. --NeoFite
	if(!issilicon(user))
		if(isElectrified())
			if(!justzap)
				if(shock(user, 100))
					justzap = TRUE
					spawn(10)
						justzap = FALSE
					return
			else /*if(justzap)*/
				return
		else if(user.hallucination > 50 && prob(10) && operating == 0)
			to_chat(user, SPAN_DANGER("You feel a powerful shock course through your body!"))
			user.halloss += 10
			user.stunned += 10
			return
		// If the door's bolted, then flash as if we're denied. -Frenjo
		if(locked)
			do_animate("deny")
	. = ..(user)

/obj/machinery/door/airlock/bumpopen(mob/living/simple/user)
	. = ..(user)

/obj/machinery/door/airlock/proc/isElectrified()
	if(secondsElectrified != 0)
		return 1
	return 0

/obj/machinery/door/airlock/proc/canAIControl()
	return (aiControlDisabled != AIRLOCK_AI_CONTROL_HACK_REQUIRED && !isAllPowerCut());

/obj/machinery/door/airlock/proc/canAIHack()
	return (aiControlDisabled == AIRLOCK_AI_CONTROL_HACK_REQUIRED && !hackProof && !isAllPowerCut());

/obj/machinery/door/airlock/proc/arePowerSystemsOn()
	return (secondsMainPowerLost == 0 || secondsBackupPowerLost == 0)

// Returns TRUE if the bolts can be raised, IE the bolt wire is intact and there's power.
/obj/machinery/door/airlock/proc/can_raise_bolts()
	return !wires.IsIndexCut(AIRLOCK_WIRE_DOOR_BOLTS) && arePowerSystemsOn()

// Electrifies the door for a number of seconds, or indefinitely if -1, and logs who did it.
/obj/machinery/door/airlock/proc/electrify(duration, mob/user)
	if(isnotnull(user))
		shockedby += "\[[time_stamp()]\][user](ckey:[user.ckey])"
		user.attack_log += "\[[time_stamp()]\] <font color='red'>Electrified the [name] at [x] [y] [z]</font>"
	secondsElectrified = duration
	if(duration <= 0)
		return
	spawn(1 SECOND)
		//TODO: Move this into process() and make re-electrifying reset the timer.
		while(secondsElectrified > 0)
			secondsElectrified = max(secondsElectrified - 1, 0)
			sleep(1 SECOND)

// Blocks AI control, as cutting the AI control wire does.
/obj/machinery/door/airlock/proc/block_ai_control()
	if(aiControlDisabled == AIRLOCK_AI_CONTROL_ENABLED)
		aiControlDisabled = AIRLOCK_AI_CONTROL_HACK_REQUIRED
	else if(aiControlDisabled == AIRLOCK_AI_CONTROL_BYPASSED)
		aiControlDisabled = AIRLOCK_AI_CONTROL_HACKED

// Restores AI control, as mending the AI control wire does.
/obj/machinery/door/airlock/proc/restore_ai_control()
	if(aiControlDisabled == AIRLOCK_AI_CONTROL_HACK_REQUIRED)
		aiControlDisabled = AIRLOCK_AI_CONTROL_ENABLED
	else if(aiControlDisabled == AIRLOCK_AI_CONTROL_HACKED)
		aiControlDisabled = AIRLOCK_AI_CONTROL_BYPASSED

// Returns TRUE if the main or backup power is working and the area has power.
/obj/machinery/door/airlock/proc/has_power()
	return arePowerSystemsOn() && !(stat & NOPOWER)

/obj/machinery/door/airlock/requiresID()
	return !(wires.IsIndexCut(AIRLOCK_WIRE_IDSCAN) || aiDisabledIdScanner)

/obj/machinery/door/airlock/proc/isAllPowerCut()
	var/main_cut = wires.IsIndexCut(AIRLOCK_WIRE_MAIN_POWER1) || wires.IsIndexCut(AIRLOCK_WIRE_MAIN_POWER2)
	var/backup_cut = wires.IsIndexCut(AIRLOCK_WIRE_BACKUP_POWER1) || wires.IsIndexCut(AIRLOCK_WIRE_BACKUP_POWER2)
	return main_cut && backup_cut

/obj/machinery/door/airlock/update_icon()
	if(isnull(door_colour))
		update_unlayered_icon()
		return

	if(density)
		icon_state = "door_closed"
		set_airlock_overlays(AIRLOCK_STATE_CLOSED)
	else
		icon_state = "door_open"
		set_airlock_overlays(AIRLOCK_STATE_OPEN)

// Returns one of the airlock's overlays, tinted if a colour is given.
/obj/machinery/door/airlock/proc/get_airlock_overlay(state, colour = null)
	var/mutable_appearance/overlay = mutable_appearance(overlays_file, state)
	overlay.color = colour
	return overlay

// Rebuilds a layered airlock's overlays for the given AIRLOCK_STATE_* define.
/obj/machinery/door/airlock/proc/set_airlock_overlays(state)
	cut_overlays()
	var/suffix = "closed"
	switch(state)
		if(AIRLOCK_STATE_OPEN)
			suffix = "open" // Open doors still show the edges of their panels.
		if(AIRLOCK_STATE_OPENING)
			suffix = "opening"
		if(AIRLOCK_STATE_CLOSING)
			suffix = "closing"
	var/prefix = glass ? "glass_" : "" // Glass airlocks' layers have holes for their windows.
	add_overlay(get_airlock_overlay("[prefix]color_[suffix]", door_colour))
	add_overlay(get_airlock_overlay("[prefix]trim_[suffix]", trim_colour || door_colour))
	if(isnotnull(stripe_base))
		add_overlay(get_airlock_overlay("[prefix][stripe_base]_[suffix]", stripe_colour || door_colour))
		if(isnotnull(stripe_right_colour))
			add_overlay(get_airlock_overlay("[prefix][stripe_base]_right_[suffix]", stripe_right_colour))
		add_overlay(get_airlock_overlay("[prefix]highlight_[suffix]", stripe_highlight_colour || door_colour))
	if(glass)
		add_overlay(get_airlock_overlay("glass_window_[suffix]"))
	if(isnotnull(symbol_state))
		add_overlay(get_airlock_overlay("[symbol_state]_[suffix]", symbol_colour))
	if(panel_open)
		add_overlay(get_airlock_overlay("panel_[suffix]"))
	if(welded && suffix == "closed")
		add_overlay(get_airlock_overlay("welded_closed"))

	if(!arePowerSystemsOn())
		return
	if(state == AIRLOCK_STATE_SPARK)
		add_overlay(get_airlock_overlay("sparks"))
		return
	if(!lights)
		return
	switch(state)
		if(AIRLOCK_STATE_CLOSED)
			if(has_emergency_access())
				add_overlay(get_airlock_overlay("lights_blink", emergency_light_colour))
				if(locked)
					add_overlay(get_airlock_overlay("lights_blink_between", bolts_light_colour))
			else if(locked)
				add_overlay(get_airlock_overlay("lights_closed", bolts_light_colour))
		if(AIRLOCK_STATE_DENY)
			add_overlay(get_airlock_overlay("lights_deny", deny_light_colour))
			if(has_emergency_access())
				add_overlay(get_airlock_overlay("lights_deny_between", emergency_light_colour))
			if(has_control_light)
				add_overlay(get_airlock_overlay("control_deny", deny_light_colour))
		if(AIRLOCK_STATE_OPENING, AIRLOCK_STATE_CLOSING)
			add_overlay(get_airlock_overlay("lights_[suffix]", opening_light_colour))
			if(has_control_light)
				add_overlay(get_airlock_overlay("control_[suffix]", opening_light_colour))

// Returns TRUE if the airlock is open to everyone during an emergency, which its lights show.
/obj/machinery/door/airlock/proc/has_emergency_access()
	return FALSE

// The old way, for airlocks still drawn as one sprite per department.
/obj/machinery/door/airlock/proc/update_unlayered_icon()
	if(isnotnull(overlays))
		cut_overlays()
	if(density)
		if(locked && lights)
			icon_state = "door_locked"
		else
			icon_state = "door_closed"
		if(panel_open || welded)
			overlays = list()
			if(panel_open)
				add_overlay(mutable_appearance(icon, "panel_open"))
			if(welded)
				add_overlay(mutable_appearance(icon, "welded"))
	else
		icon_state = "door_open"

// Like Baystation: sets the animation's overlays and flicks the base door, then leaves the overlays until the door updates.
// The animated overlays play once and end blank or settled, so they don't need clearing.
/obj/machinery/door/airlock/do_animate(animation)
	if(isnull(door_colour))
		animate_unlayered(animation)
		return

	switch(animation)
		if("opening")
			set_airlock_overlays(AIRLOCK_STATE_OPENING)
			flick("door_opening", src)
			icon_state = "door_open"
		if("closing")
			set_airlock_overlays(AIRLOCK_STATE_CLOSING)
			flick("door_closing", src)
			icon_state = "door_closed"
		if("deny")
			set_airlock_overlays(AIRLOCK_STATE_DENY)
			if(density && arePowerSystemsOn())
				flick("door_deny", src)
		if("spark")
			set_airlock_overlays(AIRLOCK_STATE_SPARK)
			if(density && arePowerSystemsOn())
				flick("door_spark", src)
		else
			update_icon()

// The old way, for airlocks still drawn as one sprite per department.
/obj/machinery/door/airlock/proc/animate_unlayered(animation)
	switch(animation)
		if("opening")
			if(isnotnull(overlays))
				cut_overlays()
			if(panel_open)
				flick("o_door_opening", src)
			else
				flick("door_opening", src)
		if("closing")
			if(isnotnull(overlays))
				cut_overlays()
			if(panel_open)
				flick("o_door_closing", src)
			else
				flick("door_closing", src)
		if("spark")
			flick("door_spark", src)
		if("deny")
			flick("door_deny", src)

/obj/machinery/door/airlock/deny()
	do_animate("deny")

/obj/machinery/door/airlock/spark()
	do_animate("spark")

/obj/machinery/door/airlock/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(isElectrified())
		if(isobj(mover))
			var/obj/thing = mover
			if(HAS_OBJ_FLAGS(thing, OBJ_FLAG_CONDUCT))
				make_sparks(5, TRUE, src)
	return ..()

/obj/machinery/door/airlock/open(forced = FALSE)
	if(operating || welded || locked)
		return 0
	if(!forced)
		if(!has_power() || wires.IsIndexCut(AIRLOCK_WIRE_OPEN_DOOR))
			return 0

	use_power(360) // 360W seems much more appropriate for an actuator moving an industrial door capable of crushing people.
	playsound(src, sound_path, sound_volume, TRUE)
	if(isnotnull(additional_sound_path))
		playsound(src, additional_sound_path, additional_sound_volume, TRUE)
	if(isnotnull(closeOther) && istype(closeOther, /obj/machinery/door/airlock) && !closeOther.density)
		closeOther.close()
	return ..()

/obj/machinery/door/airlock/close(forced = FALSE)
	if(operating || welded || locked)
		return
	if(!forced)
		if(!has_power() || wires.IsIndexCut(AIRLOCK_WIRE_DOOR_BOLTS))
			return
	if(safe)
		for_no_type_check(var/turf/turf, locs)
			if(locate(/mob/living) in turf)
				// Uncommented sound to play when door is blocked. -Frenjo
				playsound(src, 'sound/machines/buzz-two.ogg', 25, 0)	//THE BUZZING IT NEVER STOPS	-Pete
				spawn(60)
					if(!GC_DESTROYED(src))
						close()
				return

	for_no_type_check(var/turf/turf, locs)
		for(var/mob/living/M in turf)
			if(isrobot(M))
				M.adjustBruteLoss(DOOR_CRUSH_DAMAGE)
			else
				M.adjustBruteLoss(DOOR_CRUSH_DAMAGE)
				M.SetStunned(5)
				M.SetWeakened(5)
				var/obj/effect/stop/S = new /obj/effect/stop()
				S.victim = M
				S.forceMove(M.loc)
				QDEL_IN(S, 2 SECONDS)
				M.emote("scream")
			var/turf/location = loc
			if(isopenturf(location))
				location.add_blood(M)

	use_power(360) // 360W seems much more appropriate for an actuator moving an industrial door capable of crushing people.
	playsound(src, sound_path, sound_volume, TRUE)
	if(isnotnull(additional_sound_path))
		playsound(src, additional_sound_path, additional_sound_volume, TRUE)

	for_no_type_check(var/turf/turf, locs)
		var/obj/structure/window/killthis = (locate(/obj/structure/window) in turf)
		if(isnotnull(killthis))
			killthis.ex_act(EX_ACT_HEAVY)//Smashin windows
	. = ..()

/obj/machinery/door/airlock/proc/prison_open()
	locked = FALSE
	open()
	locked = TRUE