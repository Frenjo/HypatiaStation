/*
 * Security Bots
 *
 * Holds everything that securitrons and ED-209s have in common, which is patrolling, finding criminals and arresting them.
 */

/mob/living/bot/security
	fire_dam_coeff = 0.7
	brute_dam_coeff = 0.5
//	weight = 1.0E7
	req_one_access = list(ACCESS_SECURITY, ACCESS_FORENSICS_LOCKERS)

	/// Shown on our controls.
	var/model_version = "1.0"
	/// How far away we can see criminals from.
	var/sight_range = 7

	var/mob/living/target
	/// To avoid re-targeting
	var/oldtarget_name
	/// Loc of target when arrested.
	var/target_lastloc
	/// There's a delay
	var/last_found
	/// Give up counter
	var/frustration = 0
	/// If false, all station IDs are authorized for weapons.
	var/idcheck = FALSE
	/// Does it check security records?
	var/check_records = TRUE
	/// If true, don't handcuff
	var/arrest_type = FALSE

	/// What we're doing. See the defines in bots.dm.
	var/mode = SECBOT_IDLE

	/// set to make bot automatically patrol
	var/auto_patrol = FALSE

	/// navigation beacon frequency
	var/beacon_freq = 1445
	/// bot control frequency
	var/control_freq = 1447

	/// this is turf to navigate to (location of beacon)
	var/turf/patrol_target
	/// pending new destination (waiting for beacon response)
	var/new_destination
	/// destination description tag
	var/destination
	/// the next destination in the patrol route
	var/next_destination
	/// list of path turfs
	var/list/path = list()

	/// number of times retried a blocked path
	var/blockcount = 0
	/// count of life ticks awaiting a beacon response
	var/awaiting_beacon	= 0

	/// the nearest beacon's tag
	var/nearest_beacon
	/// the nearest beacon's location
	var/turf/nearest_beacon_loc

/mob/living/bot/security/New()
	. = ..()
	update_state_icon()

/mob/living/bot/security/initialise()
	. = ..()
	botcard = new /obj/item/card/id(src)
	var/datum/job/detective/J = GLOBL.all_jobs["Detective"]
	botcard.access = J.get_access()

	register_radio(src, null, control_freq, RADIO_SECBOT)
	register_radio(src, null, beacon_freq, RADIO_NAVBEACONS)

/mob/living/bot/security/Destroy()
	unregister_radio(src, beacon_freq)
	unregister_radio(src, control_freq)
	return ..()

// Returns what the names of our icon states start with.
/mob/living/bot/security/proc/get_icon_prefix()
	return "secbot"

/mob/living/bot/security/proc/update_state_icon()
	icon_state = "[get_icon_prefix()][on]"

/mob/living/bot/security/turn_on()
	. = ..()
	update_state_icon()
	updateUsrDialog()

/mob/living/bot/security/turn_off()
	. = ..()
	target = null
	oldtarget_name = null
	anchored = FALSE
	mode = SECBOT_IDLE
	walk_to(src, 0)
	update_state_icon()
	updateUsrDialog()

/*
 * Controls
 */
/mob/living/bot/security/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	user.set_machine(src)
	interact(user)

