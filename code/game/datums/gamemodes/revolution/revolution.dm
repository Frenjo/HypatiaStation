// To convert somebody, call convert() on the revolutionary role. It checks whether they're a valid target,
// but make sure the converter is a leader before you call it!
// To remove a rev (from brainwashing or w/e), call deconvert() on the revolutionary role.
// It doesn't do anything to leaders or people who aren't a rev, so it can just be called freely.
// If the rev icons start going wrong for some reason, then update_team_icons() can be called on the revolutionary role to correct them.
// If the game somtimes isn't registering a win properly, then check_win() isn't being called somewhere.

/datum/game_mode/revolution
	name = "revolution"
	config_tag = "revolution"
	antagonist_roles = list(/decl/special_role/revolutionary/head)

	required_players = 4
	required_players_secret = 15
	recommended_enemies = 3

	uplink_welcome = "AntagCorp Uplink Console:"
	uplink_uses = 10

///////////////////////////
//Announces the game type//
///////////////////////////
/datum/game_mode/revolution/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Revolution!</B>"
	. += "<B>Some crewmembers are attempting to start a revolution!</B>"
	. += "<B>Revolutionaries:</B> Kill the Captain, HoP, HoS, CE, RD and CMO. Convert other crewmembers (excluding heads of staff and security officers) to your cause by flashing them. Protect your leaders."
	. += "<B>Personnel:</B> Protect the heads of staff. Kill the leaders of the revolution, and brainwash the other revolutionaries (by beating them in the head)."


/datum/game_mode/revolution/post_setup()
	. = ..()
	if(global.PCemergency)
		global.PCemergency.auto_recall = TRUE