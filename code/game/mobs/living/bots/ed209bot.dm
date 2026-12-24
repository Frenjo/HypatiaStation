/mob/living/bot/ed209
	name = "\improper ED-209 security robot"
	desc = "A security robot. He looks less than thrilled."
	icon = 'icons/mob/bot/ed209.dmi'
	icon_state = "ed2090"
	density = TRUE

//	weight = 1.0E7
	req_one_access = list(ACCESS_SECURITY, ACCESS_FORENSICS_LOCKERS)
	health = 100
	maxHealth = 100
	fire_dam_coeff = 0.7
	brute_dam_coeff = 0.5

	var/lastfired = 0
	var/shot_delay = 3 //.3 seconds between shots
	var/lasercolor = ""
	var/disabled = FALSE //A holder for if it needs to be disabled, if true it will not seach for targets, shoot at targets, or move, currently only used for lasertag

	//var/lasers = 0

	var/mob/living/carbon/target
	var/oldtarget_name
	var/threatlevel = 0
	var/target_lastloc //Loc of target when arrested.
	var/last_found //There's a delay
	var/frustration = 0
	var/idcheck = TRUE //If false, all station IDs are authorized for weapons.
	var/check_records = TRUE //Does it check security records?
	var/arrest_type = 0 //If true, don't handcuff
	var/projectile = null//Holder for projectile type, to avoid so many else if chains

	var/mode = 0

	var/auto_patrol = FALSE	// set to make bot automatically patrol

	var/beacon_freq = 1445		// navigation beacon frequency
	var/control_freq = 1447		// bot control frequency


	var/turf/patrol_target	// this is turf to navigate to (location of beacon)
	var/new_destination		// pending new destination (waiting for beacon response)
	var/destination			// destination description tag
	var/next_destination	// the next destination in the patrol route
	var/list/path = list()	// list of path turfs

	var/blockcount = 0		//number of times retried a blocked path
	var/awaiting_beacon	= 0	// count of pticks awaiting a beacon response

	var/nearest_beacon			// the nearest beacon's tag
	var/turf/nearest_beacon_loc	// the nearest beacon's location

/mob/living/bot/ed209/New(loc, created_name, created_lasercolor)
	. = ..()
	if(created_name)
		name = created_name
	if(created_lasercolor)
		lasercolor = created_lasercolor
	icon_state = "[lasercolor]ed209[on]"

/mob/living/bot/ed209/initialise()
	. = ..()
	botcard = new /obj/item/card/id(src)
	var/datum/job/detective/J = GLOBL.all_jobs["Detective"]
	botcard.access = J.get_access()

	register_radio(src, null, control_freq, RADIO_SECBOT)
	register_radio(src, null, beacon_freq, RADIO_NAVBEACONS)
	if(lasercolor)
		shot_delay = 6//Longer shot delay because JESUS CHRIST
		check_records = 0//Don't actively target people set to arrest
		arrest_type = 1//Don't even try to cuff
		req_access = list(ACCESS_MAINT_TUNNELS)
		arrest_type = 1
		if(lasercolor == "b" && name == "ED-209 Security Robot")//Picks a name if there isn't already a custome one
			name = pick("BLUE BALLER", "SANIC", "BLUE KILLDEATH MURDERBOT")
		if(lasercolor == "r" && name == "ED-209 Security Robot")
			name = pick("RED RAMPAGE", "RED ROVER", "RED KILLDEATH MURDERBOT")

/mob/living/bot/ed209/turn_on()
	. = ..()
	icon_state = "[lasercolor]ed209[on]"
	mode = SECBOT_IDLE
	updateUsrDialog()

/mob/living/bot/ed209/turn_off()
	. = ..()
	target = null
	oldtarget_name = null
	anchored = FALSE
	mode = SECBOT_IDLE
	walk_to(src, 0)
	icon_state = "[lasercolor]ed209[on]"
	updateUsrDialog()