/mob/living/bot/security/interact(mob/user)
	var/dat

	dat += {"
<TT><B>Automatic Security Unit v[model_version]</B></TT><BR><BR>
Status: ["<A href='byond://?src=\ref[src];power=1'>[on ? "On" : "Off"]</A>"]<BR>
Behaviour controls are [locked ? "locked" : "unlocked"]<BR>
Maintenance panel panel is [open ? "opened" : "closed"]"}

	if(!locked || issilicon(user))
		dat += get_behaviour_controls()

	SHOW_BROWSER(user, "<HEAD><TITLE>Securitron v[model_version] controls</TITLE></HEAD>[dat]", "window=autosec")
	onclose(user, "autosec")

// Returns the part of our controls that's only shown while they're unlocked.
/mob/living/bot/security/proc/get_behaviour_controls()
	return {"<BR>
Check for Weapon Authorisation: ["<A href='byond://?src=\ref[src];operation=idcheck'>[idcheck ? "Yes" : "No"]</A>"]<BR>
Check Security Records: ["<A href='byond://?src=\ref[src];operation=ignorerec'>[check_records ? "Yes" : "No"]</A>"]<BR>
Operating Mode: ["<A href='byond://?src=\ref[src];operation=switchmode'>[arrest_type ? "Detain" : "Arrest"]</A>"][get_patrol_control()]"}

/mob/living/bot/security/proc/get_patrol_control()
	return {"<BR>
Auto Patrol: ["<A href='byond://?src=\ref[src];operation=patrol'>[auto_patrol ? "On" : "Off"]</A>"]"}

/mob/living/bot/security/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("operation"))
		switch(topic.get_str("operation"))
			if("idcheck")
				idcheck = !idcheck
			if("ignorerec")
				check_records = !check_records
			if("switchmode")
				arrest_type = !arrest_type
			if("patrol")
				auto_patrol = !auto_patrol
				mode = SECBOT_IDLE

	updateUsrDialog()

/mob/living/bot/security/Emag(mob/user)
	. = ..()
	if(open && !locked)
		if(isnotnull(user))
			to_chat(user, SPAN_WARNING("You short out \the [src]'s target assessment circuits."))
		spawn(0)
			for(var/mob/O in hearers(src, null))
				O.show_message(SPAN_DANGER("[src] buzzes oddly!"), 1)
		target = null
		if(isnotnull(user))
			oldtarget_name = user.name
		last_found = world.time
		anchored = FALSE
		emagged = 2
		on = TRUE
		update_state_icon()
		mode = SECBOT_IDLE

/*
 * Attacking
 */
/mob/living/bot/security/UnarmedAttack(atom/to_attack)
	if(iscarbon(to_attack))
		var/mob/living/carbon/to_cuff = to_attack
		if(to_cuff.is_stunned() && !to_cuff.handcuffed && to_cuff.can_use_slot(SLOT_ID_HANDCUFFED))
			visible_message(SPAN_DANGER("[to_attack] is being handcuffed by [src]!"), SPAN_NOTICE("You begin handcuffing [to_attack]..."))
			if(!do_after(src, 6 SECONDS, to_attack))
				return
			put_handcuffs_on(to_cuff)
			return

		stun_whack(to_attack)
		return

	return ..()

/mob/living/bot/security/proc/put_handcuffs_on(mob/living/carbon/criminal)
	if(criminal.handcuffed)
		return
	criminal.handcuffed = new /obj/item/handcuffs(criminal)
	criminal.update_inv_handcuffed()	//update the handcuffs overlay

/mob/living/bot/security/proc/stun_whack(mob/living/carbon/criminal)
	criminal.make_stutter(10)
	criminal.Stun(10)
	criminal.Weaken(10)
	visible_message(SPAN_DANGER("[criminal] has been stunned by [src]!"))

// Plays the sound and shows the icon for swinging our stun baton.
/mob/living/bot/security/proc/swing_baton()
	playsound(src, 'sound/weapons/melee/egloves.ogg', 50, 1, -1)
	icon_state = "[get_icon_prefix()]-c"
	spawn(2)
		update_state_icon()

/*
 * Behaviour
 */
/mob/living/bot/security/Life()
	set background = BACKGROUND_ENABLED
	. = ..()

	if(!on)
		return

	if(client)
		return

	act()

// Does whatever our mode says that we should be doing.
/mob/living/bot/security/proc/act()
	switch(mode)
		if(SECBOT_IDLE)		// idle
			walk_to(src, 0)
			look_for_perp()	// see if any criminals are in range
			if(!mode && auto_patrol)	// still idle, and set to patrol
				mode = SECBOT_START_PATROL	// switch to patrol mode

		if(SECBOT_HUNT)		// hunting for perp
			hunt()

		if(SECBOT_PREP_ARREST)		// preparing to arrest target
			prepare_arrest()

		if(SECBOT_ARREST)		// arresting
			if(is_arrest_over())
				anchored = FALSE
				mode = SECBOT_IDLE

		if(SECBOT_START_PATROL)	// start a patrol
			start_patrol()

		if(SECBOT_PATROL)		// patrol mode
			patrol_step()
			spawn(5)
				if(mode == SECBOT_PATROL)
					patrol_step()

		if(SECBOT_SUMMON)		// summoned to PDA
			patrol_step()
			spawn(4)
				if(mode == SECBOT_SUMMON)
					patrol_step()
					sleep(4)
					patrol_step()

/mob/living/bot/security/proc/hunt()
	// if can't reach perp for long enough, go idle
	if(frustration >= 8)
//		for(var/mob/O in hearers(src, null))
//			O << "<span class='game say'><span class='name'>[src]</span> beeps, \"Backup requested! Suspect has evaded arrest.\""
		forget_target()
		walk_to(src, 0)

	if(isnull(target))		// make sure target exists
		mode = SECBOT_IDLE
		return

	if(can_reach_target())		// if right next to perp
		attack_target()
		return

	// not next to perp
	var/old_distance = get_dist(src, target)
	walk_to(src, target, 1, 4)
	if(get_dist(src, target) >= old_distance)
		frustration++
	else
		frustration = 0

// Gives up on our target, and goes back to being idle.
/mob/living/bot/security/proc/forget_target()
	mode = SECBOT_IDLE
	target = null
	last_found = world.time
	frustration = 0

/mob/living/bot/security/proc/can_reach_target()
	return get_dist(src, target) <= 1

/mob/living/bot/security/proc/attack_target()
	swing_baton()
	stun_whack(target)
	mode = SECBOT_PREP_ARREST
	anchored = TRUE
	target_lastloc = target.loc

/mob/living/bot/security/proc/prepare_arrest()
	if(isnull(target))
		mode = SECBOT_IDLE
		anchored = FALSE
		return

	if(has_target_escaped())
		anchored = FALSE
		mode = SECBOT_HUNT
		return

	if(!iscarbon(target) || !target.can_use_slot(SLOT_ID_HANDCUFFED)) // Anything without hands is just left stunned.
		forget_target()
		anchored = FALSE
		return

	var/mob/living/carbon/criminal = target
	if(criminal.handcuffed || arrest_type)
		return

	playsound(src, 'sound/weapons/handcuffs.ogg', 30, 1, -2)
	mode = SECBOT_ARREST
	visible_message(SPAN_DANGER("[src] is trying to put handcuffs on [target]!"))
	if(!do_after(src, 6 SECONDS, target))
		if(mode == SECBOT_ARREST) // They got away, so chase them again.
			anchored = FALSE
			mode = SECBOT_HUNT
		return

	if(iscarbon(target))
		put_handcuffs_on(target)
	forget_target()
	anchored = FALSE
	gloat()

// Returns TRUE if our target got away after we stunned them.
/mob/living/bot/security/proc/has_target_escaped()
	if(get_dist(src, target) > 1)
		return TRUE
	return target.loc != target_lastloc && target.get_status_effect_time(/datum/status_effect/incapacitating/weakened) < 2 SECONDS

// Returns TRUE if there's no reason to keep arresting our target.
/mob/living/bot/security/proc/is_arrest_over()
	var/mob/living/carbon/criminal = target
	return !istype(criminal) || criminal.handcuffed

// Called when we've dealt with a criminal.
/mob/living/bot/security/proc/gloat()
//	var/arrest_message = pick("Have a secure day!","I AM THE LAW.", "God made tomorrow for the crooks we don't catch today.","You can't outrun a radio.")
//	speak(arrest_message)
	return

/mob/living/bot/security/proc/speak(message)
	for(var/mob/O in hearers(src, null))
		O.show_message("<span class='game say'><span class='name'>[src]</span> beeps, \"[message]\"",2)

/*
 * Finding Criminals
 */
// look for a criminal in view of the bot
/mob/living/bot/security/proc/look_for_perp()
	anchored = FALSE
	for(var/mob/living/suspect in view(sight_range, src)) //Let's find us a criminal
		var/threat_level = get_threat_level(suspect)
		if(threat_level < 4)
			continue

		target = suspect
		oldtarget_name = suspect.name
		speak("Level [threat_level] infraction alert!")
		play_alert_sound()
		visible_message("<b>[src]</b> points at [suspect.name]!")
		mode = SECBOT_HUNT
		spawn(0)
			Life()	// ensure bot quickly responds to a perp
		return

/mob/living/bot/security/proc/play_alert_sound()
	return

// Returns how much of a criminal somebody is, where anything from four upwards is worth arresting.
/mob/living/bot/security/proc/get_threat_level(mob/living/suspect)
	if(!iscarbon(suspect))
		return 0
	var/mob/living/carbon/carbon_suspect = suspect
	if(carbon_suspect.stat || carbon_suspect.handcuffed)
		return 0
	if(carbon_suspect.name == oldtarget_name && world.time < last_found + 100)
		return 0
	return assess_carbon(carbon_suspect)

/mob/living/bot/security/proc/assess_carbon(mob/living/carbon/suspect)
	if(suspect.is_lesser_form())
		return assess_lesser_form(suspect)
	if(ishuman(suspect))
		return assess_perp(suspect)
	return 0

/mob/living/bot/security/proc/assess_lesser_form(mob/living/carbon/suspect)
	return 0

//If the security records say to arrest them, arrest them
//Or if they have weapons and aren't security, arrest them.
/mob/living/bot/security/proc/assess_perp(mob/living/carbon/human/perp)
	if(emagged == 2)
		return 10 //Everyone is a criminal!

	. = assess_equipment(perp)
	if(check_records && is_wanted(perp))
		return 4

// Returns how threatening everything that somebody is carrying and wearing makes them.
/mob/living/bot/security/proc/assess_equipment(mob/living/carbon/human/perp)
	. = 0
	if(is_weapon(perp.l_hand))
		. += 4
	if(is_weapon(perp.r_hand))
		. += 4
	if(is_weapon(perp.belt))
		. += 2

	if(istype(perp.wear_suit, /obj/item/clothing/suit/wizrobe))
		. += 2

	if(HAS_SPECIES_FLAGS(perp.species, SPECIES_FLAG_DISTRUSTED))
		. += 2

	//Agent cards lower threatlevel when normal idchecking is on.
	if(idcheck && istype(perp.id_store?.get_id(), /obj/item/card/id/syndicate))
		. -= 2

/mob/living/bot/security/proc/is_weapon(obj/item/item)
	if(istype(item, /obj/item/gun/energy/laser/tag/blue) || istype(item, /obj/item/gun/energy/laser/tag/red) || istype(item, /obj/item/gun/energy/laser/practice))
		return FALSE
	return istype(item, /obj/item/gun) || istype(item, /obj/item/melee)

// Returns TRUE if the security records say to arrest somebody.
/mob/living/bot/security/proc/is_wanted(mob/living/carbon/human/perp)
	var/perpname = perp.name
	var/obj/item/card/id/id = perp.id_store?.get_id()
	if(isnotnull(id))
		perpname = id.registered_name

	for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
		if(E.fields["name"] != perpname)
			continue
		for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
			if((R.fields["id"] == E.fields["id"]) && (R.fields["criminal"] == "*Arrest*"))
				return TRUE

	return FALSE

/*
 * Patrolling
 */
/mob/living/bot/security/proc/start_patrol()
	if(length(path) && patrol_target)	// have a valid path, so just resume
		mode = SECBOT_PATROL
		return

	if(patrol_target)		// has patrol target already
		spawn(0)
			calc_path()		// so just find a route to it
			if(!length(path))
				patrol_target = null
				return
			mode = SECBOT_PATROL
		return

	// no patrol target, so need a new one
	find_patrol_target()
	speak("Engaging patrol mode.")

// perform a single patrol step, returns TRUE if we moved
/mob/living/bot/security/proc/patrol_step()
	if(loc == patrol_target)		// reached target
		at_patrol_target()
		return

	else if(length(path) && patrol_target)		// valid path
		var/turf/next = path[1]
		if(next == loc)
			path -= next
			return

		if(isopenturf(next))
			var/moved = step_towards(src, next)	// attempt to move
			if(moved)	// successful move
				blockcount = 0
				path -= loc

				look_for_perp()
				return TRUE
			else		// failed to move

				blockcount++

				if(blockcount > 5)	// attempt 5 times before recomputing
					// find new path excluding blocked turf

					spawn(2)
						calc_path(next)
						if(!length(path))
							find_patrol_target()
						else
							blockcount = 0
					return
				return
		else	// not a valid turf
			mode = SECBOT_IDLE
			return
	else	// no path, so calculate new one
		mode = SECBOT_START_PATROL

// finds a new patrol target
/mob/living/bot/security/proc/find_patrol_target()
	send_status()
	if(awaiting_beacon)			// awaiting beacon response
		awaiting_beacon++
		if(awaiting_beacon > 5)	// wait 5 secs for beacon response
			find_nearest_beacon()	// then go to nearest instead
		return

	if(next_destination)
		set_destination(next_destination)
	else
		find_nearest_beacon()

// finds the nearest beacon to self
// signals all beacons matching the patrol code
/mob/living/bot/security/proc/find_nearest_beacon()
	nearest_beacon = null
	new_destination = "__nearest__"
	post_signal(beacon_freq, "findbeacon", "patrol")
	awaiting_beacon = 1
	spawn(10)
		awaiting_beacon = 0
		if(nearest_beacon)
			set_destination(nearest_beacon)
		else
			auto_patrol = FALSE
			mode = SECBOT_IDLE
			speak("Disengaging patrol mode.")
			send_status()

/mob/living/bot/security/proc/at_patrol_target()
	find_patrol_target()
	return

// sets the current destination
// signals all beacons matching the patrol code
// beacons will return a signal giving their locations
/mob/living/bot/security/proc/set_destination(new_dest)
	new_destination = new_dest
	post_signal(beacon_freq, "findbeacon", "patrol")
	awaiting_beacon = 1

// receive a radio signal
// used for beacon reception
/mob/living/bot/security/receive_signal(datum/signal/signal)
	if(!..())
		return
	//log_admin("DEBUG \[[world.timeofday]\]: /mob/living/bot/security/receive_signal([signal.debug_print()])")
	if(!on)
		return

	var/recv = signal.data["command"]
	// process all-bot input
	if(recv == "bot_status")
		send_status()

	// check to see if we are the commanded bot
	if(signal.data["active"] == src)
	// process control input
		switch(recv)
			if("stop")
				mode = SECBOT_IDLE
				auto_patrol = FALSE
				return

			if("go")
				mode = SECBOT_IDLE
				auto_patrol = TRUE
				return

			if("summon")
				patrol_target = signal.data["target"]
				next_destination = destination
				destination = null
				awaiting_beacon = 0
				mode = SECBOT_SUMMON
				calc_path()
				speak("Responding.")
				return

	// receive response from beacon
	recv = signal.data["beacon"]
	var/valid = signal.data["patrol"]
	if(!recv || !valid)
		return

	if(recv == new_destination)	// if the recvd beacon location matches the set destination
								// the we will navigate there
		destination = new_destination
		patrol_target = signal.source.loc
		next_destination = signal.data["next_patrol"]
		awaiting_beacon = 0

	// if looking for nearest beacon
	else if(new_destination == "__nearest__")
		var/dist = get_dist(src, signal.source.loc)
		if(nearest_beacon)

			// note we ignore the beacon we are located at
			if(dist > 1 && dist < get_dist(src, nearest_beacon_loc))
				nearest_beacon = recv
				nearest_beacon_loc = signal.source.loc
				return
			else
				return
		else if(dist > 1)
			nearest_beacon = recv
			nearest_beacon_loc = signal.source.loc

// send a radio signal with a single data key/value pair
/mob/living/bot/security/proc/post_signal(freq, key, value)
	post_signal_multiple(freq, list("[key]" = value))

// send a radio signal with multiple data key/values
/mob/living/bot/security/proc/post_signal_multiple(freq, list/keyval)
	var/datum/radio_frequency/frequency = global.CTradio.return_frequency(freq)

	if(isnull(frequency))
		return

	var/datum/signal/signal = new /datum/signal()
	signal.source = src
	signal.transmission_method = TRANSMISSION_RADIO
	//for(var/key in keyval)
	//	signal.data[key] = keyval[key]
	signal.data = keyval
		//to_world("sent [key],[keyval[key]] on [freq]")
	if(signal.data["findbeacon"])
		frequency.post_signal(src, signal, filter = RADIO_NAVBEACONS)
	else if(signal.data["type"] == "secbot")
		frequency.post_signal(src, signal, filter = RADIO_SECBOT)
	else
		frequency.post_signal(src, signal)

// signals bot status etc. to controller
/mob/living/bot/security/proc/send_status()
	var/list/kv = list(
		"type" = "secbot",
		"name" = name,
		"loca" = loc.loc,	// area
		"mode" = mode
	)
	post_signal_multiple(control_freq, kv)

// calculates a path to the current destination
// given an optional turf to avoid
/mob/living/bot/security/proc/calc_path(turf/avoid = null)
	path = AStar(loc, patrol_target, /turf/proc/CardinalTurfsWithAccess, /turf/proc/Distance, 0, 120, id = botcard, exclude = avoid)
	LAZYINITLIST(path)

/mob/living/bot/security/Bump(atom/M) //Leave no door unopened!
	if(istype(M, /obj/machinery/door) && isnotnull(botcard))
		var/obj/machinery/door/D = M
		if(!istype(D, /obj/machinery/door/firedoor) && D.check_access(botcard))
			D.open()
			frustration = 0
		return
	if(isliving(M) && !anchored)
		loc = M.loc
		frustration = 0

/mob/living/bot/security/explode()
	walk_to(src, 0)
	visible_message(SPAN_DANGER("[src] blows apart!"), 1)
	drop_parts(GET_TURF(src))
	make_sparks(3, TRUE, src)
	new /obj/effect/decal/cleanable/blood/oil(loc)
	return ..()

// Drops whatever is left of us when we blow apart.
/mob/living/bot/security/proc/drop_parts(turf/T)
	new /obj/item/assembly/prox_sensor(T)