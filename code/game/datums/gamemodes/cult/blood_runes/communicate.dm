/decl/blood_rune/communicate
	name = "communicate"
	words = list("self", "other", "technology")
	incantation = "O bidai nabora se%sma!"
	can_imbue = TRUE

	tome_order = 21
	tome_name = "Communicate"
	tome_description = "Invoking this rune allows you to relay a message to all cultists on the station and nearby space objects."

/decl/blood_rune/communicate/invoke(mob/living/user, obj/effect/rune/blood/source)
	if(!communicate(user, source))
		fizzle(user, source)
		return
	qdel(source)

/decl/blood_rune/communicate/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	return communicate(user, source)

// Returns FALSE if they decided not to say anything.
/decl/blood_rune/communicate/proc/communicate(mob/living/user, atom/source)
	var/input = stripped_input(user, "Please choose a message to tell to the other acolytes.", "Voice of Blood", "")
	if(!input)
		return FALSE

	chant(user, source)
	if(isrune(source))
		user.say("[input]")
	else
		user.whisper("[input]")
	for_no_type_check(var/datum/mind/cultist, get_antagonists(/decl/special_role/cultist))
		if(isnotnull(cultist.current))
			to_chat(cultist.current, SPAN_WARNING("\b [input]"))
	return TRUE