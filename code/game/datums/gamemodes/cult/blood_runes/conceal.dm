/decl/blood_rune/conceal
	name = "obscure"
	words = list("hide", "see", "blood")
	incantation = "Kla%atu barada nikt'o!"
	can_imbue = TRUE

	tome_order = 9
	tome_name = "Hide runes"
	tome_description = "This rune makes all nearby runes completely invisible. They are still there and will work if activated somehow, but you cannot invoke them directly if you do not see them."

/decl/blood_rune/conceal/invoke(mob/living/user, obj/effect/rune/blood/source)
	if(!conceal_runes(source, 4))
		fizzle(user, source)
		return

	chant(user, source)
	source.visible_message(SPAN_WARNING("The rune turns into gray dust, veiling the surrounding runes."))
	qdel(source)

/decl/blood_rune/conceal/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	if(!conceal_runes(user, 2))
		fizzle(user, source)
		return FALSE

	chant(user, source)
	to_chat(user, SPAN_WARNING("Your talisman turns into gray dust, veiling the surrounding runes."))
	for(var/mob/V in orange(1, user))
		V.show_message(SPAN_WARNING("Dust emanates from [user]'s hands for a moment."), 3)
	return TRUE

// Returns TRUE if there were any runes to hide.
/decl/blood_rune/conceal/proc/conceal_runes(atom/epicentre, radius)
	. = FALSE
	for(var/obj/effect/rune/nearby_rune in orange(radius, epicentre))
		nearby_rune.invisibility = INVISIBILITY_OBSERVER
		. = TRUE