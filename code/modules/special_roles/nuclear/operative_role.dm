/decl/special_role/operative
	name = "Nuclear Operative"

	role_type = SPECIAL_ROLE_NUCLEAR_OPERATIVE
	role_flag = BE_OPERATIVE

	report_name = "Syndicate operatives"
	report_game_mode = /datum/game_mode/nuclear

	antag_hud_icon_state = "hudsyndicate"
	ninja_hud_icon_state = "hudoperative"

	team_icon_state = "synd"
	team_roles = list(/decl/special_role/operative)

	panel_key = "nuclear"
	panel_title = "nuclear"
	panel_order = 5

	create_order = 8
	create_hidden = TRUE
	create_label = "Make Nuke Team (Requires Ghosts)"
	create_log_name = "a nuke team"
	create_amount = 5
	create_prompt = "Do you wish to be considered for a nuke team being sent in?"

	var/list/operative_spawns = list()

	var/nuke_code

/decl/special_role/operative/New()
	. = ..()
	nuke_code = "[rand(10000, 99999)]"

// Finds where the operatives start. Other things use these landmarks too, so this waits until there's an operative.
/decl/special_role/operative/proc/find_operative_spawns()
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
	if(is_leader)
		operative.mind.store_memory("<B>Syndicate Nuclear Bomb Code</B>: [nuke_code]", 0, 0)
		to_chat(operative, "The nuclear authorisation code is: <B>[nuke_code]</B>")
		var/obj/item/paper/P = new /obj/item/paper()
		P.info = "The nuclear authorisation code is: <b>[nuke_code]</b>"
		P.name = "nuclear bomb code"
		P.forceMove(operative.loc)

	show_objectives(operative)

/*
 * Admin Panel
 */
/decl/special_role/operative/get_panel_content(datum/mind/operative)
	if(!operative.has_special_role(type))
		return "[get_panel_link(operative, "nuclear", "operative")]|<b>NANOTRASEN</b>"

	. = "<b>OPERATIVE</b>|[get_panel_link(operative, "clear", "nanotrasen")]"
	. += "<br>[get_panel_link(operative, "lair", "To shuttle")], <a href='byond://?src=\ref[operative];common=undress'>undress</a>, [get_panel_link(operative, "dressup", "dress up")]."
	var/code = find_bomb_code()
	if(code)
		. += " Code is [code]. [get_panel_link(operative, "tellcode", "tell the code.")]"

/decl/special_role/operative/handle_panel_action(datum/mind/operative, mob/user, action)
	var/mob/living/carbon/human/body = operative.current
	switch(action)
		if("clear")
			if(remove_antagonist(operative))
				to_chat(body, SPAN_DANGER("<font size=3>You have been brainwashed! You are no longer a Syndicate operative!</font>"))
				log_admin("[key_name_admin(user)] has de-nuke op'ed [body].")
		if("nuclear")
			if(!operative.has_special_role(type) && setup_by_admin(body))
				log_admin("[key_name_admin(user)] has nuke op'ed [body].")
		if("lair")
			if(!length(operative_spawns))
				find_operative_spawns()
			body.forceMove(pick(operative_spawns))
		if("dressup")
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
		if("tellcode")
			var/code = find_bomb_code()
			if(code)
				operative.store_memory("<B>Syndicate Nuclear Bomb Code</B>: [code]", 0, 0)
				to_chat(body, "The nuclear authorisation code is: <B>[code]</B>.")
			else
				to_chat(user, SPAN_WARNING("No valid nuke found!"))

// Returns the code for the first nuclear bomb that has a usable one.
/decl/special_role/operative/proc/find_bomb_code()
	FOR_MACHINES_TYPED(bomb, /obj/machinery/nuclearbomb)
		if(length(bomb.r_code) <= 5 && bomb.r_code != "LOLNO" && bomb.r_code != "ADMIN")
			return bomb.r_code
	return null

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