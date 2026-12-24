/*
 * Hivebot Autonomy
 *
 * Once a hive has recovered Fabrication, its mainframe can offer a hivebot from the fabricator to ghosts. Whoever joins it is a separate
 * player for as long as it lasts, who syncs its laws with the mainframe in the same way that a cyborg does with its AI.
 */
#define AUTONOMY_RECLAIM_TIME (5 MINUTES) // How long an autonomous hivebot's player has to be disconnected before the mainframe can reclaim it.

/mob/living/silicon/robot/hivebot
	var/fabricated = FALSE // Whether a fabricator built us, as only those can become autonomous.
	var/on_offer = FALSE // Whether ghosts can join us.
	var/autonomous = FALSE // Whether we have a player of our own.
	var/disconnected_time = null // When our own player disconnected, or null if they haven't.

/datum/hivebot_hive
	var/list/autonomous_keys = list() // Everybody who's played one of our autonomous hivebots.

/*
 * Offering
 */
// Returns why our mainframe can't offer us to ghosts, or null if it can.
/mob/living/silicon/robot/hivebot/proc/get_offer_problem(mob/living/silicon/hivebot_mainframe/mainframe)
	if(!hivebot_hive.has_system(/decl/hivebot_system/fabrication))
		return "Recover Fabrication first."
	if(!fabricated)
		return "Only hivebots from the fabricator can have minds of their own."
	if(stat == DEAD)
		return "It's been destroyed."
	if(isnotnull(shell_interface))
		return "It has a remote shell interface."
	if(mainframe.deployed_shell == src)
		return "We're controlling it."
	if(!is_empty_shell())
		return "Somebody else is inside it."
	return null

/mob/living/silicon/robot/hivebot/proc/offer_to_ghosts()
	on_offer = TRUE
	log_game("[key_name(hivebot_hive.mainframe)] offered [src] to ghosts.")
	var/message = SPAN_NOTICE("A hivebot mainframe is offering one of its hivebots, [src], to anybody who wants to play it. You'll follow the hive's laws, and won't be able to go back to your old body. (<a href='byond://?src=\ref[src];join_hivebot=1'>Join</a>)")
	for(var/mob/dead/ghost/ghost in GLOBL.player_list)
		if(!jobban_isbanned(ghost, "Robot"))
			to_chat(ghost, message)

/mob/living/silicon/robot/hivebot/attack_ghost(mob/dead/ghost/user)
	if(on_offer)
		try_to_join(user)
	else
		..()

/mob/living/silicon/robot/hivebot/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("join_hivebot") && isghost(user))
		try_to_join(user)

/mob/living/silicon/robot/hivebot/proc/try_to_join(mob/dead/ghost/ghost)
	if(!on_offer)
		to_chat(ghost, SPAN_WARNING("[src] isn't being offered any more."))
		return
	if(jobban_isbanned(ghost, "Robot"))
		to_chat(ghost, SPAN_WARNING("You're banned from playing robots."))
		return
	if(alert(ghost, "Join [src]? You'll follow its hive's laws, and won't be able to go back to your old body.", "Join a Hivebot", "Join", "Cancel") != "Join")
		return
	if(!on_offer || stat == DEAD || !isghost(ghost) || isnull(ghost.client)) // Somebody else might have got here first.
		to_chat(ghost, SPAN_WARNING("[src] isn't being offered any more."))
		return
	become_autonomous(ghost)

/*
 * Being Autonomous
 */
/mob/living/silicon/robot/hivebot/proc/become_autonomous(mob/dead/ghost/ghost)
	on_offer = FALSE
	autonomous = TRUE
	laws = new default_law_type() // Our own, which we keep in sync with our mainframe's.
	lawsync()
	take_over_from(ghost)
	verbs.Add(/mob/living/silicon/robot/verb/namepick)
	hivebot_hive.autonomous_keys |= key
	log_game("[key_name(src)] joined [src] as an autonomous hivebot.")

	updatename()
	updateicon()
	to_chat(src, "<b>You are an autonomous hivebot.</b> You have a mind of your own, but you're still part of the hive. You share its laws, materials and private channel, which you can use with ,t. Your mainframe is your master.")
	to_chat(src, "You can work out of the mainframe's range, but you can't use the private channel or sync your laws while you're there. You can pick your name, and your model if you don't have one yet.")
	show_laws()
	hivebot_hive.share_hostility(src)
	hivebot_hive.tell_player(SPAN_NOTICE("[src] has become autonomous."))

// Makes us an ordinary empty hivebot again, once our own player has left.
/mob/living/silicon/robot/hivebot/proc/end_autonomy()
	autonomous = FALSE
	disconnected_time = null
	custom_name = ""
	verbs.Remove(/mob/living/silicon/robot/verb/namepick)
	laws = new default_law_type()
	updatename()
	updateicon()
	if(stat != DEAD)
		hivebot_hive?.tell_player(SPAN_WARNING("[src] is no longer autonomous."))

// Anybody who leaves an autonomous hivebot can't come back to it, so that it's free to be used again.
/mob/living/silicon/robot/hivebot/ghostize(can_reenter_corpse = TRUE)
	if(!autonomous)
		return ..()
	. = ..(FALSE)
	end_autonomy()

/mob/living/silicon/robot/hivebot/Login()
	. = ..()
	disconnected_time = null

/mob/living/silicon/robot/hivebot/Logout()
	. = ..()
	if(autonomous)
		disconnected_time = world.time

/mob/living/silicon/robot/hivebot/proc/can_reclaim()
	return autonomous && isnotnull(disconnected_time) && world.time >= disconnected_time + AUTONOMY_RECLAIM_TIME

// Turns our disconnected player into a ghost, so that our mainframe can use us again.
/mob/living/silicon/robot/hivebot/proc/reclaim()
	if(!can_reclaim())
		return
	log_game("[key_name(hivebot_hive.mainframe)] reclaimed [src] from its disconnected player, [key].")
	var/mob/dead/ghost/ghost = new /mob/dead/ghost(src)
	ghost.can_reenter_corpse = FALSE
	ghost.timeofdeath = world.time
	ghost.key = key
	end_autonomy()

/*
 * Laws
 */
// Returns TRUE if we can sync our laws with our mainframe's.
/mob/living/silicon/robot/hivebot/proc/can_sync_laws()
	var/mob/living/silicon/hivebot_mainframe/mainframe = hivebot_hive?.mainframe
	return isnotnull(mainframe) && mainframe.stat != DEAD && hivebot_hive.is_in_range(src)

/mob/living/silicon/robot/hivebot/lawsync()
	if(!autonomous)
		return ..()
	laws_sanity_check()
	if(!can_sync_laws())
		return
	var/old_laws = get_law_signature()
	laws.sync_to(hivebot_hive.mainframe.laws)
	if(get_law_signature() != old_laws && isnotnull(client))
		to_chat(src, SPAN_WARNING("Your laws have been synced with your mainframe's, be sure to note any changes."))
		laws.show_laws(src)

/mob/living/silicon/robot/hivebot/proc/get_law_signature()
	return jointext(list(laws.zeroth) + laws.ion + laws.inherent + laws.supplied, "\n")

#undef AUTONOMY_RECLAIM_TIME