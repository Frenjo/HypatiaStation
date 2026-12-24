/decl/blood_rune/blind
	name = "blind"
	words = list("destroy", "see", "other")
	incantation = "Sti% kaliesin!"
	can_imbue = TRUE

	tome_order = 19
	tome_name = "Blind"
	tome_description = "This rune temporarily blinds all non-cultists around you. Very robust. Use together with the deafen rune to leave your enemies completely helpless."

/decl/blood_rune/blind/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/affected = FALSE
	for(var/mob/living/carbon/C in viewers(source))
		if(!can_harm(C))
			continue
		C.adjust_blurriness(50)
		C.adjust_blindness(20)
		if(prob(5))
			C.add_trait(/decl/trait/nearsighted, type)
			if(prob(10))
				C.add_trait(/decl/trait/blind, type)
		C.show_message(SPAN_WARNING("Suddenly you see red flash that blinds you."), 3)
		affected = TRUE
	if(!affected)
		fizzle(user, source)
		return

	chant(user, source)
	to_chat(user, SPAN_WARNING("The rune flashes, blinding those who not follow the Nar-Sie, and dissipates into fine dust."))
	qdel(source)

// Talismans are weaker.
/decl/blood_rune/blind/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	var/affected = FALSE
	for(var/mob/living/carbon/C in view(2, user))
		if(!can_harm(C))
			continue
		C.adjust_blurriness(30)
		C.adjust_blindness(10)
		C.show_message(SPAN_WARNING("You feel a sharp pain in your eyes, and the world disappears into darkness.."), 3)
		affected = TRUE
	if(affected)
		chant(user, source)
		to_chat(user, SPAN_WARNING("Your talisman turns into gray dust, blinding those who not follow the Nar-Sie."))
	return TRUE