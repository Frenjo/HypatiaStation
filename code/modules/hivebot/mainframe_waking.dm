/*
 * Waking Up
 *
 * A dormant mainframe can be pulled around until somebody touches it or bumps into it, which asks any ghosts if they want to play it.
 * If none of them do, it goes quiet again and can be tried again later. One that's lost its player can be woken in the same way.
 * It can also wake up by itself, see mainframe_event.dm.
 */
#define HIVEBOT_WAKING_TIME (1 MINUTE) // How long ghosts have to answer.
#define HIVEBOT_WAKING_COOLDOWN (5 MINUTES) // How long a mainframe stays quiet for if nobody does.
#define HIVEBOT_BURIAL_ATTEMPTS 100
#define HIVEBOT_CHAMBER_RADIUS 2

GLOBAL_GLOBL_LIST_NEW(uninterested_mainframe_keys) // Everybody who's asked not to be offered a mainframe again this round.

/mob/living/silicon/hivebot_mainframe
	var/waking_finish_time = null // When we'll stop asking ghosts, or null if we aren't.
	var/next_waking_time = 0

/mob/living/silicon/hivebot_mainframe/attack_hand(mob/user)
	if(!disturb(user))
		return ..()

// Cyborgs can use this from any distance.
/mob/living/silicon/hivebot_mainframe/attack_robot(mob/user)
	if(!Adjacent(user) || !disturb(user))
		return ..()

/mob/living/silicon/hivebot_mainframe/Bumped(atom/movable/mover)
	. = ..()
	var/mob/living/user = mover
	if(istype(user) && isnotnull(user.ckey) && can_wake())
		disturb(user)

// We can only be moved until we've woken up for the first time.
/mob/living/silicon/hivebot_mainframe/Move()
	if(anchored)
		return FALSE
	return ..()

// Returns TRUE if we don't have a player, but could do.
/mob/living/silicon/hivebot_mainframe/proc/is_dormant()
	return stat != DEAD && !is_awake()

// Returns TRUE if we're asking ghosts whether they want to play.
/mob/living/silicon/hivebot_mainframe/proc/is_waking()
	return is_dormant() && isnotnull(waking_finish_time)

/mob/living/silicon/hivebot_mainframe/proc/can_wake()
	return is_dormant() && !is_waking() && world.time >= next_waking_time

// Called when somebody touches us. Returns TRUE if we're dormant.
/mob/living/silicon/hivebot_mainframe/proc/disturb(mob/user)
	if(!is_dormant())
		return FALSE
	add_fingerprint(user)
	if(can_wake())
		log_game("[key_name(user)] disturbed [src] at ([x], [y], [z]).")
		message_admins("[key_name_admin(user)] disturbed a dormant hivebot mainframe.")
		start_waking()
	else if(!is_waking())
		to_chat(user, SPAN_INFO("\The [src] doesn't respond."))
	return TRUE

/mob/living/silicon/hivebot_mainframe/proc/start_waking()
	waking_finish_time = world.time + HIVEBOT_WAKING_TIME
	visible_message(SPAN_WARNING("\The [src]'s lights begin to flicker."))
	updateicon()
	for_no_type_check(var/mob/dead/ghost/ghost, get_mainframe_candidates())
		ask_ghost(ghost)

// Returns every ghost who could be offered a mainframe.
/proc/get_mainframe_candidates()
	RETURN_TYPE(/list/mob/dead/ghost)

	. = list()
	for(var/mob/dead/ghost/ghost in GLOBL.player_list)
		if(can_play_mainframe(ghost) && !(ghost.ckey in GLOBL.uninterested_mainframe_keys))
			. += ghost

/proc/can_play_mainframe(mob/dead/ghost/ghost)
	return isghost(ghost) && isnotnull(ghost.client) && !jobban_isbanned(ghost, "Robot")

/mob/living/silicon/hivebot_mainframe/proc/ask_ghost(mob/dead/ghost/ghost)
	set waitfor = FALSE

	var/response = alert(ghost, "A dormant hivebot mainframe is waking up. Would you like to play it? You won't be able to go back to your old body.", "Hivebot Mainframe", "Yes", "No", "Never for this round")
	if(isnull(ghost))
		return
	if(response == "Never for this round")
		GLOBL.uninterested_mainframe_keys |= ghost.ckey
	else if(response == "Yes")
		try_to_play(ghost)

// Ghosts can also click on us while we're waking up, in case they've changed their mind.
/mob/living/silicon/hivebot_mainframe/attack_ghost(mob/dead/ghost/user)
	if(is_waking() && can_play_mainframe(user))
		ask_ghost(user)
	else
		..()

