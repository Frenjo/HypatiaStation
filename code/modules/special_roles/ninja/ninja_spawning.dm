/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
+++++++++++++++++++++++++++++++++//                     //+++++++++++++++++++++++++++++++++
=====================================SPACE NINJA SETUP=====================================
___________________________________________________________________________________________
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Spawning ninjas, from the random event and by admins.
*/

//=======//RANDOM EVENT//=======//

GLOBAL_GLOBL_INIT(toggle_space_ninja, FALSE)	//If ninjas can spawn or not.
GLOBAL_GLOBL_INIT(sent_ninja_to_station, FALSE)	//If a ninja is already on the station.

/decl/random_event/space_ninja
	event_type = /datum/round_event/space_ninja
	role_weights = list(EVENT_ROLE_SECURITY = 1)
	required_role = EVENT_ROLE_SECURITY
	minimum_role_count = 5

/decl/random_event/space_ninja/can_occur(list/active_roles)
	return ..() && GLOBL.toggle_space_ninja && !GLOBL.sent_ninja_to_station

/datum/round_event/space_ninja/setup()
	space_ninja_arrival()

/proc/space_ninja_arrival(assign_key = null, assign_mission = null)
	// ID index of which ninja selection is being ran
	var/static/ninja_selection_id = 1
	// ID of the ninja selection process that has been confirmed by the player, so a player can't accept the role of a latter ninja selection or whatever
	var/static/ninja_confirmed_selection = 0
	// Prevents this proc from running if it's already being ran
	var/static/ninja_selection_active = FALSE

	if(ninja_selection_active)
		to_chat(usr, SPAN_WARNING("Ninja selection already in progress. Please wait until it ends."))
		return

	var/ninja_key = assign_key
	var/mob/candidate_mob

	if(!ninja_key)
		var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		var/list/candidates = list()	//list of candidate keys
		for(var/mob/dead/ghost/observer in GLOBL.player_list)
			if(!observer.client || observer.client.holder || observer.client.is_afk())
				continue
			if(!(observer.client.prefs.be_special & BE_NINJA) || ninja_role.is_banned(observer))
				continue
			if(observer.mind?.current?.stat != DEAD)
				continue
			candidates += observer

		if(!length(candidates))
			return

		candidates = shuffle(candidates)//Incorporating Donkie's list shuffle
		while(!ninja_key && length(candidates))
			candidate_mob = pick_n_take(candidates)
			if(sd_Alert(candidate_mob, "Would you like to spawn as a space ninja?", buttons = list("Yes", "No"), duration = 150) == "Yes")
				ninja_key = candidate_mob.key

		if(!ninja_key)
			return

	candidate_mob ||= get_mob_by_key(ninja_key)
	if(!candidate_mob || !candidate_mob.client)
		to_chat(usr, SPAN_WARNING("The randomly chosen mob was not found in the second check."))
		return

	ninja_selection_active = TRUE
	ninja_selection_id++
	var/this_selection_id = ninja_selection_id

	spawn(1)
		if(alert(candidate_mob, "You have been selected to play as a space ninja. Would you like to play as this role? (You have 30 seconds to accept - You will spawn in 30 seconds if you accept)",,"Yes", "No") != "Yes")
			to_chat(usr, SPAN_WARNING("The selected candidate for space ninja declined."))
			return

		ninja_confirmed_selection = this_selection_id

	spawn(30 SECONDS)
		if(!ninja_selection_active || (this_selection_id != ninja_selection_id ))
			ninja_selection_active = FALSE
			to_chat(candidate_mob, SPAN_WARNING("Sorry, you were too late. You only had 30 seconds to accept."))
			return

		if(ninja_confirmed_selection != ninja_selection_id)
			ninja_selection_active = FALSE
			to_chat(usr, SPAN_WARNING("The ninja did not accept the role in time."))
			return

		ninja_selection_active = FALSE

		//The ninja will be created on the right spawn point or at late join.
		var/mob/living/carbon/human/new_ninja = create_space_ninja()
		if(isnull(new_ninja))
			to_chat(usr, SPAN_WARNING("Failed to spawn the space ninja, likely due to no spawn points being available."))

		else
			new_ninja.key = ninja_key
			var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			ninja_role.give_mission(new_ninja, pick(NINJA_HEEL, NINJA_FACE), assign_mission)

		GLOBL.sent_ninja_to_station = TRUE // And we're done.

