/*
VOX HEIST ROUNDTYPE
*/
/datum/game_mode/heist
	name = "heist"
	config_tag = "heist"
	antagonist_roles = list(/decl/special_role/raider)
	required_players = 15
	required_players_secret = 25
	recommended_enemies = 6

/datum/game_mode/heist/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Heist!</B>"
	. += "<B>An unidentified bluespace signature has slipped past the Icarus and is approaching [station_name()]!</B>"
	. += "Whoever they are, they're likely up to no good. Protect the crew and station resources against this dastardly threat!"
	. += "<B>Raiders:</B> Loot [station_name()] for anything and everything you need."
	. += "<B>Personnel:</B> Repel the raiders and their low, low prices and/or crossbows."