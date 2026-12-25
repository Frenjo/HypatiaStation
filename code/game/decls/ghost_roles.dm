/*
 * Ghost Roles
 *
 * Everything that ghosts can join the round as, which are listed in the window for their "Join As..." button.
 */
/decl/ghost_role
	var/name
	var/desc

// Returns why the provided ghost can't join as this right now, or null if they can.
/decl/ghost_role/proc/get_problem(mob/dead/ghost/ghost)
	return null

// Puts the provided ghost into the round, this is only called if there isn't a problem.
/decl/ghost_role/proc/join(mob/dead/ghost/ghost)
	return

// Mice
/decl/ghost_role/mouse
	name = "Mouse"
	desc = "Appears at a random vent on the level you're on."

	var/wait = 5 MINUTES // How long players have to wait after dying as a mouse.

/decl/ghost_role/mouse/get_problem(mob/dead/ghost/ghost)
	if(CONFIG_GET(/decl/configuration_entry/disable_player_mice))
		return "Turned off"
	if(ghost.has_forfeited_round())
		return "You've used the antagonist HUD"
	var/last_death = ghost.client?.time_died_as_mouse
	if(last_death && world.time - last_death <= wait)
		return "Wait [get_duration_text(wait - (world.time - last_death))]"
	return null

/decl/ghost_role/mouse/join(mob/dead/ghost/ghost)
	if(alert(ghost, "Are you -sure- you want to become a mouse?", "Are you sure you want to squeek?", "Squeek!", "Nope!") != "Squeek!")
		return
	if(isnull(ghost?.client) || isnotnull(get_problem(ghost))) // They might have waited a while before answering.
		return

	var/list/obj/machinery/atmospherics/unary/vent_pump/vents = list()
	FOR_MACHINES_SUBTYPED(vent, /obj/machinery/atmospherics/unary/vent_pump)
		if(!vent.welded && vent.z == ghost.z)
			vents.Add(vent)
	if(!length(vents))
		to_chat(ghost, SPAN_WARNING("Unable to find any unwelded vents to spawn mice at."))
		return

	var/obj/machinery/atmospherics/unary/vent_pump/chosen_vent = pick(vents)
	var/mob/living/simple/mouse/mouse = new /mob/living/simple/mouse(chosen_vent.loc)
	if(CONFIG_GET(/decl/configuration_entry/uneducated_mice))
		mouse.universal_understand = FALSE
	mouse.ckey = ghost.ckey
	to_chat(mouse, SPAN_INFO("You are now a mouse. Try to avoid interaction with players, and do not give hints away that you are more than a simple rodent."))

// Maintenance drones
/decl/ghost_role/drone
	name = "Maintenance Drone"
	desc = "Needs a powered fabricator with a drone prepared."

	var/wait = 10 MINUTES // How long players have to wait after dying.

/decl/ghost_role/drone/get_problem(mob/dead/ghost/ghost)
	if(!CONFIG_GET(/decl/configuration_entry/allow_drone_spawn))
		return "Turned off"
	if(ghost.has_forfeited_round())
		return "You've used the antagonist HUD"
	var/time_left = ghost.get_respawn_wait(wait)
	if(time_left)
		return "Wait [get_duration_text(time_left)]"
	var/obj/machinery/drone_fabricator/fabricator = get_fabricator()
	if(isnull(fabricator))
		return "No drones are ready"
	if(fabricator.count_drones() >= CONFIG_GET(/decl/configuration_entry/max_maint_drones))
		return "There are too many drones"
	return null

/decl/ghost_role/drone/join(mob/dead/ghost/ghost)
	get_fabricator().create_drone(ghost.client)

// Returns the first fabricator that has a drone ready, or null if none do.
/decl/ghost_role/drone/proc/get_fabricator()
	RETURN_TYPE(/obj/machinery/drone_fabricator)

	FOR_MACHINES_TYPED(fabricator, /obj/machinery/drone_fabricator)
		if(fabricator.has_drone_ready())
			return fabricator
	return null

// Emergency response teams
/decl/ghost_role/response_team
	name = "Emergency Response Team"
	desc = "A team that Central Command sends in an emergency."

	var/max_members = 6

/decl/ghost_role/response_team/get_problem(mob/dead/ghost/ghost)
	if(!GLOBL.send_emergency_team)
		return "No team is being sent"
	if(length(GLOBL.response_team_members) >= max_members)
		return "The team is full"
	var/decl/special_role/response_team/role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(role.is_banned(ghost) || jobban_isbanned(ghost, "Security Officer"))
		return "You're banned from this"
	return null

/decl/ghost_role/response_team/join(mob/dead/ghost/ghost)
	for_no_type_check(var/obj/effect/landmark/L, GLOBL.landmark_list)
		if(L.name != "Commando")
			continue

		L.name = null//Reserving the place.
		var/new_name = input(ghost, "Pick a name", "Name") as null | text
		if(!new_name || isnull(ghost?.client))//Somebody changed his mind, place is available again.
			L.name = "Commando"
			return
		var/leader_selected = isemptylist(GLOBL.response_team_members)
		var/mob/living/carbon/human/new_commando = ghost.client.create_response_team(L.loc, leader_selected, new_name)
		qdel(L)
		new_commando.mind.key = ghost.key
		new_commando.key = ghost.key

		to_chat(new_commando, SPAN_INFO("You are [!leader_selected ? "a member" : "the <B>LEADER</B>"] of an Emergency Response Team, a type of military division, under CentCom's service. There is a code red alert on [station_name()], you are tasked to go and fix the problem."))
		to_chat(new_commando, "<b>You should first gear up and discuss a plan with your team. More members may be joining, don't move out before you're ready.")
		if(!leader_selected)
			to_chat(new_commando, "<b>As member of the Emergency Response Team, you answer only to your leader and CentCom officials.</b>")
		else
			to_chat(new_commando, "<b>As leader of the Emergency Response Team, you answer only to CentCom, and have authority to override the Captain where it is necessary to achieve your mission goals. It is recommended that you attempt to cooperate with the captain where possible, however.")
		return

	to_chat(ghost, SPAN_WARNING("There isn't any space left on the team's shuttle."))