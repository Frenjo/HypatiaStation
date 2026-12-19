/*
 * Fun Secrets
 */
// These share a line in the panel.
/decl/hierarchy/admin_secret/fun/remove
	name = "Remove"

/decl/hierarchy/admin_secret/fun/remove/uniforms
	name = "Remove 'Internal' Clothing"
	button_text = "'Internal' Clothing"
	feedback_code = "SC"
	announce = TRUE

/decl/hierarchy/admin_secret/fun/remove/uniforms/execute(mob/user, datum/admins/admin)
	for(var/obj/item/clothing/under/O in GLOBL.movable_atom_list)
		qdel(O)
	return TRUE

/decl/hierarchy/admin_secret/fun/remove/clothing
	name = "Remove ALL Clothing"
	button_text = "ALL Clothing"
	feedback_code = "SAC"
	announce = TRUE

/decl/hierarchy/admin_secret/fun/remove/clothing/execute(mob/user, datum/admins/admin)
	for(var/obj/item/clothing/O in GLOBL.movable_atom_list)
		qdel(O)
	return TRUE

/decl/hierarchy/admin_secret/fun/remove/firesuits
	name = "Remove Firesuits, Grilles, and Pods"
	button_text = "Firesuits, Grilles, and Pods"
	feedback_code = "SC1"

/decl/hierarchy/admin_secret/fun/remove/firesuits/execute(mob/user, datum/admins/admin)
	for(var/obj/item/clothing/suit/fire/O in GLOBL.movable_atom_list)
		qdel(O)
	for(var/obj/structure/grille/O in GLOBL.movable_atom_list)
		qdel(O)
/*	for(var/obj/machinery/vehicle/pod/O in world)
		for(var/mob/M in src)
			M.forceMove(loc)
			if (M.client)
				M.client.perspective = MOB_PERSPECTIVE
				M.client.eye = M
		del(O)
	ok = 1*/
	return TRUE

/decl/hierarchy/admin_secret/fun/monkeys
	name = "Turn All Humans Into Monkeys"
	feedback_code = "M"
	announce = TRUE

/decl/hierarchy/admin_secret/fun/monkeys/execute(mob/user, datum/admins/admin)
	for(var/mob/living/carbon/human/H in GLOBL.mob_list)
		spawn(0)
			H.monkeyize()
	return TRUE

/decl/hierarchy/admin_secret/fun/corgis
	hidden = TRUE
	name = "Turn All Humans Into Corgis"
	feedback_code = "M"
	announce = TRUE

/decl/hierarchy/admin_secret/fun/corgis/execute(mob/user, datum/admins/admin)
	for(var/mob/living/carbon/human/H in GLOBL.mob_list)
		spawn(0)
			H.corgize()
	return TRUE

// These share a line in the panel.
/decl/hierarchy/admin_secret/fun/area_power
	name = "Make All Areas"

/decl/hierarchy/admin_secret/fun/area_power/restore
	name = "Make All Areas Powered"
	button_text = "Powered"
	feedback_code = "P"

/decl/hierarchy/admin_secret/fun/area_power/restore/execute(mob/user, datum/admins/admin)
	log_admin("[key_name(user)] made all areas powered")
	message_admins(SPAN_INFO("[key_name_admin(user)] made all areas powered"))
	power_restore()
	return TRUE

/decl/hierarchy/admin_secret/fun/area_power/remove
	name = "Make All Areas Unpowered"
	button_text = "Unpowered"
	feedback_code = "UP"

/decl/hierarchy/admin_secret/fun/area_power/remove/execute(mob/user, datum/admins/admin)
	log_admin("[key_name(user)] made all areas unpowered")
	message_admins(SPAN_INFO("[key_name_admin(user)] made all areas unpowered."))
	power_failure()
	return TRUE

/decl/hierarchy/admin_secret/fun/power_smes
	name = "Power All SMES"
	feedback_code = "QP"

/decl/hierarchy/admin_secret/fun/power_smes/execute(mob/user, datum/admins/admin)
	log_admin("[key_name(user)] made all SMESs powered")
	message_admins(SPAN_INFO("[key_name_admin(user)] made all SMESs powered."))
	power_restore_quick()
	return TRUE

/decl/hierarchy/admin_secret/fun/triple_ai
	name = "Triple AI Mode"
	feedback_code = "TriAI"

