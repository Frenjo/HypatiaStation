/*
 * Waking Up By Itself
 *
 * A random event that wakes up a dormant mainframe without anybody disturbing it, digging it a small chamber first if it's still buried.
 * If there isn't one, a new one is buried and woken in the same way. The outposts only notice a few minutes later, if somebody's playing it.
 */
/decl/random_event/hivebot_mainframe
	event_type = /datum/round_event/hivebot_mainframe
	base_weight = 30
	role_weights = list(EVENT_ROLE_MINER = 30)
	earliest_start = 20 MINUTES

/decl/random_event/hivebot_mainframe/can_occur(list/active_roles)
	return ..() && CONFIG_GET(/decl/configuration_entry/allow_hivebot_mainframes) && !is_hivebot_mainframe_busy() && length(get_mainframe_candidates())

/datum/round_event/hivebot_mainframe
	var/mob/living/silicon/hivebot_mainframe/mainframe = null

/datum/round_event/hivebot_mainframe/setup()
	announce_when = rand(90, 150) // Between three and five minutes.

/datum/round_event/hivebot_mainframe/start()
	if(is_hivebot_mainframe_busy())
		return
	mainframe = find_dormant_mainframe()
	if(isnull(mainframe))
		var/turf/closed/rock/rock = find_buried_mainframe() || bury_hivebot_mainframe()
		if(isnull(rock))
			return
		mainframe = uncover_hivebot_mainframe(rock)
	log_game("[mainframe] is waking up by itself at ([mainframe.x], [mainframe.y], [mainframe.z]).")
	message_admins("A dormant hivebot mainframe is waking up by itself.")
	mainframe.start_waking()

/datum/round_event/hivebot_mainframe/announce()
	if(GC_DESTROYED(mainframe) || mainframe.stat == DEAD || !mainframe.is_awake())
		return
	priority_announce("The asteroid's outposts have picked up a faint signal of unknown origin. It faded before its source could be traced.", "Unidentified Transmission")

// Returns TRUE if there's already a mainframe that's being played, or that's asking ghosts.
/proc/is_hivebot_mainframe_busy()
	for(var/mob/living/silicon/hivebot_mainframe/mainframe in GLOBL.mob_list)
		if(mainframe.stat != DEAD && (mainframe.is_awake() || mainframe.is_waking()))
			return TRUE
	return FALSE

/proc/find_dormant_mainframe()
	RETURN_TYPE(/mob/living/silicon/hivebot_mainframe)

	for(var/mob/living/silicon/hivebot_mainframe/mainframe in GLOBL.mob_list)
		if(mainframe.is_dormant())
			return mainframe
	return null