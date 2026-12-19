//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/proc/iscultist(mob/living/M)
	return istype(M) && M.mind?.has_special_role(/decl/special_role/cultist)

/datum/game_mode/cult
	name = "cult"
	config_tag = "cult"
	antagonist_roles = list(/decl/special_role/cultist)

	required_players = 5
	required_players_secret = 15
	required_enemies = 3
	recommended_enemies = 4

	uplink_welcome = "Nar-Sie Uplink Console:"
	uplink_uses = 10

	var/finished = 0

	var/const/min_cultists_to_start = 3
	var/const/max_cultists_to_start = 4

/datum/game_mode/cult/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Cult!</B>"
	. += "<B>Some crewmembers are attempting to start a cult!</B>"
	. += "<B>Cultists:</B> Complete your objectives. Convert crewmembers to your cause by using the convert rune. Remember - there is no you, there is only the cult."
	. += "<B>Personnel:</B> Do not let the cult succeed in its mission. Brainwashing them with the chaplain's bible reverts them to whatever CentCom-allowed faith they had."

/datum/game_mode/cult/pre_setup()
	. = ..()
	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/list/datum/mind/possible_cultists = get_players_for_role(/decl/special_role/cultist)
	if(!length(possible_cultists))
		return 0

	for(var/num_cultists in 1 to max_cultists_to_start)
		if(!length(possible_cultists))
			break
		var/datum/mind/cultist = pick(possible_cultists)
		cultist_role.pending_antagonists.Add(cultist)
		possible_cultists.Remove(cultist)

/datum/game_mode/cult/post_setup()
	. = ..()
	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	cultist_role.setup_pending()

	cultist_role.forge_cult_objectives()
	for_no_type_check(var/datum/mind/cult_mind, cultist_role.current_antagonists)
		cultist_role.equip_cultist(cult_mind.current)
		cultist_role.grant_runeword(cult_mind.current)
		to_chat(cult_mind.current, SPAN_INFO("You are a member of the cult!"))
		if(!CONFIG_GET(/decl/configuration_entry/objectives_disabled))
			cultist_role.memoize_cult_objectives(cult_mind)
		else
			FEEDBACK_ANTAGONIST_GREETING_GUIDE(cult_mind.current)

/datum/game_mode/cult/declare_completion()
	if(CONFIG_GET(/decl/configuration_entry/objectives_disabled))
		return 1

	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(cultist_role.has_won())
		feedback_set_details("round_end_result", "win - cult win")
		feedback_set("round_end_result", cultist_role.acolytes_escaped)
		to_world(SPAN_DANGER("<FONT size = 3>The cult wins! It has succeeded in serving its dark masters!"))
	else
		feedback_set_details("round_end_result", "loss - staff stopped the cult")
		feedback_set("round_end_result", cultist_role.acolytes_escaped)
		to_world(SPAN_DANGER("<FONT size = 3>The staff managed to stop the cult!</FONT>"))

	to_world(cultist_role.get_cult_objectives_report())
	..()
	return 1