/decl/hierarchy/admin_secret/fun/triple_ai/get_button(datum/admins/admin)
	if(global.PCticker?.current_state == GAME_STATE_PLAYING || global.PCticker?.current_state == GAME_STATE_FINISHED)
		return "<s><a>[name]</a></s> <i><b>(needs to be used in the lobby)</b></i>"
	return "[..()] <i>(needs to be used in the lobby)</i>"

/decl/hierarchy/admin_secret/fun/triple_ai/execute(mob/user, datum/admins/admin)
	user.client.triple_ai()
	return TRUE

/decl/hierarchy/admin_secret/fun/all_traitors
	name = "Everyone Is The Traitor"
	feedback_code = "TA"

/decl/hierarchy/admin_secret/fun/all_traitors/can_activate(mob/user)
	if(!global.PCticker)
		alert(user, "The game hasn't started yet!")
		return FALSE
	return TRUE

/decl/hierarchy/admin_secret/fun/all_traitors/execute(mob/user, datum/admins/admin)
	// TODO: This needs to have the "write an objective" text box put back in later.
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	for(var/mob/living/alive in GLOBL.player_list)
		if(alive.stat == DEAD || isnull(alive.client) || isnull(alive.mind))
			continue
		if(is_special_character(alive))
			continue
		traitor_role.setup(alive)
	message_admins(SPAN_INFO("[key_name_admin(user)] used everyone is a traitor secret. Objectives are random!"))
	log_admin("[key_name(user)] used everyone is a traitor secret. Objectives are random!")
	return TRUE

/decl/hierarchy/admin_secret/fun/only_one
	name = "There Can Only Be One!"
	feedback_code = "OO"

/decl/hierarchy/admin_secret/fun/only_one/execute(mob/user, datum/admins/admin)
	user.client.only_one()
	message_admins("[key_name_admin(user)] has triggered a battle to the death (only one)")
	return TRUE

/decl/hierarchy/admin_secret/fun/ghost_mode
	name = "Ghost Mode"
	feedback_code = "FL"

/decl/hierarchy/admin_secret/fun/ghost_mode/execute(mob/user, datum/admins/admin)
	var/static/list/excluded_areas = list(
		"Space", "Engine Walls", "Chemical Lab Test Chamber", "Escape Shuttle", "Arrival Area",
		"Arrival Shuttle", "start area", "Engine Combustion Chamber"
	)

	while(!user.stat) //knock yourself out to stop the ghosts
		for_no_type_check(var/mob/M, GLOBL.player_list)
			if(M.stat == DEAD || !prob(25))
				continue
			var/area/affected_area = GET_AREA(M)
			if(affected_area.name in excluded_areas)
				continue

			affected_area.power_channels[LIGHT] = FALSE
			affected_area.power_change()
			spawn(rand(55, 185))
				affected_area.power_channels[LIGHT] = TRUE
				affected_area.power_change()

			switch(rand(1, 4))
				if(1)
					to_chat(M, SPAN_INFO("You shudder as if cold..."))
				if(2)
					to_chat(M, SPAN_INFO("You feel something gliding across your back..."))
				if(3)
					M.show_message(SPAN_INFO("Your eyes twitch, you feel like something you can't see is here..."), 1)
				if(4)
					M.show_message(SPAN_INFO("You notice something moving out of the corner of your eye, but nothing is there..."), 1)
			for(var/obj/W in orange(5, M))
				if(prob(25) && !W.anchored)
					step_rand(W)
		sleep(rand(100, 1000))

	for_no_type_check(var/mob/M, GLOBL.player_list)
		if(M.stat != DEAD)
			to_chat(M, SPAN_INFO("The chilling wind suddenly stops..."))
	return TRUE

// These share a line in the panel.
/decl/hierarchy/admin_secret/fun/make_all
	name = "Make All"

/decl/hierarchy/admin_secret/fun/make_all/brain_damaged
	name = "Make All Players Brain-Damaged"
	button_text = "Players Brain-Damaged"
	feedback_code = "RET"

/decl/hierarchy/admin_secret/fun/make_all/brain_damaged/execute(mob/user, datum/admins/admin)
	for(var/mob/living/carbon/human/H in GLOBL.player_list)
		to_chat(H, SPAN_DANGER("You suddenly feel stupid."))
		H.setBrainLoss(60)
	message_admins("[key_name_admin(user)] gave everybody brain damage")
	return TRUE

/decl/hierarchy/admin_secret/fun/make_all/fake_guns
	name = "Make All Items Look Like Guns"
	button_text = "Items Look Like Guns"
	feedback_code = "FG"

