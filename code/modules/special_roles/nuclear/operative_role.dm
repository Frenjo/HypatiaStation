/decl/special_role/operative
	name = "Nuclear Operative"

	role_type = SPECIAL_ROLE_NUCLEAR_OPERATIVE
	ban_name = "operative"
	role_flag = BE_OPERATIVE

	report_name = "Syndicate operatives"
	report_game_mode = /datum/game_mode/nuclear

	antag_hud_icon_state = "hudsyndicate"
	ninja_hud_icon_state = "hudoperative"

	team_icon_state = "synd"
	team_roles = list(/decl/special_role/operative)

	panel_order = 6
	can_give_in_panel = TRUE
	removal_text = "You have been brainwashed! You are no longer a Syndicate operative!"
	uses_uplink = TRUE

	create_order = 8
	create_label = "Make Nuke Team"
	create_log_name = "a nuke team"
	create_amount = 5
	create_prompt = "Do you wish to be considered for a nuke team being sent in?"

	keeps_job = FALSE

	var/list/operative_spawns = list()

	var/nuke_code

	var/nuke_off_station = 0 // Whether the bomb missed. 1 is close to the station and 2 is nowhere near it.
	var/syndies_didnt_escape = FALSE // Whether their shuttle was still on the station's level when the bomb went off.

/decl/special_role/operative/New()
	. = ..()
	nuke_code = "[rand(10000, 99999)]"

// One operative for every five players, with a team of between two and six.
/decl/special_role/operative/get_roundstart_amount(player_count)
	return clamp(ceil(player_count / 5), 2, 6)

/decl/special_role/operative/can_start_round()
	if(!length(operative_spawns))
		find_operative_spawns()
	if(length(operative_spawns))
		return TRUE

	message_admins(SPAN_DANGER("A starting location for the nuclear operatives could not be found, please report this bug!"))
	return FALSE

// The team shares a locker and a bomb.
/decl/special_role/operative/setup_pending()
	. = ..()
	var/obj/effect/landmark/uplink_locker = locate("landmark*Syndicate-Uplink")
	var/obj/effect/landmark/nuke_spawn = locate("landmark*Nuclear-Bomb")
	if(isnotnull(uplink_locker))
		new /obj/structure/closet/syndicate/nuclear(GET_TURF(uplink_locker))
	if(isnotnull(nuke_spawn) && length(operative_spawns))
		var/obj/machinery/nuclearbomb/the_bomb = new /obj/machinery/nuclearbomb(GET_TURF(nuke_spawn))
		the_bomb.r_code = nuke_code

// Loads the mothership if it hasn't been already, then finds where the operatives start.
/decl/special_role/operative/proc/find_operative_spawns()
	load_base(/datum/map_template/base/syndicate_mothership)
	for_no_type_check(var/obj/effect/landmark/A, GLOBL.landmark_list)
		if(A.name == "Syndicate-Spawn")
			operative_spawns += GET_TURF(A)
			qdel(A)
			continue

/decl/special_role/operative/setup(mob/living/carbon/human/operative)
	. = ..()
	if(!length(operative_spawns))
		find_operative_spawns()

	var/static/spawnpos = 1
	if(spawnpos > length(operative_spawns))
		spawnpos = 1

	operative.forceMove(operative_spawns[spawnpos])
	operative.real_name = "[syndicate_name()] Operative" // placeholder while we get their actual name
	assign_name(operative)

	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		forge_syndicate_objectives(operative)
	strip_equipment(operative)
	operative.equip_outfit(/decl/hierarchy/outfit/syndicate/nuclear)
	greet_operative(operative, spawnpos == 1)
	spawnpos++

/decl/special_role/operative/proc/assign_name(mob/living/carbon/human/operative)
	set waitfor = FALSE

	var/choose_name = input(operative, "You are a [syndicate_name()] agent! What is your name?", "Choose a name") as text
	if(!choose_name)
		return
	operative.name = choose_name
	operative.real_name = choose_name

/decl/special_role/operative/proc/forge_syndicate_objectives(mob/living/carbon/human/operative)
	add_objective(operative.mind, /datum/objective/nuclear)

