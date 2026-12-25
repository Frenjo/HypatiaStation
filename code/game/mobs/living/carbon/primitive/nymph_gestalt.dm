/*
 * Nymph Gestalts
 *
 * Every diona is made up of at least three nymphs, which split apart when it dies.
 * Its player controls one of them, and can jump between any of the others that don't have a player of their own.
 * Nymphs can also twine together into a rolling ball, see /obj/structure/diona_gestalt for that.
 */
#define NYMPH_REQUEST_TIME (6 SECONDS) // How long ghosts have to take control of a nymph that's come from an organ or limb.

/mob/living/carbon/primitive/nymph
	var/list/mob/living/carbon/primitive/nymph/split_nymphs = null // Everybody that split from the same diona as us. This is the same list for all of them.
	var/seeking_player = FALSE // Whether ghosts can take control of us at the moment.

// These are what a diona starts out with, and they don't do anything unless somebody's controlling them.
/mob/living/carbon/primitive/nymph/sterile
	name = "sterile nymph"
	flower_chance = 0

/mob/living/carbon/primitive/nymph/sterile/handle_idle()
	return

// There's nothing for them to do inside of a diona either, so this saves processing them.
/mob/living/carbon/primitive/nymph/sterile/begin_life()
	. = ..()
	if(is_part_of_host() && ishuman(loc))
		return FALSE

/mob/living/carbon/primitive/nymph/sterile/is_part_of_host()
	return isnull(ckey)

// We're protected from the outside for as long as we're a part of somebody.
/mob/living/carbon/primitive/nymph/handle_environment(datum/gas_mixture/environment)
	if(!ishuman(loc))
		..()

// The gestalt can either be a full diona or a ball of nymphs.
/mob/living/carbon/primitive/nymph/proc/join_gestalt(atom/movable/gestalt)
	forceMove(gestalt)
	verbs += /mob/living/carbon/primitive/nymph/proc/split
	verbs -= /mob/living/carbon/primitive/nymph/proc/merge

/mob/living/carbon/primitive/nymph/proc/leave_gestalt()
	forceMove(GET_TURF(src))
	verbs -= /mob/living/carbon/primitive/nymph/proc/split
	verbs += /mob/living/carbon/primitive/nymph/proc/merge

// Rolls up into a ball with another nymph. Returns FALSE if we can't.
/mob/living/carbon/primitive/nymph/proc/gestalt_with(mob/living/carbon/primitive/nymph/other)
	if(!istype(other) || other == src || !isturf(loc) || !isturf(other.loc) || incapacitated() || other.incapacitated())
		return FALSE

	visible_message(SPAN_NOTICE("\The [src] and \the [other] twine together in gestalt!"))
	var/obj/structure/diona_gestalt/gestalt = new /obj/structure/diona_gestalt(loc)
	gestalt.engulf(src)
	gestalt.engulf(other)
	return TRUE

/*
 * Splitting
 */
// Returns TRUE if we belong to whoever we're inside of, instead of being somebody who should be let out of them.
/mob/living/proc/is_part_of_host()
	return FALSE

// Returns TRUE if this is one of the nymphs that we're made of, including any players that have merged with us.
/mob/living/carbon/proc/is_own_nymph(mob/M)
	return FALSE

/mob/living/carbon/human/is_own_nymph(mob/M)
	return istype(species, /decl/species/diona) && istype(M, /mob/living/carbon/primitive/nymph)

// Splits us into all of the nymphs that we're made of, and gives our player control of one. This leaves an empty body behind.
/mob/living/carbon/human/proc/split_into_nymphs()
	var/list/mob/living/carbon/primitive/nymph/free_nymphs = list()
	for(var/mob/living/carbon/primitive/nymph/nymph in src)
		nymph.leave_gestalt()
		nymph.learn_languages(src)
		nymph.set_dir(pick(GLOBL.cardinal))
		if(isnull(nymph.ckey) && nymph.stat != DEAD)
			free_nymphs.Add(nymph)

	if(!length(free_nymphs)) // Our player still needs somewhere to go.
		free_nymphs.Add(new /mob/living/carbon/primitive/nymph/sterile(GET_TURF(src)))
	for_no_type_check(var/mob/living/carbon/primitive/nymph/nymph, free_nymphs)
		nymph.forget_split_nymphs() // They might've split from somebody else before.
		nymph.split_nymphs = free_nymphs

	var/mob/living/carbon/primitive/nymph/new_body = free_nymphs[1]
	new_body.set_dir(dir)
	new_body.learn_languages(src, TRUE)
	var/old_name = key_name(src)
	if(isnotnull(mind))
		mind.transfer_to(new_body)
	else if(isnotnull(key))
		new_body.key = key
	if(isnotnull(new_body.key))
		log_game("[old_name] has split into nymphs, and is now controlling [key_name(new_body)].")
		message_admins("[old_name] has split into nymphs, and is now controlling [key_name_admin(new_body)].")