/decl/hierarchy/admin_secret/fun/make_all/fake_guns/execute(mob/user, datum/admins/admin)
	for(var/obj/item/W in GLOBL.movable_atom_list)
		if(istype(W, /obj/item/clothing) || istype(W, /obj/item/card/id) || istype(W, /obj/item/disk) || istype(W, /obj/item/tank))
			continue
		W.icon = 'icons/obj/weapons/gun.dmi'
		W.icon_state = "revolver"
		W.item_state = "gun"
	message_admins("[key_name_admin(user)] made every item look like a gun")
	return TRUE

/decl/hierarchy/admin_secret/fun/anime_mode
	name = "Japanese Animes Mode"
	feedback_code = "SG"

/decl/hierarchy/admin_secret/fun/anime_mode/execute(mob/user, datum/admins/admin)
	for(var/obj/item/clothing/under/W in GLOBL.movable_atom_list)
		W.icon_state = "schoolgirl"
		W.item_state = "w_suit"
		W.item_color = "schoolgirl"
	message_admins("[key_name_admin(user)] activated Japanese Animes mode")
	SOUND_TO(world, 'sound/AI/animes.ogg')
	return TRUE

/decl/hierarchy/admin_secret/fun/egalitarian_mode //SCRAW
	name = "Egalitarian Station Mode"
	feedback_code = "EgL"

/decl/hierarchy/admin_secret/fun/egalitarian_mode/execute(mob/user, datum/admins/admin)
	for_no_type_check(var/obj/machinery/door/airlock/W, GLOBL.airlocks_list)
		var/area/A = GET_AREA(W)
		if(isstationlevel(W.z) && !istype(A, /area/station/command) && !istype(A, /area/station/crew) && !istype(A, /area/external/prison))
			W.req_access = list()
	message_admins("[key_name_admin(user)] activated Egalitarian Station mode")
	priority_announce(
		"CentCom airlock control override activated. Please take this time to get acquainted with your coworkers.",
		sound = 'sound/AI/commandreport.ogg'
	)
	return TRUE

/decl/hierarchy/admin_secret/fun/dorf_mode
	hidden = TRUE
	name = "Dorf Mode"
	feedback_code = "DF"

/decl/hierarchy/admin_secret/fun/dorf_mode/execute(mob/user, datum/admins/admin)
	for(var/mob/living/carbon/human/B in GLOBL.mob_list)
		B.f_style = "Dward Beard"
		B.update_hair()
	message_admins("[key_name_admin(user)] activated dorf mode")
	return TRUE

// These share a line in the panel.
/decl/hierarchy/admin_secret/fun/lights
	name = "All Lights"

/decl/hierarchy/admin_secret/fun/lights/break_all
	name = "Break All Lights"
	button_text = "Break"
	feedback_code = "BO"

/decl/hierarchy/admin_secret/fun/lights/break_all/execute(mob/user, datum/admins/admin)
	message_admins("[key_name_admin(user)] broke all lights.")
	FOR_MACHINES_SUBTYPED(apc, /obj/machinery/power/apc)
		apc.overload_lighting()
	return TRUE

/decl/hierarchy/admin_secret/fun/lights/fix_all
	name = "Fix All Lights"
	button_text = "Fix"
	feedback_code = "WO"

/decl/hierarchy/admin_secret/fun/lights/fix_all/execute(mob/user, datum/admins/admin)
	FOR_MACHINES_SUBTYPED(fixture, /obj/machinery/light)
		fixture.fix()
	message_admins("[key_name_admin(user)] fixed all lights.")
	return TRUE

/decl/hierarchy/admin_secret/fun/friend_ai
	name = "Best Friend AI"
	feedback_code = "FA"

/decl/hierarchy/admin_secret/fun/friend_ai/execute(mob/user, datum/admins/admin)
	for(var/mob/dead/ai_eye/aE in GLOBL.mob_list)
		aE.icon_state = "ai_friend"
	var/obj/machinery/computer/communications/comms = pick(GLOBL.communications_consoles)
	comms?.post_status("friend_computer")
	message_admins("[key_name_admin(user)] turned all AIs into best friends.")
	return TRUE

/decl/hierarchy/admin_secret/fun/floor_lava
	name = "The Floor is Lava!"
	note = "<font color='red'><i>(DANGEROUS: extremely lame)</i></font>"
	feedback_code = "LF"