/mob/living/bot/ed209/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	var/dat

	dat += {"
<TT><B>Automatic Security Unit v2.5</B></TT><BR><BR>
Status: ["<A href='byond://?src=\ref[src];power=1'>[on ? "On" : "Off"]</A>"]<BR>
Behaviour controls are [locked ? "locked" : "unlocked"]<BR>
Maintenance panel panel is [open ? "opened" : "closed"]"}

	if(!locked || issilicon(user))
		if(!lasercolor)
			dat += {"<BR>
Check for Weapon Authorisation: ["<A href='byond://?src=\ref[src];operation=idcheck'>[idcheck ? "Yes" : "No"]</A>"]<BR>
Check Security Records: ["<A href='byond://?src=\ref[src];operation=ignorerec'>[check_records ? "Yes" : "No"]</A>"]<BR>
Operating Mode: ["<A href='byond://?src=\ref[src];operation=switchmode'>[arrest_type ? "Detain" : "Arrest"]</A>"]<BR>
Auto Patrol: ["<A href='byond://?src=\ref[src];operation=patrol'>[auto_patrol ? "On" : "Off"]</A>"]"}
		else
			dat += {"<BR>
Auto Patrol: ["<A href='byond://?src=\ref[src];operation=patrol'>[auto_patrol ? "On" : "Off"]</A>"]"}

	SHOW_BROWSER(user, "<HEAD><TITLE>Securitron v2.5 controls</TITLE></HEAD>[dat]", "window=autosec")
	onclose(user, "autosec")

/mob/living/bot/ed209/allowed(mob/user)
	. = ..()
	if(!.)
		return FALSE
	if(lasercolor && ishuman(user)) // Opposing team cannot operate it.
		var/mob/living/carbon/human/humie = user
		if(lasercolor == "b" && istype(humie.wear_suit, /obj/item/clothing/suit/laser_tag/red))
			return FALSE
		else if(lasercolor == "r" && istype(humie.wear_suit, /obj/item/clothing/suit/laser_tag/blue))
			return FALSE

/mob/living/bot/ed209/handle_topic(mob/user, datum/topic_input/topic, topic_result)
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

/mob/living/bot/ed209/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && isnull(target) && W.force) // Retaliates against whoever hit it.
		target = user
		if(lasercolor) // To make up for the fact that lasertag bots don't hunt.
			shootAt(user)
		mode = SECBOT_HUNT

/mob/living/bot/ed209/proc/baton_whack(mob/living/carbon/criminal)
	criminal.make_stutter(10)
	criminal.Stun(10)
	criminal.Weaken(10)
	visible_message(SPAN_DANGER("[criminal] has been stunned by [src]!"))

/mob/living/bot/ed209/UnarmedAttack(atom/to_attack)
	if(iscarbon(to_attack))
		var/mob/living/carbon/to_cuff = to_attack
		if(to_cuff.is_stunned() && !to_cuff.handcuffed && to_cuff.can_use_slot(SLOT_ID_HANDCUFFED))
			visible_message(SPAN_DANGER("[to_attack] is being handcuffed by [src]!"), SPAN_NOTICE("You begin handcuffing [to_attack]..."))
			if(!do_after(src, 6 SECONDS, to_attack))
				return

			if(!to_cuff.handcuffed)
				to_cuff.handcuffed = new /obj/item/handcuffs(to_attack)
				to_cuff.update_inv_handcuffed()	//update the handcuffs overlay
			return

		baton_whack(to_attack)
		return

	return ..()

/mob/living/bot/ed209/Emag(mob/user)
	. = ..()
	if(open && !locked)
		if(isnotnull(user))
			to_chat(user, SPAN_WARNING("You short out \the [src]'s target assessment circuits."))
		spawn(0)
			for(var/mob/O in hearers(src, null))
				O.show_message(SPAN_DANGER("[src] buzzes oddly!"), 1)
		target = null
		if(user)
			oldtarget_name = user.name
		last_found = world.time
		anchored = FALSE
		emagged = 2
		on = TRUE
		icon_state = "[lasercolor]ed209[on]"
		projectile = null
		mode = SECBOT_IDLE

/mob/living/bot/ed209/Life()
	set background = BACKGROUND_ENABLED
	. = ..()

	if(!on)
		return

	if(client)
		return

	var/list/targets = list()
	for(var/mob/living/carbon/C in view(12, src)) //Let's find us a target
		var/threatlevel = 0
		if(C.stat || C.lying)
			continue
		if(C.is_lesser_form())
			if(isnotnull(C.client) && IS_GAME_MODE(/datum/game_mode/monkey))
				threatlevel = 4
		else if(ishuman(C))
			threatlevel = assess_perp(C)
		//speak(C.real_name + text(": threat: []", threatlevel))
		if(threatlevel < 4)
			continue

		var/dst = get_dist(src, C)
		if(dst <= 1 || dst > 12)
			continue

		targets.Add(C)
	if(length(targets))
		var/mob/t = pick(targets)
		if(isliving(t))
			if(t.stat != 2 && t.lying != 1)
				//speak("selected target: " + t.real_name)
				shootAt(t)
	switch(mode)

		if(SECBOT_IDLE)		// idle
			walk_to(src, 0)
			look_for_perp()	// see if any criminals are in range
			if(!mode && auto_patrol)	// still idle, and set to patrol
				mode = SECBOT_START_PATROL	// switch to patrol mode

		if(SECBOT_HUNT)		// hunting for perp
			if(lasercolor)//Lasertag bots do not tase or arrest anyone, just patrol and shoot and whatnot
				mode = SECBOT_IDLE
				return
			// if can't reach perp for long enough, go idle
			if(frustration >= 8)
		//		for(var/mob/O in hearers(src, null))
		//			O << "<span class='game say'><span class='name'>[src]</span> beeps, \"Backup requested! Suspect has evaded arrest.\""
				target = null
				last_found = world.time
				frustration = 0
				mode = 0
				walk_to(src, 0)

			if(target)		// make sure target exists
				if(get_dist(src, target) <= 1)		// if right next to perp
					playsound(src, 'sound/weapons/melee/egloves.ogg', 50, 1, -1)
					icon_state = "[lasercolor]ed209-c"
					spawn(2)
						icon_state = "[lasercolor]ed209[on]"
					var/maxstuns = 4

					if(maxstuns <= 0)
						target = null
						return

					baton_whack(target)
					maxstuns--

					mode = SECBOT_PREP_ARREST
					anchored = TRUE
					target_lastloc = target.loc
					return

				else								// not next to perp
					var/turf/olddist = get_dist(src, target)
					walk_to(src, target, 1, 4)
					if(get_dist(src, target) >= olddist)
						frustration++
					else
						frustration = 0

		if(SECBOT_PREP_ARREST)		// preparing to arrest target
			if(lasercolor)
				mode = SECBOT_IDLE
				return
			if(!target)
				mode = SECBOT_IDLE
				anchored = FALSE
				return
			// see if he got away
			if((get_dist(src, target) > 1) || ((target.loc != target_lastloc) && !target.is_exhausted() && target.get_status_effect_time(/datum/status_effect/incapacitating/weakened) < 2 SECONDS))
				anchored = FALSE
				mode = SECBOT_HUNT
				return

			if(iscarbon(target) && target.can_use_slot(SLOT_ID_HANDCUFFED)) // Anything without hands is just left stunned.
				if(!target.handcuffed && !arrest_type)
					playsound(src, 'sound/weapons/handcuffs.ogg', 30, 1, -2)
					mode = SECBOT_ARREST
					visible_message(SPAN_DANGER("[src] is trying to put handcuffs on [target]!"))

					if(do_after(src, 6 SECONDS, target))
						if(target.handcuffed)
							return

						if(iscarbon(target))
							target.handcuffed = new /obj/item/handcuffs(target)
							target.update_inv_handcuffed()	//update handcuff overlays

						mode = SECBOT_IDLE
						target = null
						anchored = FALSE
						last_found = world.time
						frustration = 0

		//					playsound(loc, pick('sound/voice/bgod.ogg', 'sound/voice/biamthelaw.ogg', 'sound/voice/bsecureday.ogg', 'sound/voice/bradio.ogg', 'sound/voice/binsult.ogg', 'sound/voice/bcreep.ogg'), 50, 0)
		//					var/arrest_message = pick("Have a secure day!","I AM THE LAW.", "God made tomorrow for the crooks we don't catch today.","You can't outrun a radio.")
		//					speak(arrest_message)
			else
				mode = SECBOT_IDLE
				target = null
				anchored = FALSE
				last_found = world.time
				frustration = 0

		if(SECBOT_ARREST)		// arresting
			if(lasercolor)
				mode = SECBOT_IDLE
				return
			if(!target || target.handcuffed)
				anchored = FALSE
				mode = SECBOT_IDLE
				return


		if(SECBOT_START_PATROL)	// start a patrol
			if(length(path) && patrol_target)	// have a valid path, so just resume
				mode = SECBOT_PATROL
				return

			else if(patrol_target)		// has patrol target already
				spawn(0)
					calc_path()		// so just find a route to it
					if(!length(path))
						patrol_target = 0
						return
					mode = SECBOT_PATROL

			else					// no patrol target, so need a new one
				find_patrol_target()
				speak("Engaging patrol mode.")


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

// perform a single patrol step
/mob/living/bot/ed209/proc/patrol_step()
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
				if(lasercolor)
					sleep(20)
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
/mob/living/bot/ed209/proc/find_patrol_target()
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
/mob/living/bot/ed209/proc/find_nearest_beacon()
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

/mob/living/bot/ed209/proc/at_patrol_target()
	find_patrol_target()
	return

// sets the current destination
// signals all beacons matching the patrol code
// beacons will return a signal giving their locations
/mob/living/bot/ed209/proc/set_destination(new_dest)
	new_destination = new_dest
	post_signal(beacon_freq, "findbeacon", "patrol")
	awaiting_beacon = 1

// receive a radio signal
// used for beacon reception
/mob/living/bot/ed209/receive_signal(datum/signal/signal)
	if(!..())
		return
	if(!on)
		return

	/*
	to_world("rec signal: [signal.source]")
	for(var/x in signal.data)
		to_world("* [x] = [signal.data[x]]")
	*/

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
		var/dist = get_dist(src,signal.source.loc)
		if(nearest_beacon)

			// note we ignore the beacon we are located at
			if(dist > 1 && dist<get_dist(src, nearest_beacon_loc))
				nearest_beacon = recv
				nearest_beacon_loc = signal.source.loc
				return
			else
				return
		else if(dist > 1)
			nearest_beacon = recv
			nearest_beacon_loc = signal.source.loc

// send a radio signal with a single data key/value pair
/mob/living/bot/ed209/proc/post_signal(freq, key, value)
	post_signal_multiple(freq, list("[key]" = value) )

// send a radio signal with multiple data key/values
/mob/living/bot/ed209/proc/post_signal_multiple(freq, list/keyval)
	var/datum/radio_frequency/frequency = global.CTradio.return_frequency(freq)

	if(isnull(frequency))
		return

	var/datum/signal/signal = new /datum/signal()
	signal.source = src
	signal.transmission_method = TRANSMISSION_RADIO
	//for(var/key in keyval)
	//	signal.data[key] = keyval[key]
		//to_world("sent [key],[keyval[key]] on [freq]")
	signal.data = keyval
	if(signal.data["findbeacon"])
		frequency.post_signal(src, signal, filter = RADIO_NAVBEACONS)
	else if(signal.data["type"] == "secbot")
		frequency.post_signal(src, signal, filter = RADIO_SECBOT)
	else
		frequency.post_signal(src, signal)

// signals bot status etc. to controller
/mob/living/bot/ed209/proc/send_status()
	var/list/kv = list(
		"type" = "secbot",
		"name" = name,
		"loca" = loc.loc,	// area
		"mode" = mode,
	)
	post_signal_multiple(control_freq, kv)

// calculates a path to the current destination
// given an optional turf to avoid
/mob/living/bot/ed209/proc/calc_path(turf/avoid = null)
	path = AStar(loc, patrol_target, /turf/proc/CardinalTurfsWithAccess, /turf/proc/Distance, 0, 120, id = botcard, exclude = avoid)
	LAZYINITLIST(path)

// look for a criminal in view of the bot
/mob/living/bot/ed209/proc/look_for_perp()
	if(disabled)
		return
	anchored = FALSE
	threatlevel = 0
	for(var/mob/living/carbon/C in view(12, src)) //Let's find us a criminal
		if(C.stat || C.handcuffed)
			continue

		if(lasercolor && C.lying)
			continue//Does not shoot at people lyind down when in lasertag mode, because it's just annoying, and they can fire once they get up.

		if(C.name == oldtarget_name && (world.time < last_found + 100))
			continue

		if(C.is_lesser_form())
			if(isnotnull(C.client) && IS_GAME_MODE(/datum/game_mode/monkey))
				threatlevel = 4
		else if(ishuman(C))
			threatlevel = assess_perp(C)

		if(!threatlevel)
			continue

		else if(threatlevel >= 4)
			target = C
			oldtarget_name = C.name
			speak("Level [threatlevel] infraction alert!")
			if(!lasercolor)
				playsound(src, pick('sound/voice/ed209_20sec.ogg', 'sound/voice/EDPlaceholder.ogg'), 50, 0)
			visible_message("<b>[src]</b> points at [C.name]!")
			mode = SECBOT_HUNT
			spawn(0)
				Life()	// ensure bot quickly responds to a perp
			break
		else
			continue

//If the security records say to arrest them, arrest them
//Or if they have weapons and aren't security, arrest them.
/mob/living/bot/ed209/proc/assess_perp(mob/living/carbon/human/perp)
	var/threatcount = 0

	if(emagged == 2)
		return 10 //Everyone is a criminal!

	if(idcheck || isnull(perp.id_store) || istype(perp.id_store.get_id(), /obj/item/card/id/syndicate))
		if((istype(perp.l_hand, /obj/item/gun) && !istype(perp.l_hand, /obj/item/gun/projectile/shotgun)) || istype(perp.l_hand, /obj/item/melee/baton))
			if(!istype(perp.l_hand, /obj/item/gun/energy/laser/tag/blue) \
			&& !istype(perp.l_hand, /obj/item/gun/energy/laser/tag/red) \
			&& !istype(perp.l_hand, /obj/item/gun/energy/laser/practice))
				threatcount += 4

		if(istype(perp.r_hand, /obj/item/gun) || istype(perp.r_hand, /obj/item/melee))
			if(!istype(perp.r_hand, /obj/item/gun/energy/laser/tag/blue) \
			&& !istype(perp.r_hand, /obj/item/gun/energy/laser/tag/red) \
			&& !istype(perp.r_hand, /obj/item/gun/energy/laser/practice))
				threatcount += 4

		if(istype(perp.belt, /obj/item/gun) || istype(perp.belt, /obj/item/melee))
			if(!istype(perp.belt, /obj/item/gun/energy/laser/tag/blue) \
			&& !istype(perp.belt, /obj/item/gun/energy/laser/tag/red) \
			&& !istype(perp.belt, /obj/item/gun/energy/laser/practice))
				threatcount += 2

		if(istype(perp.wear_suit, /obj/item/clothing/suit/wizrobe))
			threatcount += 2

		if(HAS_SPECIES_FLAGS(perp.species, SPECIES_FLAG_DISTRUSTED))
			threatcount += 2

//Agent cards lower threatlevel when normal idchecking is off.
		if(istype(perp.id_store?.get_id(), /obj/item/card/id/syndicate) && idcheck)
			threatcount -= 2

	if(lasercolor == "b")//Lasertag turrets target the opposing team, how great is that? -Sieve
		threatcount = 0//They will not, however shoot at people who have guns, because it gets really fucking annoying
		if(istype(perp.wear_suit, /obj/item/clothing/suit/laser_tag/red))
			threatcount += 4
		if((istype(perp.r_hand,/obj/item/gun/energy/laser/tag/red)) || (istype(perp.l_hand,/obj/item/gun/energy/laser/tag/red)))
			threatcount += 4
		if(istype(perp.belt, /obj/item/gun/energy/laser/tag/red))
			threatcount += 2

	if(lasercolor == "r")
		threatcount = 0
		if(istype(perp.wear_suit, /obj/item/clothing/suit/laser_tag/blue))
			threatcount += 4
		if((istype(perp.r_hand,/obj/item/gun/energy/laser/tag/blue)) || (istype(perp.l_hand,/obj/item/gun/energy/laser/tag/blue)))
			threatcount += 4
		if(istype(perp.belt, /obj/item/gun/energy/laser/tag/blue))
			threatcount += 2

	if(check_records)
		for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
			var/perpname = perp.name
			if(isnotnull(perp.id_store))
				var/obj/item/card/id/id = perp.id_store.get_id()
				if(isnotnull(id))
					perpname = id.registered_name

			if(E.fields["name"] == perpname)
				for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
					if((R.fields["id"] == E.fields["id"]) && (R.fields["criminal"] == "*Arrest*"))
						threatcount = 4
						break

	if(idcheck && allowed(perp) && !lasercolor)
		threatcount = 0//Corrupt cops cannot exist beep boop

	return threatcount

/mob/living/bot/ed209/Bump(atom/M) //Leave no door unopened!
	if(istype(M, /obj/machinery/door) && isnotnull(botcard))
		var/obj/machinery/door/D = M
		if(!istype(D, /obj/machinery/door/firedoor) && D.check_access(botcard))
			D.open()
			frustration = 0
	else if(isliving(M) && !anchored)
		loc = M.loc
		frustration = 0

/* terrible
/mob/living/bot/ed209/Bumped(atom/movable/M)
	spawn(0)
		if(M)
			var/turf/T = GET_TURF(src)
			M:loc = T
*/

/mob/living/bot/ed209/proc/speak(message)
	for(var/mob/O in hearers(src, null))
		O.show_message("<span class='game say'><span class='name'>[src]</span> beeps, \"[message]\"",2)

/mob/living/bot/ed209/explode()
	walk_to(src, 0)
	visible_message(SPAN_DANGER("[src] blows apart!"), 1)

	var/turf/T = GET_TURF(src)
	var/obj/item/ed209_assembly/Sa = new /obj/item/ed209_assembly(T)
	Sa.build_step = 1
	Sa.add_overlay("hs_hole")
	Sa.created_name = name
	new /obj/item/assembly/prox_sensor(T)

	if(!lasercolor)
		var/obj/item/gun/energy/taser/G = new /obj/item/gun/energy/taser(T)
		G.power_supply.charge = 0
	else if(lasercolor == "b")
		var/obj/item/gun/energy/laser/tag/blue/G = new /obj/item/gun/energy/laser/tag/blue(T)
		G.power_supply.charge = 0
	else if(lasercolor == "r")
		var/obj/item/gun/energy/laser/tag/red/G = new /obj/item/gun/energy/laser/tag/red(T)
		G.power_supply.charge = 0

	if(prob(50))
		new /obj/item/robot_part/l_leg(T)
		if(prob(25))
			new /obj/item/robot_part/r_leg(T)
	if(prob(25))//50% chance for a helmet OR vest
		if(prob(50))
			new /obj/item/clothing/head/helmet(T)
		else
			if(!lasercolor)
				new /obj/item/clothing/suit/armor/vest(T)
			if(lasercolor == "b")
				new /obj/item/clothing/suit/laser_tag/blue(T)
			if(lasercolor == "r")
				new /obj/item/clothing/suit/laser_tag/red(T)

	make_sparks(3, TRUE, src)

	new /obj/effect/decal/cleanable/blood/oil(loc)
	return ..()

/mob/living/bot/ed209/proc/shootAt(mob/target)
	if(isnotnull(get_component(/datum/component/taser_wire))) // We're already tasing somebody.
		return
	if(lastfired && world.time - lastfired < shot_delay)
		return
	lastfired = world.time
	var/turf/T = loc
	var/atom/U = (ismovable(target) ? target.loc : target)
	if(!U || !T)
		return
	while(!isturf(U))
		U = U.loc
	if(!isturf(T))
		return

	//if(lastfired && world.time - lastfired < 100)
	//	playsound(loc, 'ed209_shoot.ogg', 50, 0)

	if(!projectile)
		if(!lasercolor)
			if(emagged == 2)
				projectile = /obj/projectile/energy/beam/laser
			else
				projectile = /obj/projectile/energy/electrode
		else if(lasercolor == "b")
			if(emagged == 2)
				projectile = /obj/projectile/energy/beam/laser/tag/omni
			else
				projectile = /obj/projectile/energy/beam/laser/tag/blue
		else if(lasercolor == "r")
			if(emagged == 2)
				projectile = /obj/projectile/energy/beam/laser/tag/omni
			else
				projectile = /obj/projectile/energy/beam/laser/tag/red

	if(!isturf(U))
		return
	var/obj/projectile/shot_type = projectile
	if(get_dist(src, target) > initial(shot_type.range))
		return
	var/obj/projectile/A = new shot_type(loc)
	A.launch(target, src)

/mob/living/bot/ed209/keep_tasing(atom/movable/shooter, seconds)
	return on && !disabled

/mob/living/bot/ed209/emp_act(severity)
	if(severity == 2 && prob(70))
		..(severity - 1)
	else
		var/obj/effect/overlay/pulse2 = new /obj/effect/overlay(loc)
		pulse2.icon = 'icons/effects/effects.dmi'
		pulse2.icon_state = "empdisable"
		pulse2.name = "emp sparks"
		pulse2.anchored = TRUE
		pulse2.set_dir(pick(GLOBL.cardinal))
		QDEL_IN(pulse2, 1 SECOND)
		var/list/mob/living/carbon/targets = list()
		for(var/mob/living/carbon/C in view(12, src))
			if(C.stat == DEAD)
				continue
			targets.Add(C)
		if(length(targets))
			if(prob(50))
				var/mob/toshoot = pick(targets)
				if(toshoot)
					targets -= toshoot
					if(prob(50) && emagged < 2)
						emagged = 2
						shootAt(toshoot)
						emagged = 0
					else
						shootAt(toshoot)
			else if(prob(50))
				if(length(targets))
					var/mob/toarrest = pick(targets)
					if(toarrest)
						target = toarrest
						mode = SECBOT_HUNT

/mob/living/bot/ed209/bullet_act(obj/projectile/proj)
	if(lasercolor == "b" && !disabled)
		if(istype(proj, /obj/projectile/energy/beam/laser/tag/red))
			disabled = TRUE
			qdel(proj)
			sleep(100)
			disabled = FALSE
		else
			..()
	else if(lasercolor == "r" && !disabled)
		if(istype(proj, /obj/projectile/energy/beam/laser/tag/blue))
			disabled = TRUE
			qdel(proj)
			sleep(100)
			disabled = FALSE
		else
			..()
	else
		..()

/mob/living/bot/ed209/bluetag
	icon_state = "bed2090"

/mob/living/bot/ed209/bluetag/New()//If desired, you spawn red and bluetag bots easily
	SHOULD_CALL_PARENT(FALSE)

	new /mob/living/bot/ed209(GET_TURF(src), null, "b")
	qdel(src)

/mob/living/bot/ed209/redtag
	icon_state = "red2090"

/mob/living/bot/ed209/redtag/New()
	SHOULD_CALL_PARENT(FALSE)

	new /mob/living/bot/ed209(GET_TURF(src), null, "r")
	qdel(src)


// ED-209 Assembly
/obj/item/ed209_assembly
	name = "ED-209 assembly"
	desc = "Some sort of bizarre assembly."
	icon = 'icons/mob/bot/ed209.dmi'
	icon_state = "ed209_frame"
	item_state = "ed209_frame"

	var/build_step = 0
	var/created_name = "ED-209 Security Robot" //To preserve the name if it's a unique securitron I guess
	var/lasercolor = ""

/obj/item/ed209_assembly/initialise()
	. = ..()
	add_component(/datum/component/renameable/unfinished, nameof(created_name))

/obj/item/ed209_assembly/attack_tool(obj/item/tool, mob/user)
	switch(build_step)
		if(3)
			if(iswelder(tool))
				var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(welder.do_job(tool, user, src, message = SPAN_INFO("You weld the armour to [src]."), volume = 100))
					build_step++
					name = "shielded frame assembly"
				return TRUE

		if(6)
			if(iscable(tool))
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You start to wire [src]..."), amount = 1) && build_step == 6 && cable.use_up(tool, 1))
					build_step++
					to_chat(user, SPAN_NOTICE("You wire \the [src]."))
					name = "wired ED-209 assembly"
				else
					to_chat(user, SPAN_WARNING("You fail to wire \the [src]."))
				return TRUE

		if(8)
			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You start attaching the gun to [src]..."), volume = 100) && build_step == 8)
					build_step++
					name = "armed [name]"
					to_chat(user, SPAN_NOTICE("You attach the gun to [src]."))
				else
					to_chat(user, SPAN_WARNING("You fail to attach the gun to [src]."))
				return TRUE

	return ..()

/obj/item/ed209_assembly/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	switch(build_step)
		if(0)
			if(istype(I, /obj/item/robot_part/r_leg))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the robot right leg to [src]."))
				name = "legs/frame assembly"
				item_state = "ed209_leg"
				icon_state = "ed209_leg"
				return TRUE

		if(1)
			if(istype(I, /obj/item/robot_part/l_leg))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the robot left leg to [src]."))
				item_state = "ed209_legs"
				icon_state = "ed209_legs"
				return TRUE

		if(2)
			if(istype(I, /obj/item/clothing/suit/laser_tag/red))
				lasercolor = "r"
			else if(istype(I, /obj/item/clothing/suit/laser_tag/blue))
				lasercolor = "b"
			if(lasercolor || istype(I, /obj/item/clothing/suit/armor/vest))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the armour to [src]."))
				name = "vest/legs/frame assembly"
				item_state = "[lasercolor]ed209_shell"
				icon_state = "[lasercolor]ed209_shell"
				return TRUE

		if(4)
			if(istype(I, /obj/item/clothing/head/helmet))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the helmet to [src]."))
				name = "covered and shielded frame assembly"
				item_state = "[lasercolor]ed209_hat"
				icon_state = "[lasercolor]ed209_hat"
				return TRUE

		if(5)
			if(isprox(I))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the prox sensor to [src]."))
				name = "covered, shielded and sensored frame assembly"
				item_state = "[lasercolor]ed209_prox"
				icon_state = "[lasercolor]ed209_prox"
				return TRUE

		if(7)
			var/gun_type = list("b" = /obj/item/gun/energy/laser/tag/blue, "r" = /obj/item/gun/energy/laser/tag/red, "" = /obj/item/gun/energy/taser)[lasercolor]
			if(isnotnull(gun_type) && istype(I, gun_type))
				name = "[list("b" = "bluetag", "r" = "redtag", "" = "taser")[lasercolor]] ED-209 assembly"
				build_step++
				to_chat(user, SPAN_INFO("You add [I] to [src]."))
				item_state = "[lasercolor]ed209_taser"
				icon_state = "[lasercolor]ed209_taser"
				user.drop_item()
				qdel(I)
				return TRUE

		if(9)
			if(istype(I, /obj/item/cell))
				build_step++
				to_chat(user, SPAN_INFO("You complete the ED-209."))
				new /mob/living/bot/ed209(GET_TURF(src), created_name, lasercolor)
				user.drop_item()
				qdel(I)
				user.drop_from_inventory(src)
				qdel(src)
				return TRUE

	return FALSE