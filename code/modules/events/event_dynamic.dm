
/*
/proc/start_events()
	//changed to a while(1) loop since they are more efficient.
	//Moved the spawn in here to allow it to be called with advance proc call if it crashes.
	//and also to stop spawn copying variables from the game ticker
	spawn(3000)
		while(1)
			/*if(prob(50))//Every 120 seconds and prob 50 2-4 weak spacedusts will hit the station
				spawn(1)
					dust_swarm("weak")*/
			if(!event)
				//CARN: checks to see if random events are enabled.
				if(CONFIG_GET(/decl/configuration_entry/allow_random_events))
					hadevent = event()
				else
					Holiday_Random_Event()
			else
				event = 0
			sleep(2400)
			*/

GLOBAL_GLOBL_LIST_NEW(event_last_fired)

//Always triggers an event when called, dynamically chooses events based on job population
/proc/spawn_dynamic_event()
	if(!CONFIG_GET(/decl/configuration_entry/allow_random_events))
		return

	var/list/active_roles = get_active_event_roles()

	// Maps random events to their chances.
	var/list/possible_events = list()
	for_no_type_check(var/decl/random_event/random_event, GET_DECL_SUBTYPE_INSTANCES(/decl/random_event))
		if(random_event.can_occur(active_roles))
			possible_events[random_event] = random_event.get_current_weight(active_roles)

	var/decl/random_event/picked_event = pickweight(possible_events)
	if(isnotnull(picked_event))
		GLOBL.event_last_fired[picked_event] = world.time

	// Debug code below here, very useful for testing so don't delete please.
	var/debug_message = "Firing random event. "
	for(var/role in active_roles)
		debug_message += "#[role]:[active_roles[role]] "
	debug_message += "||| "
	for_no_type_check(var/decl/random_event/random_event, possible_events)
		debug_message += "[random_event.event_type]:[possible_events[random_event]]"
	debug_message += "|||Picked:[picked_event?.event_type]"
	log_debug(debug_message)

	if(isnull(picked_event))
		return

	//The event will add itself to the MC's event list
	//and start working via the constructor.
	new picked_event.event_type()

	//moved this to proc/check_event()
	/*var/chance = possibleEvents[picked_event]
	var/base_chance = 0.4
	switch(length(player_list))
		if(5 to 10)
			base_chance = 0.6
		if(11 to 15)
			base_chance = 0.7
		if(16 to 20)
			base_chance = 0.8
		if(21 to 25)
			base_chance = 0.9
		if(26 to 30)
			base_chance = 1.0
		if(30 to 100000)
			base_chance = 1.1

	// Trigger the event based on how likely it currently is.
	if(!prob(chance * eventchance * base_chance / 100))
		return 0*/

	/*switch(picked_event)
		if("Meteor")
			priority_announce("Meteors have been detected on collision course with the station.", "Meteor Alert", 'sound/AI/meteors.ogg')
			spawn(100)
				meteor_wave(10)
				spawn_meteors()
			spawn(700)
				meteor_wave(10)
				spawn_meteors()
		if("Space Ninja")
			//Handled in ninja_spawning.dm. Doesn't announce arrival, all sneaky-like.
			space_ninja_arrival()
		if("Radiation")
			high_radiation_event()
		if("Virus")
			viral_outbreak()
		if("Alien")
			alien_infestation()
		if("Prison Break")
			prison_break()
		if("Carp")
			carp_migration()
		if("Lights")
			lightsout(1,2)
		if("Appendicitis")
			appendicitis()
		if("Ion Storm")
			IonStorm()
		if("Spacevine")
			spacevine_infestation()
		if("Communications")
			communications_blackout()
		if("Grid Check")
			grid_check()
		if("Meteor")
			meteor_shower()*/

	return TRUE

// Returns how many characters are currently active(not logged out, not AFK for more than 10 minutes)
// with each role, indexed by role.
// Note that this isn't sorted by department, because e.g. having a roboticist shouldn't make meteors spawn.
/proc/get_active_event_roles()
	var/list/active_roles = list()
	active_roles[EVENT_ROLE_ENGINEER] = 0
	active_roles[EVENT_ROLE_MEDICAL] = 0
	active_roles[EVENT_ROLE_SECURITY] = 0
	active_roles[EVENT_ROLE_SCIENTIST] = 0
	active_roles[EVENT_ROLE_AI] = 0
	active_roles[EVENT_ROLE_ROBOT] = 0
	active_roles[EVENT_ROLE_JANITOR] = 0
	active_roles[EVENT_ROLE_BOTANIST] = 0
	active_roles[EVENT_ROLE_MINER] = 0

	for_no_type_check(var/mob/M, GLOBL.player_list)
		if(!M.mind || !M.client || M.client.inactivity > 10 * 10 * 60) // longer than 10 minutes AFK counts them as inactive
			continue

		if(M.mind.assigned_job?.type in list(/datum/job/chief_engineer, /datum/job/engineer))
			active_roles[EVENT_ROLE_ENGINEER]++

		if(M.mind.assigned_job?.type in list(/datum/job/cmo, /datum/job/doctor))
			active_roles[EVENT_ROLE_MEDICAL]++

		if(M.mind.assigned_job?.title in GLOBL.security_positions)
			active_roles[EVENT_ROLE_SECURITY]++

		// Engineering, medical, security and mining cyborgs.
		if(isrobot(M))
			var/mob/living/silicon/robot/robot = M
			if(istype(robot.model, /obj/item/robot_model/engineering))
				active_roles[EVENT_ROLE_ENGINEER]++
			else if(istype(robot.model, /obj/item/robot_model/medical))
				active_roles[EVENT_ROLE_MEDICAL]++
			else if(istype(robot.model, /obj/item/robot_model/security))
				active_roles[EVENT_ROLE_SECURITY]++
			else if(istype(robot.model, /obj/item/robot_model/miner))
				active_roles[EVENT_ROLE_MINER]++

		if(M.mind.assigned_job?.type in list(/datum/job/rd, /datum/job/scientist))
			active_roles[EVENT_ROLE_SCIENTIST]++

		if(istype(M.mind.assigned_job, /datum/job/ai))
			active_roles[EVENT_ROLE_AI]++

		if(istype(M.mind.assigned_job, /datum/job/robot))
			active_roles[EVENT_ROLE_ROBOT]++

		if(istype(M.mind.assigned_job, /datum/job/janitor))
			active_roles[EVENT_ROLE_JANITOR]++

		if(istype(M.mind.assigned_job, /datum/job/hydro))
			active_roles[EVENT_ROLE_BOTANIST]++

		if(M.mind.assigned_job?.type in list(/datum/job/miningforeman, /datum/job/mining))
			active_roles[EVENT_ROLE_MINER]++

	return active_roles