/decl/special_role/operative/proc/greet_operative(mob/living/carbon/human/operative, is_leader = FALSE)
	to_chat(operative, SPAN_DANGER("<font size=3>You are a [syndicate_name()] [is_leader ? "leader" : "agent"].</font>"))
	operative.mind.store_memory("<B>Syndicate Nuclear Bomb Code</B>: [nuke_code]")
	to_chat(operative, "The nuclear authorisation code is: <B>[nuke_code]</B>")
	if(is_leader)
		var/obj/item/paper/P = new /obj/item/paper()
		P.info = "The nuclear authorisation code is: <b>[nuke_code]</b>"
		P.name = "nuclear bomb code"
		P.forceMove(operative.loc)

	show_objectives(operative)

/*
 * Round Ending
 */
/decl/special_role/operative/declare_result()
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return
	var/disk_rescued = 1
	for(var/obj/item/disk/nuclear/D in GLOBL.movable_atom_list)
		var/area/disk_area = GET_AREA(D)
		if(!HAS_AREA_FLAGS(disk_area, AREA_FLAG_IS_CENTCOM))
			disk_rescued = 0
			break
	var/crew_evacuated = global.PCemergency.returned()
	var/operatives_are_dead = !is_anybody_alive()
	var/station_was_nuked = global.PCticker.mode.station_was_nuked

	if(!disk_rescued && station_was_nuked && !syndies_didnt_escape)
		feedback_set_details("round_end_result", "win - syndicate nuke")
		to_world("<FONT size = 3><B>Syndicate Major Victory!</B></FONT>")
		to_world("<B>[syndicate_name()] operatives have destroyed [station_name()]!</B>")

	else if(!disk_rescued && station_was_nuked && syndies_didnt_escape)
		feedback_set_details("round_end_result", "halfwin - syndicate nuke - did not evacuate in time")
		to_world("<FONT size = 3><B>Total Annihilation</B></FONT>")
		to_world("<B>[syndicate_name()] operatives destroyed [station_name()] but did not leave the area in time and got caught in the explosion.</B> Next time, don't lose the disk!")

	else if(!disk_rescued && !station_was_nuked && nuke_off_station && !syndies_didnt_escape)
		feedback_set_details("round_end_result", "halfwin - blew wrong station")
		to_world("<FONT size = 3><B>Crew Minor Victory</B></FONT>")
		to_world("<B>[syndicate_name()] operatives secured the authentication disk but blew up something that wasn't [station_name()].</B> Next time, don't lose the disk!")

	else if(!disk_rescued && !station_was_nuked && nuke_off_station && syndies_didnt_escape)
		feedback_set_details("round_end_result", "halfwin - blew wrong station - did not evacuate in time")
		to_world("<FONT size = 3><B>[syndicate_name()] operatives have earned a Darwin Award!</B></FONT>")
		to_world("<B>[syndicate_name()] operatives blew up something that wasn't [station_name()] and got caught in the explosion.</B> Next time, don't lose the disk!")

	else if(disk_rescued && operatives_are_dead)
		feedback_set_details("round_end_result", "loss - evacuation - disk secured - syndi team dead")
		to_world("<FONT size = 3><B>Crew Major Victory!</B></FONT>")
		to_world("<B>The Research Staff have saved the disk and killed the [syndicate_name()] Operatives</B>")

	else if(disk_rescued)
		feedback_set_details("round_end_result", "loss - evacuation - disk secured")
		to_world("<FONT size = 3><B>Crew Major Victory</B></FONT>")
		to_world("<B>The Research Staff have saved the disk and stopped the [syndicate_name()] Operatives!</B>")

	else if(!disk_rescued && operatives_are_dead)
		feedback_set_details("round_end_result", "loss - evacuation - disk not secured")
		to_world("<FONT size = 3><B>Syndicate Minor Victory!</B></FONT>")
		to_world("<B>The Research Staff failed to secure the authentication disk but did manage to kill most of the [syndicate_name()] Operatives!</B>")

	else if(!disk_rescued && crew_evacuated)
		feedback_set_details("round_end_result", "halfwin - detonation averted")
		to_world("<FONT size = 3><B>Syndicate Minor Victory!</B></FONT>")
		to_world("<B>[syndicate_name()] operatives recovered the abandoned authentication disk but detonation of [station_name()] was averted.</B> Next time, don't lose the disk!")

	else if(!disk_rescued && !crew_evacuated)
		feedback_set_details("round_end_result","halfwin - interrupted")
		to_world("<FONT size = 3><B>Neutral Victory</B></FONT>")
		to_world("<B>The round was mysteriously interrupted!</B>")

