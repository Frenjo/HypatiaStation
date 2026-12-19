// To add a rev to the list of revolutionaries, make sure it's rev (with if(IS_GAME_MODE(/datum/game_mode/revolution))),
// then call ticker.mode:add_revolutionary(_THE_PLAYERS_MIND_)
// nothing else needs to be done, as that proc will check if they are a valid target.
// Just make sure the converter is a head before you call it!
// To remove a rev (from brainwashing or w/e), call ticker.mode:remove_revolutionary(_THE_PLAYERS_MIND_),
// this will also check they're not a head, so it can just be called freely
// If the rev icons start going wrong for some reason, then update_team_icons() can be called on the revolutionary role to correct them.
// If the game somtimes isn't registering a win properly, then ticker.mode.check_win() isn't being called somewhere.

/datum/game_mode/revolution
	name = "revolution"
	config_tag = "revolution"

	required_players = 4
	required_players_secret = 15
	required_enemies = 3
	recommended_enemies = 3

	uplink_welcome = "AntagCorp Uplink Console:"
	uplink_uses = 10

	var/finished = 0
	var/checkwin_counter = 0
	var/max_headrevs = 3

///////////////////////////
//Announces the game type//
///////////////////////////
/datum/game_mode/revolution/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Revolution!</B>"
	. += "<B>Some crewmembers are attempting to start a revolution!</B>"
	. += "<B>Revolutionaries:</B> Kill the Captain, HoP, HoS, CE, RD and CMO. Convert other crewmembers (excluding heads of staff and security officers) to your cause by flashing them. Protect your leaders."
	. += "<B>Personnel:</B> Protect the heads of staff. Kill the leaders of the revolution, and brainwash the other revolutionaries (by beating them in the head)."


///////////////////////////////////////////////////////////////////////////////
//Gets the round setup, cancelling if there's not enough players at the start//
///////////////////////////////////////////////////////////////////////////////
/datum/game_mode/revolution/pre_setup()
	var/head_check = 0
	for(var/mob/dead/new_player/player in GLOBL.dead_mob_list)
		if(player.mind.assigned_job?.head_position)
			head_check = 1
			break

	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/list/datum/mind/possible_headrevs = get_players_for_role(/decl/special_role/revolutionary)

	for(var/i in 1 to max_headrevs)
		if(!length(possible_headrevs))
			break
		var/datum/mind/lenin = pick(possible_headrevs)
		possible_headrevs -= lenin
		head_role.pending_antagonists += lenin

	if(!length(head_role.pending_antagonists) || !head_check)
		return 0
	return 1


/datum/game_mode/revolution/post_setup()
	. = ..()
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	head_role.setup_pending()

	for(var/datum/mind/rev_mind in get_antagonists(/decl/special_role/revolutionary/head))
		head_role.forge_mutiny_objectives(rev_mind)

	//	equip_traitor(rev_mind.current, 1) //changing how revs get assigned their uplink so they can get PDA uplinks. --NEO
	//	Removing revolutionary uplinks.	-Pete
		equip_revolutionary(rev_mind.current)

	for(var/datum/mind/rev_mind in get_antagonists(/decl/special_role/revolutionary/head))
		greet_revolutionary(rev_mind)
	if(global.PCemergency)
		global.PCemergency.auto_recall = TRUE


/datum/game_mode/revolution/process()
	checkwin_counter++
	if(checkwin_counter >= 5)
		if(!finished)
			global.PCticker.mode.check_win()
		checkwin_counter = 0
	return 0


/datum/game_mode/proc/greet_revolutionary(datum/mind/rev_mind, you_are = 1)
	if(you_are)
		to_chat(rev_mind.current, SPAN_INFO("You are a member of the revolutionaries' leadership!"))
	var/decl/special_role/revolutionary/head/head_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	head_role.show_objectives(rev_mind.current)

/////////////////////////////////////////////////////////////////////////////////
//This are equips the rev heads with their gear, and makes the clown not clumsy//
/////////////////////////////////////////////////////////////////////////////////
/datum/game_mode/proc/equip_revolutionary(mob/living/carbon/human/mob)
	if(!istype(mob))
		return

	if(mob.mind)
		if(istype(mob.mind.assigned_job, /datum/job/clown))
			to_chat(mob, "Your training has allowed you to overcome your clownish nature, allowing you to wield weapons without harming yourself.")
			mob.mutations.Remove(MUTATION_CLUMSY)

	var/obj/item/flash/T = new(mob)

	var/list/slots = list (
		"backpack" = SLOT_ID_IN_BACKPACK,
		"left pocket" = SLOT_ID_L_POCKET,
		"right pocket" = SLOT_ID_R_POCKET,
		"left hand" = SLOT_ID_L_HAND,
		"right hand" = SLOT_ID_R_HAND,
	)
	var/where = mob.equip_in_one_of_slots(T, slots)
	if(!where)
		to_chat(mob, "The Syndicate were unfortunately unable to get you a flash.")
	else
		to_chat(mob, "The flash in your [where] will help you to persuade the crew to join your cause.")
		mob.update_icons()
		return 1

