/*
 * Blood Runes
 *
 * Every rune that the followers of Nar-Sie are able to draw.
 * These are found by comparing their words with the ones that were drawn, see get_blood_rune().
 */
/decl/blood_rune
	var/name
	var/list/words = null // What the rune's words mean, in order. Runes without any can't be drawn.
	var/has_destination = FALSE // Whether there's an extra word at the end that can be anything, which links runes together.

	var/incantation = null // What's chanted when this works. Any % is replaced by a random apostrophe, so that it can't be copied and pasted.
	var/required_chanters = 0 // How many cultists need to be next to the rune.

	var/can_imbue = FALSE // Whether this can be made into a talisman.
	var/talisman_needs_target = FALSE // Whether the talisman is used by attacking somebody instead of by activating it.

	var/tome_order = null // Where this goes in the arcane tome, from lowest to highest. Runes without one aren't listed.
	var/tome_name = null
	var/tome_heading = null // The title above the description, if it isn't the same as the name in the contents.
	var/tome_description = null

// Returns the rune which is made up of the provided words, or null if they don't mean anything.
/proc/get_blood_rune(word1, word2, word3)
	RETURN_TYPE(/decl/blood_rune)

	if(isnull(word1) || isnull(word2) || isnull(word3))
		return null

	var/list/drawn_words = list(word1, word2, word3)
	for_no_type_check(var/decl/blood_rune/rune, GET_DECL_SUBTYPE_INSTANCES(/decl/blood_rune))
		if(rune.matches(drawn_words))
			return rune
	return null

/decl/blood_rune/proc/matches(list/drawn_words)
	if(!length(words))
		return FALSE
	for(var/i in 1 to length(words))
		if(drawn_words[i] != cultwords[words[i]])
			return FALSE
	return TRUE

/*
 * invoke()
 *
 * Called when a cultist reads the provided rune.
 */
/decl/blood_rune/proc/invoke(mob/living/user, obj/effect/rune/blood/source)
	fizzle(user, source)

/*
 * invoke_talisman()
 *
 * Called when a cultist uses a talisman that's been imbued with this rune.
 * The target is only provided if talisman_needs_target is TRUE.
 * Returns TRUE if the talisman has been used up, which doesn't happen if it fizzles.
 * Talismans are usually in somebody's hand, so anything that affects an area has to be centred on the user.
 */
/decl/blood_rune/proc/invoke_talisman(mob/living/user, obj/item/paper/talisman/source, mob/living/target)
	return TRUE

// Returns what this rune's words are for the arcane tome.
/decl/blood_rune/proc/get_tome_words()
	. = list()
	for(var/word in words)
		. += capitalize(word)
	if(has_destination)
		. += "(word)"
	return jointext(., " ")

// Runes are chanted out loud, but talismans only need to be whispered.
/decl/blood_rune/proc/chant(mob/living/user, atom/source, message = incantation)
	message = replacetext(message, "%", pick("'", "`"))
	if(isrune(source))
		user.say(message)
	else
		user.whisper(message)

/decl/blood_rune/proc/fizzle(mob/living/user, atom/source)
	var/static/list/failed_incantations = list(
		"Hakkrutju gopoenjim.", "Nherasai pivroiashan.",
		"Firjji prhiv mazenhor.", "Tanah eh wakantahe.",
		"Obliyae na oraie.", "Miyf hon vnor'c.",
		"Wakabai hij fen juswix."
	)
	chant(user, source, pick(failed_incantations))
	source.visible_message(
		SPAN_WARNING("The markings pulse with a small burst of light, then fall dark."),
		SPAN_WARNING("You hear a faint fizzle.")
	)

// Returns every conscious cultist who's next to the provided rune.
/decl/blood_rune/proc/get_chanters(obj/effect/rune/blood/source)
	RETURN_TYPE(/list/mob/living/carbon)

	. = list()
	for(var/mob/living/carbon/cultist in orange(1, source))
		if(iscultist(cultist) && !cultist.stat)
			. += cultist

/decl/blood_rune/proc/has_enough_chanters(obj/effect/rune/blood/source)
	return length(get_chanters(source)) >= required_chanters

// Returns every other copy of this rune, which have to share the same destination if one is provided.
/decl/blood_rune/proc/get_linked_runes(atom/source, destination)
	RETURN_TYPE(/list/obj/effect/rune/blood)

	. = list()
	for(var/obj/effect/rune/blood/linked_rune in GLOBL.rune_list)
		if(linked_rune == source || linked_rune.rune != src)
			continue
		if(isnull(destination) || linked_rune.word3 == destination)
			. += linked_rune

// Too many runes sharing a destination wears out whichever one is used.
/decl/blood_rune/proc/wear_out(mob/living/user, atom/source)
	to_chat(user, SPAN_WARNING("You feel pain, as rune disappears in reality shift caused by too much wear of space-time fabric."))
	user.take_overall_damage(5, 0)
	qdel(source)

// Returns TRUE if the provided mob isn't protected from runes that are meant to hurt people.
/decl/blood_rune/proc/can_harm(mob/living/target)
	return !iscultist(target) && isnull(locate(/obj/item/nullrod) in target)

// Finds a ghost on the provided turf who's able to be given a body.
/decl/blood_rune/proc/find_spirit(turf/location)
	RETURN_TYPE(/mob/dead/ghost)

	for(var/mob/dead/ghost/spirit in location)
		if(isnull(spirit.client))
			continue
		if(isnotnull(spirit.mind?.current) && spirit.mind.current.stat != DEAD)
			continue
		return spirit
	return null

/decl/blood_rune/proc/show_truth(mob/living/target)
	to_chat(target, "<font color=\"purple\"><b><i>Your blood pulses. Your head throbs. The world goes red. All at once you are aware of a horrible, horrible truth. The veil of reality has been ripped away and in the festering wound left behind something sinister takes root.</b></i></font>")

/decl/blood_rune/proc/show_allegiance(mob/living/target)
	show_truth(target)
	to_chat(target, "<font color=\"purple\"><b><i>Assist your new compatriots in their dark dealings. Their goal is yours, and yours is theirs. You serve the Dark One above all else. Bring It back.</b></i></font>")