/*
 * Admin Panel
 */
/decl/special_role/operative/get_panel_tools(datum/mind/operative)
	return list(
		list(get_antagonist_panel_button("Undress", alist("common" = "undress")), get_panel_button("Dress Up", "dressup")),
		list(get_panel_button("To Mothership", "lair"))
	)

/decl/special_role/operative/handle_panel_action(datum/mind/operative, mob/user, action)
	var/mob/living/carbon/human/body = operative.current
	switch(action)
		if("lair")
			if(!length(operative_spawns))
				find_operative_spawns()
			if(!length(operative_spawns))
				to_chat(user, SPAN_WARNING("The Syndicate mothership couldn't be loaded!"))
				return
			body.forceMove(pick(operative_spawns))
		if("dressup")
			if(!ishuman(body))
				return
			qdel(body.belt)
			qdel(body.back)
			qdel(body.l_ear)
			qdel(body.r_ear)
			qdel(body.gloves)
			qdel(body.head)
			qdel(body.shoes)
			qdel(body.id_store)
			qdel(body.wear_suit)
			qdel(body.wear_uniform)

			if(!body.equip_outfit(/decl/hierarchy/outfit/syndicate/nuclear))
				to_chat(user, SPAN_WARNING("Equipping a Syndicate failed!"))
		else
			..()

/decl/special_role/operative/setup_by_admin(mob/living/carbon/human/operative)
	update_nuke_code()
	return ..()

// Makes sure that the code is for a real bomb, by using the station's one if the Syndicate don't have their own.
/decl/special_role/operative/proc/update_nuke_code()
	var/station_code
	FOR_MACHINES_TYPED(bomb, /obj/machinery/nuclearbomb)
		if(bomb.r_code == nuke_code)
			return
		if(isnull(station_code) && isstationlevel(GET_TURF_Z(bomb)) && isnotnull(text2num(bomb.r_code)))
			station_code = bomb.r_code
	if(isnotnull(station_code))
		nuke_code = station_code

/*
 * Antagonist Creation
 */
/decl/special_role/operative/create_antagonists()
	. = ..()
	if(!.)
		return

	var/obj/effect/landmark/nuke_spawn = locate("landmark*Nuclear-Bomb")
	var/obj/effect/landmark/closet_spawn = locate("landmark*Nuclear-Closet") || locate("landmark*Syndicate-Uplink")
	if(isnotnull(nuke_spawn))
		var/obj/item/paper/P = new /obj/item/paper(GET_TURF(nuke_spawn))
		P.info = "Sadly, the Syndicate could not get you a nuclear bomb. We have, however, acquired the arming code for the station's onboard nuke. The nuclear authorisation code is: <b>[nuke_code]</b>"
		P.name = "nuclear bomb code and instructions"
	if(isnotnull(closet_spawn))
		new /obj/structure/closet/syndicate/nuclear(GET_TURF(closet_spawn))

	for_no_type_check(var/obj/effect/landmark/L, GLOBL.landmark_list.Copy())
		if(L.name == "Syndicate-Gear-Closet")
			new /obj/structure/closet/syndicate/personal(L.loc)
			qdel(L)
		else if(L.name == "Syndicate-Bomb")
			new /obj/effect/spawner/newbomb/timer/syndicate(L.loc)
			qdel(L)

	FOR_MACHINES_TYPED(bomb, /obj/machinery/nuclearbomb)
		bomb.r_code = nuke_code // All the nukes are set to this code.