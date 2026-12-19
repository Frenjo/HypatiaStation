/decl/blood_rune/reveal
	name = "reveal"
	words = list("blood", "see", "hide")
	incantation = "Nikt%o barada kla'atu!"
	can_imbue = TRUE

	tome_order = 10
	tome_name = "Reveal hidden runes"
	tome_heading = "Reveal runes"
	tome_description = "This rune is made to reverse the process of hiding a rune. It reveals all hidden runes in a rather large area around it."

/decl/blood_rune/reveal/invoke(mob/living/user, obj/effect/rune/blood/source)
	if(!reveal_runes(source, 6))
		fizzle(user, source)
		return

	chant(user, source)
	source.visible_message(SPAN_WARNING("The rune turns into red dust, reveaing the surrounding runes."))
	qdel(source)

/decl/blood_rune/reveal/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	if(!reveal_runes(user, 4))
		fizzle(user, source)
		return FALSE

	chant(user, source)
	to_chat(user, SPAN_WARNING("Your talisman turns into red dust, revealing the surrounding runes."))
	for(var/mob/V in orange(1, user.loc))
		if(V != user)
			V.show_message(SPAN_WARNING("Red dust emanates from [user]'s hands for a moment."), 3)
	return TRUE

// Returns TRUE if there were any runes nearby. Null rods use this too.
/decl/blood_rune/reveal/proc/reveal_runes(atom/epicentre, radius)
	. = FALSE
	for(var/obj/effect/rune/nearby_rune in orange(radius, epicentre))
		nearby_rune.invisibility = 0
		. = TRUE