//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/proc/iscultist(mob/living/M)
	return istype(M) && M.mind?.has_special_role(/decl/special_role/cultist)

/datum/game_mode/cult
	name = "cult"
	config_tag = "cult"
	antagonist_roles = list(/decl/special_role/cultist)

	required_players = 5
	required_players_secret = 15
	recommended_enemies = 4

	uplink_welcome = "Nar-Sie Uplink Console:"
	uplink_uses = 10

/datum/game_mode/cult/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Cult!</B>"
	. += "<B>Some crewmembers are attempting to start a cult!</B>"
	. += "<B>Cultists:</B> Complete your objectives. Convert crewmembers to your cause by using the convert rune. Remember - there is no you, there is only the cult."
	. += "<B>Personnel:</B> Do not let the cult succeed in its mission. Brainwashing them with the chaplain's bible reverts them to whatever CentCom-allowed faith they had."