/mob/living/silicon/hivebot_mainframe/proc/try_to_play(mob/dead/ghost/ghost)
	if(!can_play_mainframe(ghost)) // They might have left or found another body while they were deciding.
		return
	if(GC_DESTROYED(src) || !is_waking())
		to_chat(ghost, SPAN_WARNING("You're too late, the mainframe isn't waking up any more."))
		return
	log_game("[key_name(ghost)] took control of [src] at ([x], [y], [z]).")
	message_admins("[key_name_admin(ghost)] has woken up as a hivebot mainframe.")
	var/datum/mind/ghost_mind = ghost.mind
	ckey = ghost.ckey
	ghost_mind?.transfer_to(src)

// Goes quiet again if nobody's answered in time.
/mob/living/silicon/hivebot_mainframe/proc/check_waking()
	if(isnull(waking_finish_time) || world.time < waking_finish_time)
		return
	waking_finish_time = null
	next_waking_time = world.time + HIVEBOT_WAKING_COOLDOWN
	visible_message(SPAN_INFO("\The [src]'s lights fade, and it goes quiet again."))

// Called when we get our first player.
/mob/living/silicon/hivebot_mainframe/proc/settle()
	if(!isturf(loc))
		forceMove(GET_TURF(src))
	pulledby?.stop_pulling()
	anchored = TRUE
	GET_COMPONENT(node, /datum/component/hivebot_node)
	node.connect()
	create_hivebot() // Every mainframe starts with one.

/*
 * Burying
 *
 * Unlike other artifacts, ours is uncovered by anything that destroys the rock around it, and can't crumble or end up in a boulder.
 */
/datum/artifact_find/hivebot_mainframe
	is_sturdy = TRUE

/datum/artifact_find/hivebot_mainframe/New()
	. = ..()
	artifact_find_type = /mob/living/silicon/hivebot_mainframe
	artifact_detect_range = 150 // From up to 75 tiles away.

// Buries a dormant mainframe somewhere in the asteroid. Returns the rock that it's in, or null if there wasn't anywhere.
/proc/bury_hivebot_mainframe()
	RETURN_TYPE(/turf/closed/rock)

	var/list/turf/turfs = get_area_turfs(/area/external/asteroid/mine/unexplored)
	if(!length(turfs))
		return null
	for(var/i in 1 to HIVEBOT_BURIAL_ATTEMPTS)
		var/turf/closed/rock/rock = pick(turfs)
		if(can_bury_hivebot_mainframe(rock))
			rock.set_artifact(new /datum/artifact_find/hivebot_mainframe())
			log_game("Buried a hivebot mainframe at ([rock.x], [rock.y], [rock.z]).")
			return rock
	return null

// It has to be surrounded by rock, so that nobody can walk straight up to it.
/proc/can_bury_hivebot_mainframe(turf/closed/rock/rock)
	return istype(rock) && isnull(rock.artifact_find) && rock.is_surrounded_by_rock()

// Returns the rock that has a mainframe inside, if there is one.
/proc/find_buried_mainframe()
	RETURN_TYPE(/turf/closed/rock)

	for_no_type_check(var/turf/closed/rock/rock, GLOBL.artifact_spawning_turfs)
		if(istype(rock.artifact_find, /datum/artifact_find/hivebot_mainframe))
			return rock
	return null

// Digs a chamber around a buried mainframe, which leaves behind any ore. Returns the mainframe.
/proc/uncover_hivebot_mainframe(turf/closed/rock/centre)
	RETURN_TYPE(/mob/living/silicon/hivebot_mainframe)

	var/list/turf/closed/rock/chamber = list(centre)
	for(var/turf/closed/rock/rock in RANGE_TURFS(centre, HIVEBOT_CHAMBER_RADIUS))
		if(isnotnull(rock.artifact_find)) // Including the centre.
			continue
		if(get_dist(rock, centre) <= 1 || rock.is_surrounded_by_rock()) // The rest is only dug if that wouldn't open it up to a tunnel.
			chamber += rock
	for_no_type_check(var/turf/closed/rock/rock, chamber)
		rock.get_drilled()
	return locate(/mob/living/silicon/hivebot_mainframe) in centre

#undef HIVEBOT_WAKING_TIME
#undef HIVEBOT_WAKING_COOLDOWN
#undef HIVEBOT_BURIAL_ATTEMPTS
#undef HIVEBOT_CHAMBER_RADIUS