// Returns the next nymph along that our player could take control of, or null if there aren't any.
/mob/living/carbon/primitive/nymph/proc/get_next_nymph()
	RETURN_TYPE(/mob/living/carbon/primitive/nymph)

	var/position = split_nymphs?.Find(src)
	for(var/i in 1 to length(split_nymphs) - 1)
		var/mob/living/carbon/primitive/nymph/nymph = split_nymphs[(position + i - 1) % length(split_nymphs) + 1]
		if(nymph.stat != DEAD && isnull(nymph.ckey))
			return nymph
	return null

// Moves our player over to another nymph.
/mob/living/carbon/primitive/nymph/proc/control_nymph(mob/living/carbon/primitive/nymph/nymph)
	if(isnull(nymph) || isnull(mind))
		return
	nymph.learn_languages(src, TRUE)
	to_chat(src, SPAN_INFO("You're now in control of [nymph]."))
	log_game("[key_name(src)] has moved to another nymph, [nymph].")
	mind.transfer_to(nymph)

/mob/living/carbon/primitive/nymph/proc/forget_split_nymphs()
	split_nymphs?.Remove(src)
	split_nymphs = null

/mob/living/carbon/primitive/nymph/verb/jump_to_next_nymph()
	set category = "Diona"
	set name = "Jump to next nymph"
	set desc = "Switch control to another nymph from your last gestalt."

	var/mob/living/carbon/primitive/nymph/next_nymph = get_next_nymph()
	if(isnull(next_nymph))
		to_chat(src, SPAN_INFO("There are no appropriate nymphs for you to jump into."))
		return
	control_nymph(next_nymph)

/*
 * Finding Players
 */
// Asks every willing ghost if they'd like to control us. We die if none of them do in time.
/mob/living/carbon/primitive/nymph/proc/request_player()
	set waitfor = FALSE

	seeking_player = TRUE
	for(var/mob/dead/ghost/ghost in GLOBL.player_list)
		if(can_play_diona(ghost))
			to_chat(ghost, SPAN_ALIUM("A diona nymph has split off from its gestalt. <a href='byond://?src=\ref[src];occupy=1'>\[Occupy\]</a>"))

	sleep(NYMPH_REQUEST_TIME)
	if(GC_DESTROYED(src) || !seeking_player)
		return
	seeking_player = FALSE
	death()

/proc/can_play_diona(mob/dead/ghost/ghost)
	if(!isghost(ghost) || isnull(ghost.client) || !(ghost.client.prefs.be_special & BE_PLANT))
		return FALSE
	return !jobban_isbanned(ghost, "Dionaea")

/mob/living/carbon/primitive/nymph/Topic(href, href_list)
	if(!href_list["occupy"])
		return ..()

	var/mob/dead/ghost/ghost = usr
	if(!can_play_diona(ghost))
		return
	if(!seeking_player || stat == DEAD)
		to_chat(ghost, SPAN_WARNING("You're too late, \the [src] is no longer available."))
		return

	seeking_player = FALSE
	take_over_from(ghost)
	to_chat(src, SPAN_ALIUM("<B>You awaken slowly, stirring into sluggish motion as the air caresses you.</B>"))
	explain_dionaea()
	choose_podman_name()

/mob/living/carbon/primitive/nymph/proc/explain_dionaea()
	to_chat(src, "<B>You are now one of the Dionaea, a race of drifting interstellar plantlike creatures that sometimes share their seeds with human traders.</B>")
	to_chat(src, "<B>Too much darkness will send you into shock and starve you, but light will help you heal.</B>")

#undef NYMPH_REQUEST_TIME