//=======//CURRENT PLAYER VERB//=======//

/client/proc/cmd_admin_ninjafy(mob/M in GLOBL.player_list)
	set category = null
	set name = "Make Space Ninja"

	if(!global.PCticker)
		alert(src, "Wait until the game starts")
		return
	if(!GLOBL.toggle_space_ninja)
		alert(src, "Space Ninjas spawning is disabled.")
		return

	var/confirm = alert(src, "You sure?", "Confirm", "Yes", "No")
	if(confirm != "Yes")
		return

	if(M.is_person())
		var/mob/living/carbon/human/new_ninja = M
		log_admin("[key_name(src)] turned [M.key] into a Space Ninja.")
		spawn(10)
			// throw out all this garbage
			qdel(new_ninja.wear_uniform)
			qdel(new_ninja.wear_suit)
			qdel(new_ninja.wear_mask)
			qdel(new_ninja.head)
			qdel(new_ninja.shoes)
			qdel(new_ninja.gloves)
			// give em the suit and whatnot. does not give out objectives
			var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			ninja_role.setup(new_ninja)

	else
		alert(src, "Invalid mob")

//=======//CURRENT GHOST VERB//=======//

/client/proc/send_space_ninja()
	set category = PANEL_FUN
	set name = "Spawn Space Ninja"
	set desc = "Spawns a space ninja for when you need a teenager with attitude."
	set popup_menu = 0

	if(!holder)
		FEEDBACK_COMMAND_ADMIN_ONLY(src)
		return
	if(!global.PCticker.mode)
		alert(src, "The game hasn't started yet!")
		return
	if(!GLOBL.toggle_space_ninja)
		alert(src, "Space Ninjas spawning is disabled.")
		return
	if(alert(src, "Are you sure you want to send in a space ninja?", , "Yes", "No") == "No")
		return

	var/mission
	while(!mission)
		mission = copytext(sanitize(input(src, "Please specify which mission the space ninja shall undertake.", "Specify Mission", "")), 1, MAX_MESSAGE_LEN)
		if(!mission)
			if(alert(src, "Error, no mission set. Do you want to exit the setup process?",,"Yes","No")=="Yes")
				return

	var/input = ckey(input(src, "Pick character to spawn as the Space Ninja", "Key", ""))
	if(!input)
		return

	space_ninja_arrival(input, mission)

	message_admins("\blue [key_name_admin(key)] has spawned [input] as a Space Ninja.<br>Their <b>mission</b> is: [mission]")
	log_admin("[key] used Spawn Space Ninja.")

	return

//=======//NINJA CREATION PROCS//=======//

/proc/find_ninja_start()
	if(!length(GLOBL.ninjastart))
		// Until such a time as people want to place ninja spawn points, carpspawn will do fine.
		for_no_type_check(var/obj/effect/landmark/carpmark, GLOBL.landmark_list)
			if(carpmark.name == "carpspawn")
				GLOBL.ninjastart |= carpmark

	if(length(GLOBL.ninjastart))
		return pick(GLOBL.ninjastart)
	else if(length(GLOBL.latejoin))
		return pick(GLOBL.latejoin)

	return null

/proc/create_space_ninja(obj/spawn_point = find_ninja_start())
	if(isnull(spawn_point))
		warning("No spawnable locations could be found for the space ninja.")
		message_admins("No spawnable locations could be found for the space ninja.")
		return null

	var/mob/living/carbon/human/new_ninja = new /mob/living/carbon/human(spawn_point.loc)
	var/ninja_title = pick(GLOBL.ninja_titles)
	var/ninja_name = pick(GLOBL.ninja_names)
	new_ninja.gender = pick(MALE, FEMALE)

	var/datum/preferences/A = new /datum/preferences()//Randomize appearance for the ninja.
	A.randomize_appearance_for(new_ninja)
	new_ninja.real_name = "[ninja_title] [ninja_name]"
	new_ninja.dna.ready_dna(new_ninja)

	var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	ninja_role.setup(new_ninja)
	// all this does is set up the ninja it doesn't give them objectives or anything

	return new_ninja