//////////////////////////////////////
//Checks if the revs have won or not//
//////////////////////////////////////
/datum/game_mode/revolution/check_win()
	if(check_rev_victory())
		finished = 1
	else if(check_heads_victory())
		finished = 2
	return

///////////////////////////////
//Checks if the round is over//
///////////////////////////////
/datum/game_mode/revolution/check_finished()
	if(CONFIG_GET(/decl/configuration_entry/continous_rounds))
		if(finished != 0)
			if(global.PCemergency)
				global.PCemergency.auto_recall = TRUE
		return ..()
	if(finished != 0)
		return 1
	else
		return 0

///////////////////////////////////////////////////
//Deals with converting players to the revolution//
///////////////////////////////////////////////////
/datum/game_mode/proc/add_revolutionary(datum/mind/rev_mind)
	if(rev_mind.assigned_job?.head_position)
		return 0
	var/mob/living/carbon/human/H = rev_mind.current//Check to see if the potential rev is implanted
	if(H.is_mindshield_implanted() || H.is_loyalty_implanted())
		return FALSE
	if(rev_mind.has_special_role(/decl/special_role/revolutionary/head) || !rev_mind.assign_special_role(/decl/special_role/revolutionary))
		return 0
	to_chat(rev_mind.current, SPAN_WARNING("<FONT size = 3> You are now a revolutionary! Help your cause. Do not harm your fellow freedom fighters. You can identify your comrades by the red \"R\" icons, and your leaders by the blue \"R\" icons. Help them kill the heads to win the revolution!</FONT>"))
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		FEEDBACK_ANTAGONIST_GREETING_GUIDE(rev_mind.current)
	return 1
//////////////////////////////////////////////////////////////////////////////
//Deals with players being converted from the revolution (Not a rev anymore)//  // Modified to handle borged MMIs.  Accepts another var if the target is being borged at the time  -- Polymorph.
//////////////////////////////////////////////////////////////////////////////
/datum/game_mode/proc/remove_revolutionary(datum/mind/rev_mind, beingborged)
	if(rev_mind.remove_special_role(/decl/special_role/revolutionary))
		if(beingborged)
			to_chat(rev_mind.current, SPAN_DANGER("<FONT size = 3>The frame's firmware detects and deletes your neural reprogramming!  You remember nothing from the moment you were flashed until now.</FONT>"))

		else
			to_chat(rev_mind.current, SPAN_DANGER("<FONT size = 3>You have been brainwashed! You are no longer a revolutionary! Your memory is hazy from the time you were a rebel...the only thing you remember is the name of the one who brainwashed you...</FONT>"))

		for(var/mob/living/M in view(rev_mind.current))
			if(beingborged)
				to_chat(M, "The frame beeps contentedly, purging the hostile memory engram from the MMI before initalizing it.")

			else
				to_chat(M, "[rev_mind.current] looks like they just remembered their real allegiance!")

//////////////////////////
//Checks for rev victory//
//////////////////////////
/datum/game_mode/revolution/proc/check_rev_victory()
	for(var/datum/mind/rev_mind in get_antagonists(/decl/special_role/revolutionary/head))
		for_no_type_check(var/datum/objective/objective, rev_mind.objectives)
			if(!(objective.check_completion()))
				return 0

		return 1

/////////////////////////////
//Checks for a head victory//
/////////////////////////////
/datum/game_mode/revolution/proc/check_heads_victory()
	for(var/datum/mind/rev_mind in get_antagonists(/decl/special_role/revolutionary/head))
		if(rev_mind.current?.stat != DEAD && isstationlevel(GET_TURF_Z(rev_mind.current)))
			if(ishuman(rev_mind.current))
				return 0
	return 1

//////////////////////////////////////////////////////////////////////
//Announces the end of the game with all relavent information stated//
//////////////////////////////////////////////////////////////////////
/datum/game_mode/revolution/declare_completion()
	if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		if(finished == 1)
			feedback_set_details("round_end_result", "win - heads killed")
			to_world(SPAN_DANGER("<FONT size = 3>The heads of staff were killed or abandoned the station! The revolutionaries win!</FONT>"))
		else if(finished == 2)
			feedback_set_details("round_end_result", "loss - rev heads killed")
			to_world(SPAN_DANGER("<FONT size = 3>The heads of staff managed to stop the revolution!</FONT>"))
		..()
	return 1

/proc/is_convertable_to_rev(datum/mind/mind)
	return istype(mind) && ishuman(mind.current) && !(mind.assigned_job?.head_position) \
	&& !(mind.assigned_job?.type in list(/datum/job/officer, /datum/job/detective, /datum/job/warden))