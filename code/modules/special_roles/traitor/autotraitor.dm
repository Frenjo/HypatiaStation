//This is a beta game mode to test ways to implement an "infinite" traitor round in which more traitors are automatically added in as needed.
//Automatic traitor adding is complete pending the inevitable bug fixes.  Need to add a respawn system to let dead people respawn after 30 minutes or so.

/datum/game_mode/traitor/auto
	name = "AutoTraitor"
	config_tag = "extend-a-traitormongous"

/datum/game_mode/traitor/auto/get_announce_content()
	. = ..()
	. += "<B>Game mode is AutoTraitor. Traitors will be added to the round automagically as needed.</B>"

// This mode has fewer traitors to start with, because more are added later.
/datum/game_mode/traitor/auto/get_antagonist_amount(decl/special_role/role, player_count)
	if(!CONFIG_GET(/decl/configuration_entry/traitor_scaling))
		return ..()

	// One for every ten players, and each player left over adds a 10% chance of another.
	. = round(player_count / 10) + prob((player_count % 10) * 10)
	log_game("Number of traitors: [.]")
	message_admins("Players counted: [player_count]  Number of traitors chosen: [.]")

/datum/game_mode/traitor/auto/post_setup()
	. = ..()
	CONFIG_SET(/decl/configuration_entry/respawn, TRUE)
	traitorcheckloop()

/datum/game_mode/traitor/auto/proc/traitorcheckloop()
	spawn(9000)
		if(global.PCemergency.departed)
			return
		//message_admins("Performing AutoTraitor Check")
		var/playercount = 0
		var/traitorcount = 0
		for(var/mob/living/player in GLOBL.mob_list)
			if(isnull(player.client))
				continue
			if(player.stat != DEAD)
				playercount += 1
			if(isnull(player.mind) || player.stat == DEAD)
				continue
			if(player.mind.has_special_role(/decl/special_role/traitor))
				traitorcount += 1
				continue
		var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		var/list/mob/living/possible_traitors = list()
		for(var/mob/living/candidate in traitor_role.get_creation_candidates())
			if(!candidate.mind.has_special_role()) // Anybody who's already up to something doesn't need any more to do.
				possible_traitors += candidate

		//message_admins("Live Players: [playercount]")
		//message_admins("Live Traitors: [traitorcount]")
//		message_admins("Potential Traitors:")
//		for(var/mob/living/traitorlist in possible_traitors)
//			message_admins("[traitorlist.real_name]")

//		var/r = rand(5)
//		var/target_traitors = 1
		var/max_traitors = 1
		var/traitor_prob = 0
		max_traitors = round(playercount / 10) + 1
		traitor_prob = (playercount - (max_traitors - 1) * 10) * 5
		if(traitorcount < max_traitors - 1)
			traitor_prob += 50

		if(traitorcount < max_traitors)
			//message_admins("Number of Traitors is below maximum.  Rolling for new Traitor.")
			//message_admins("The probability of a new traitor is [traitor_prob]%")
			if(prob(traitor_prob))
				message_admins("Making a new Traitor.")
				if(!length(possible_traitors))
					message_admins("No potential traitors.  Cancelling new traitor.")
					traitorcheckloop()
					return
				var/mob/living/newtraitor = pick(possible_traitors)
				//message_admins("[newtraitor.real_name] is the new Traitor.")
				to_chat(newtraitor, "\red <B>ATTENTION:</B> \black It is time to pay your debt to the Syndicate...")
				traitor_role.setup(newtraitor)
			//else
				//message_admins("No new traitor being added.")
		//else
			//message_admins("Number of Traitors is at maximum.  Not making a new Traitor.")

		traitorcheckloop()

/datum/game_mode/traitor/auto/latespawn(mob/living/carbon/human/character)
	. = ..()
	if(global.PCemergency.departed)
		return
	//message_admins("Late Join Check")
	if((character.client && character.client.prefs.be_special & BE_TRAITOR) && !jobban_isbanned(character, "Syndicate"))
		//message_admins("Late Joiner has Be Syndicate")
		//message_admins("Checking number of players")
		var/playercount = 0
		var/traitorcount = 0
		for(var/mob/living/player in GLOBL.mob_list)
			if(isnull(player.client))
				continue
			if(player.stat != DEAD)
				playercount += 1
			if(player.mind?.has_special_role(/decl/special_role/traitor) && player.stat != DEAD)
				traitorcount += 1
		//message_admins("Live Players: [playercount]")
		//message_admins("Live Traitors: [traitorcount]")

		//var/r = rand(5)
		//var/target_traitors = 1
		var/max_traitors = 2
		var/traitor_prob = 0
		max_traitors = round(playercount / 10) + 1
		traitor_prob = (playercount - (max_traitors - 1) * 10) * 5
		if(traitorcount < max_traitors - 1)
			traitor_prob += 50

		if(traitorcount < max_traitors)
			//message_admins("Number of Traitors is below maximum.  Rolling for New Arrival Traitor.")
			//message_admins("The probability of a new traitor is [traitor_prob]%")
			if(prob(traitor_prob))
				message_admins("New traitor roll passed.  Making a new Traitor.")
				var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				traitor_role.setup(character)
			//else
				//message_admins("New traitor roll failed.  No new traitor.")
	//else
		//message_admins("Late Joiner does not have Be Syndicate")