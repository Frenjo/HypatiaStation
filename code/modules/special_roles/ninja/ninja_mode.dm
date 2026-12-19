// Keep in mind ninja-procs that aren't here will be where the event's defined
/datum/game_mode/ninja
	name = "ninja"
	config_tag = "ninja"
	required_players = 10 //Can be adjusted later, should suffice for now.
	required_players_secret = 10
	required_enemies = 1
	recommended_enemies = 1

	var/finished = 0

/datum/game_mode/ninja/get_announce_content()
	. = list()
	. += "<B>The current game mode is Ninja!</B>"

/datum/game_mode/ninja/pre_setup()
	. = ..()
	var/list/datum/mind/possible_ninjas = get_players_for_role(/decl/special_role/ninja)
	if(!length(possible_ninjas))
		return FALSE

	if(isnull(find_ninja_start()))
		return FALSE

	var/datum/mind/ninja = pick(possible_ninjas)
	var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	ninja_role.pending_antagonists += ninja
	ninja.assigned_job = null // They're not part of the crew.

/datum/game_mode/ninja/post_setup()
	. = ..()
	var/decl/special_role/ninja/ninja_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	for_no_type_check(var/datum/mind/ninja, ninja_role.pending_antagonists)
		// create_space_ninja gives the suit and whatnot
		var/mob/living/carbon/human/new_ninja = create_space_ninja()
		if(isnull(new_ninja))
			continue

		// Replaces the body that they were given at roundstart.
		var/mob/living/old_body = ninja.current
		global.PCticker.minds.Remove(new_ninja.mind)
		ninja_role.remove_antagonist(new_ninja.mind)
		ninja.transfer_to(new_ninja)
		ninja.original = new_ninja
		ninja.name = new_ninja.real_name
		ninja.assign_special_role(/decl/special_role/ninja)
		qdel(old_body)

		ninja_role.give_mission(new_ninja, NINJA_HEEL) // always assigns to heel
	ninja_role.pending_antagonists.Cut()

/datum/game_mode/ninja/check_finished()
	if(CONFIG_GET(/decl/configuration_entry/continous_rounds))
		return ..()

	var/ninjas_alive = 0
	for_no_type_check(var/datum/mind/ninja, get_antagonists(/decl/special_role/ninja))
		if(!ishuman(ninja.current))
			continue
		if(ninja.current.stat == DEAD)
			continue
		ninjas_alive++
	if(ninjas_alive)
		return ..()

	finished = TRUE
	return TRUE