/*
 * Mob traits
 *
 * A trait is the typepath of a /decl/trait.
 * Whatever gives or blocks a trait has to provide a source, which is a typepath or some text.
 * This means that two things can give the same trait without one of them taking it away from the other.
 */
/mob
	var/list/added_traits = null	// The traits that we've been given, with a list of the sources of each one.
	var/list/blocked_traits = null	// The traits that we can't have, with a list of the sources of each one.

// Returns the typepaths of the traits that we were born with.
/mob/proc/get_innate_traits()
	RETURN_TYPE(/list)

	return null

/mob/proc/has_trait(trait_type)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(trait_type in blocked_traits)
		return FALSE
	return (trait_type in added_traits) || (trait_type in get_innate_traits())

// Returns TRUE if the provided source is giving us a trait, even if it's blocked.
/mob/proc/has_trait_from(trait_type, source)
	SHOULD_NOT_OVERRIDE(TRUE)

	return (source in added_traits?[trait_type])

// Returns TRUE if the provided source is stopping us from having a trait.
/mob/proc/is_trait_blocked_by(trait_type, source)
	SHOULD_NOT_OVERRIDE(TRUE)

	return (source in blocked_traits?[trait_type])

// Gives us a trait until the same source removes it.
/mob/proc/add_trait(trait_type, source)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/had_trait = has_trait(trait_type)
	added_traits = add_trait_source(added_traits, trait_type, source)
	on_trait_changed(trait_type, had_trait)

// Removes a source's trait. We keep the trait if something else still gives it to us, or if we were born with it.
/mob/proc/remove_trait(trait_type, source)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/had_trait = has_trait(trait_type)
	added_traits = remove_trait_source(added_traits, trait_type, source)
	on_trait_changed(trait_type, had_trait)

// Gives us a trait which goes away by itself after the provided duration.
/mob/proc/add_temporary_trait(trait_type, source, duration)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/temporary_source = "[source] until [world.time + duration]" // Stops one from ending another early, or a permanent one.
	add_trait(trait_type, temporary_source)
	spawn(duration)
		remove_trait(trait_type, temporary_source)

// Takes a trait away from every source that's given it to us. We keep it if we were born with it.
/mob/proc/cure_trait(trait_type)
	SHOULD_NOT_OVERRIDE(TRUE)

	for(var/source in added_traits?[trait_type]?.Copy())
		remove_trait(trait_type, source)

// Stops us from having a trait, no matter where it's from, until the same source unblocks it.
/mob/proc/block_trait(trait_type, source)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/had_trait = has_trait(trait_type)
	blocked_traits = add_trait_source(blocked_traits, trait_type, source)
	on_trait_changed(trait_type, had_trait)

/mob/proc/unblock_trait(trait_type, source)
	SHOULD_NOT_OVERRIDE(TRUE)

	var/had_trait = has_trait(trait_type)
	blocked_traits = remove_trait_source(blocked_traits, trait_type, source)
	on_trait_changed(trait_type, had_trait)

// Lets a trait know if we've just gained or lost it.
/mob/proc/on_trait_changed(trait_type, had_trait)
	PRIVATE_PROC(TRUE)

	var/has_trait = has_trait(trait_type)
	if(has_trait == had_trait)
		return
	var/decl/trait/trait = GET_DECL_INSTANCE(trait_type)
	if(has_trait)
		trait.on_gain(src)
	else
		trait.on_loss(src)

// Called after the traits that we were born with have been replaced by different ones.
/mob/proc/on_innate_traits_changed(list/old_traits)
	LAZYINITLIST(old_traits)
	var/list/changed_traits = old_traits ^ (get_innate_traits() || list())
	for(var/trait_type in changed_traits)
		if((trait_type in added_traits) || (trait_type in blocked_traits)) // These hide the traits that we were born with.
			continue
		on_trait_changed(trait_type, trait_type in old_traits)

// These both return the updated list, which is null if there's nothing in it.
/proc/add_trait_source(list/trait_sources, trait_type, source)
	LAZYINITLIST(trait_sources)
	if(isnull(trait_sources[trait_type]))
		trait_sources[trait_type] = list()
	trait_sources[trait_type] |= source
	return trait_sources

/proc/remove_trait_source(list/trait_sources, trait_type, source)
	var/list/sources = trait_sources?[trait_type]
	if(isnull(sources))
		return trait_sources
	sources.Remove(source)
	if(!length(sources))
		trait_sources.Remove(trait_type)
	return length(trait_sources) ? trait_sources : null

/*
 * Disabilities
 */
// Cures every disability, no matter what caused it.
/mob/proc/cure_disabilities()
	disabilities = 0
	cure_trait(/decl/trait/blind)
	cure_trait(/decl/trait/deaf)
	cure_trait(/decl/trait/mute)
	cure_trait(/decl/trait/nearsighted)

/*
 * Clumsy
 */
// Returns TRUE if we're clumsy and get something wrong this time, with the provided percentage chance.
/mob/proc/fumbles(chance = 50)
	return has_trait(/decl/trait/clumsy) && prob(chance)

/*
 * Advanced tool user
 */
// Returns TRUE if we can use things that need some dexterity.
/mob/proc/is_advanced_tool_user()
	return has_trait(/decl/trait/advanced_tool_user)

// Monkeys can use anything while the monkey game mode is running.
/mob/living/carbon/primitive/is_advanced_tool_user()
	return ..() || IS_GAME_MODE(/datum/game_mode/monkey)

/*
 * Literate
 */
// Returns TRUE if we can read.
/mob/proc/can_read()
	return has_trait(/decl/trait/literate)

// Monkeys can read anything while the monkey game mode is running.
/mob/living/carbon/primitive/can_read()
	return ..() || IS_GAME_MODE(/datum/game_mode/monkey)

// Returns TRUE if we can write, and tells us if we can't.
/mob/proc/can_write()
	if(can_read())
		return TRUE
	to_chat(src, SPAN_WARNING("You don't know how to write!"))
	return FALSE