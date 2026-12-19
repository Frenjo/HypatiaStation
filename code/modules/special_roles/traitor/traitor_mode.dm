/datum/game_mode/traitor
	name = "traitor"
	config_tag = "traitor"
	antagonist_roles = list(/decl/special_role/traitor)
	required_players = 0
	required_enemies = 1
	recommended_enemies = 4

	uplink_welcome = "AntagCorp Portable Teleportation Relay:"
	uplink_uses = 10

	var/traitors_possible = 4 //hard limit on traitors if scaling is turned off
	var/const/traitor_scaling_coeff = 5.0 //how much does the amount of players get divided by to determine traitors

/datum/game_mode/traitor/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Traitor!</B>"
	. += "<B>There is a Syndicate traitor on the station. Do not let the traitor succeed!</B>"

/datum/game_mode/traitor/pre_setup()
	. = ..()
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/list/possible_traitors = get_players_for_role(/decl/special_role/traitor)
	// stop setup if no possible traitors
	if(!length(possible_traitors))
		return 0

	var/num_traitors = 1
	if(CONFIG_GET(/decl/configuration_entry/traitor_scaling))
		num_traitors = max(1, round((num_players()) / (traitor_scaling_coeff)))
	else
		num_traitors = max(1, min(num_players(), traitors_possible))

	for(var/j = 0, j < num_traitors, j++)
		if(!length(possible_traitors))
			break
		var/datum/mind/traitor = pick(possible_traitors)
		traitor_role.pending_antagonists.Add(traitor)
		possible_traitors.Remove(traitor)

/datum/game_mode/traitor/post_setup()
	. = ..()
	var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	traitor_role.setup_pending()

/datum/game_mode/traitor/declare_completion()
	..()
	return//Traitors will be checked as part of check_extra_completion. Leaving this here as a reminder.