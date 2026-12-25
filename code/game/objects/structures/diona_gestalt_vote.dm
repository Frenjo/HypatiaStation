/*
 * Gestalt Votes
 *
 * The nymphs in a gestalt can vote on what shape it should take.
 * It passes once at least half of the players inside have agreed to it.
 */
/obj/structure/diona_gestalt/verb/call_vote()
	set category = "Diona"
	set name = "Call Gestalt Vote"
	set desc = "Ask the other nymphs to help you change the shape of your gestalt."
	set src = usr.loc

	if(!(usr in nymphs))
		return
	if(!is_alien_whitelisted(usr, /decl/species/diona::name))
		to_chat(usr, SPAN_WARNING("You are currently not whitelisted to play as a full diona."))
		return

	var/list/choices = list()
	for(var/path in subtypesof(/datum/gestalt_vote))
		var/datum/gestalt_vote/vote_type = path
		choices[vote_type::name] = path
	var/choice = input(usr, "Select the vote that you want to call.", "Gestalt Vote") as null | anything in choices
	if(isnull(choice) || !(usr in nymphs) || usr.incapacitated())
		return
	start_vote(usr, choices[choice])

/obj/structure/diona_gestalt/proc/start_vote(mob/living/carbon/primitive/nymph/caller_nymph, vote_type)
	if(isnotnull(current_vote))
		to_chat(caller_nymph, SPAN_WARNING("There is already a vote in progress."))
		return
	var/datum/gestalt_vote/vote = new vote_type(src, caller_nymph.mind)
	if(length(nymphs) < vote.minimum_nymphs)
		to_chat(caller_nymph, SPAN_WARNING("There are not enough nymphs in the gestalt for this form to be viable."))
		qdel(vote)
		return
	current_vote = vote
	vote.start()

/datum/gestalt_vote
	var/name			// What it's called in the list of votes.
	var/description		// What they're voting to do.
	var/minimum_nymphs = 3
	var/duration = 1 MINUTE

	var/obj/structure/diona_gestalt/gestalt
	var/datum/mind/starter // Whoever called the vote. These are minds as players can jump between nymphs.
	var/list/datum/mind/voters = list()

/datum/gestalt_vote/New(obj/structure/diona_gestalt/gestalt, datum/mind/starter)
	. = ..()
	src.gestalt = gestalt
	src.starter = starter

/datum/gestalt_vote/Destroy()
	if(gestalt.current_vote == src)
		gestalt.current_vote = null
	gestalt = null
	starter = null
	voters.Cut()
	return ..()

/datum/gestalt_vote/proc/start()
	set waitfor = FALSE

	tell_nymphs(SPAN_NOTICE("<B>\The [starter.current]</B> has called a vote to <I>[description]</I>. Click <a href='byond://?src=\ref[src];agree=1'>here</a> to vote yes. The vote will end in [duration / (1 MINUTE)] minute\s."))
	sleep(duration) // This stops here if the vote's been deleted by then.
	fail("has run out of time and has failed")

/datum/gestalt_vote/proc/fail(reason)
	tell_nymphs(SPAN_NOTICE("The vote to <I>[description]</I> [reason]."))
	qdel(src)

/datum/gestalt_vote/proc/tell_nymphs(message)
	for_no_type_check(var/mob/living/carbon/primitive/nymph/nymph, gestalt.nymphs)
		to_chat(nymph, message)

/datum/gestalt_vote/Topic(href, href_list)
	. = ..()
	if(href_list["agree"])
		vote_yes(usr)

/datum/gestalt_vote/proc/vote_yes(mob/living/carbon/primitive/nymph/voter)
	if(!(voter in gestalt.nymphs) || voter.incapacitated() || isnull(voter.mind) || (voter.mind in voters))
		return
	voters.Add(voter.mind)

	// Anybody who's left since they voted doesn't count.
	var/players = 0
	var/votes = 0
	for_no_type_check(var/mob/living/carbon/primitive/nymph/nymph, gestalt.nymphs)
		if(isnull(nymph.client))
			continue
		players++
		if(nymph.mind in voters)
			votes++
	var/votes_needed = ceil(players / 2)
	tell_nymphs(SPAN_NOTICE("\The [voter] voted yes to <I>[description]</I> ([votes]/[votes_needed])."))
	if(votes < votes_needed)
		return

	if(!(starter.current in gestalt.nymphs))
		fail("has failed, as whoever called it is no longer here")
		return
	if(length(gestalt.nymphs) < minimum_nymphs)
		fail("has failed, as there are not enough nymphs left")
		return
	tell_nymphs(SPAN_NOTICE("<B>Motion passed!</B>"))
	succeed()

/datum/gestalt_vote/proc/succeed()
	return

/datum/gestalt_vote/humanoid
	name = "Change to a humanoid form"
	description = "change to a humanoid form"

// Whoever called the vote controls the new diona, and all of the nymphs become a part of it.
/datum/gestalt_vote/humanoid/succeed()
	var/mob/living/carbon/primitive/nymph/leader = starter.current
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(GET_TURF(gestalt), /decl/species/diona)
	for(var/mob/living/carbon/primitive/nymph/nymph in H) // It's made up of our nymphs instead of its own.
		qdel(nymph)

	gestalt.visible_message(SPAN_NOTICE("\The [gestalt] curls in on itself and bunches up, forming a humanoid shape."))
	tell_nymphs(SPAN_NOTICE("\The [leader] has shaped the gestalt into a humanoid form."))
	H.set_dir(gestalt.dir)
	H.learn_languages(leader, TRUE)
	log_game("[key_name(leader)] has shaped a gestalt of [length(gestalt.nymphs)] nymphs into a full diona.")
	message_admins("[key_name_admin(leader)] has shaped a gestalt of [length(gestalt.nymphs)] nymphs into a full diona.")
	starter.transfer_to(H)
	for(var/mob/living/carbon/primitive/nymph/nymph in gestalt.nymphs.Copy())
		nymph.join_gestalt(H)

	H.fully_replace_character_name(null, "Diona Gestalt [rand(100, 999)]")
	H.rename_self("diona", TRUE)
	qdel(gestalt) // This has to be last, as it deletes the vote as well.