/decl/hierarchy/admin_secret/fun/floor_lava/can_activate(mob/user)
	if(floorIsLava)
		to_chat(user, SPAN_WARNING("The floor is lava already."))
		return FALSE
	return TRUE

/decl/hierarchy/admin_secret/fun/floor_lava/execute(mob/user, datum/admins/admin)
	//Options
	var/duration = input(user, "How long will the lava last? (in seconds)", "Length", 180) as num
	duration = min(abs(duration), 1200)

	var/damage = input(user, "How deadly will the lava be?", "Damage", 2) as num
	damage = min(abs(damage), 100)

	var/sure = alert(user, "Are you sure you want to do this?", "Confirmation", "YES!", "Nah")
	if(sure == "Nah")
		return FALSE

	floorIsLava = 1
	message_admins("[key_name_admin(user)] made the floor LAVA! It'll last [duration] seconds and it will deal [damage] damage to everyone.")

	for(var/turf/open/floor/F in GLOBL.open_turf_list)
		if(isstationlevel(F.z))
			F.name = "lava"
			F.desc = "The floor is LAVA!"
			F.add_overlay("lava")
			F.lava = 1

	spawn(0)
		for(var/i in 1 to duration) // 180 = 3 minutes
			if(damage)
				burn_everyone(damage)
			sleep(1 SECOND)

		for(var/turf/open/floor/F in GLOBL.open_turf_list) // Reset everything.
			if(isstationlevel(F.z))
				F.name = initial(F.name)
				F.desc = initial(F.desc)
				F.cut_overlays()
				F.lava = 0
				F.update_icon()
		floorIsLava = 0
	return FALSE // The message above is enough.

// Burns everyone who's standing on the lava.
/decl/hierarchy/admin_secret/fun/floor_lava/proc/burn_everyone(damage)
	for(var/mob/living/carbon/L in GLOBL.living_mob_list)
		if(!isfloorturf(L.loc)) // Are they on LAVA?!
			continue
		var/turf/open/floor/F = L.loc
		if(!F.lava)
			continue

		var/safe = FALSE
		for(var/obj/structure/O in F.contents)
			if(O.level > F.level && !istype(O, /obj/structure/window)) // Something to stand on and it isn't under the floor!
				safe = TRUE
				break
		if(!safe)
			L.adjustFireLoss(damage)

// This is from before secrets were decls and hasn't been used for a long time.
//if("shockwave")
//	ok = 1
//	to_world("\red <B><big>ALERT: STATION STRESS CRITICAL</big></B>")
//	sleep(60)
//	to_world("\red <B><big>ALERT: STATION STRESS CRITICAL. TOLERABLE LEVELS EXCEEDED!</big></B>")
//	sleep(80)
//	to_world("\red <B><big>ALERT: STATION STRUCTURAL STRESS CRITICAL. SAFETY MECHANISMS FAILED!</big></B>")
//	sleep(40)
//	for_no_type_check(var/mob/M, GLOBL.mob_list)
//		shake_camera(M, 400, 1)
//	for(var/obj/structure/window/W in GLOBL.movable_atom_list)
//		spawn(0)
//			sleep(rand(10,400))
//			W.ex_act(rand(2,1))
//	for(var/obj/structure/grille/G in GLOBL.movable_atom_list)
//		spawn(0)
//			sleep(rand(20,400))
//			G.ex_act(rand(2,1))
//	for(var/obj/machinery/door/D in GLOBL.machines)
//		spawn(0)
//			sleep(rand(20,400))
//			D.ex_act(rand(2,1))
//	for(var/turf/station/floor/Floor in GLOBL.open_turf_list)
//		spawn(0)
//			sleep(rand(30,400))
//			Floor.ex_act(rand(2,1))
//	for(var/obj/structure/cable/Cable in GLOBL.cable_list)
//		spawn(0)
//			sleep(rand(30,400))
//			Cable.ex_act(rand(2,1))
//	for(var/obj/structure/closet/Closet in GLOBL.movable_atom_list)
//		spawn(0)
//			sleep(rand(30,400))
//			Closet.ex_act(rand(2,1))
//	for(var/obj/machinery/Machinery in GLOBL.machines)
//		spawn(0)
//			sleep(rand(30,400))
//			Machinery.ex_act(rand(1,3))
//	for(var/turf/station/wall/Wall in world)
//		spawn(0)
//			sleep(rand(30,400))
//			Wall.ex_act(rand(2,1))