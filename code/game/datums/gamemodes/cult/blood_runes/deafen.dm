/decl/blood_rune/deafen
	name = "deafen"
	words = list("hide", "other", "see")
	incantation = "Sti% kaliedir!"
	can_imbue = TRUE

	tome_order = 18
	tome_name = "Deafen"
	tome_description = "This rune temporarily deafens all non-cultists around you."

/decl/blood_rune/deafen/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/affected = FALSE
	for(var/mob/living/carbon/C in range(7, source))
		if(!can_harm(C))
			continue
		C.adjust_deafness(50)
		C.show_message(SPAN_WARNING("The world around you suddenly becomes quiet."), 3)
		affected = TRUE
		if(prob(1))
			C.add_trait(/decl/trait/deaf, type)
	if(!affected)
		fizzle(user, source)
		return

	chant(user, source)
	to_chat(user, SPAN_WARNING("The world becomes quiet as the deafening rune dissipates into fine dust."))
	qdel(source)

// Talismans are weaker.
/decl/blood_rune/deafen/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	var/affected = FALSE
	for(var/mob/living/carbon/C in range(7, user))
		if(!can_harm(C))
			continue
		C.adjust_deafness(30)
		C.show_message(SPAN_WARNING("The world around you suddenly becomes quiet."), 3)
		affected = TRUE
	if(affected)
		chant(user, source)
		to_chat(user, SPAN_WARNING("Your talisman turns into gray dust, deafening everyone around."))
		for(var/mob/V in orange(1, user))
			if(!iscultist(V))
				V.show_message(SPAN_WARNING("Dust flows from [user]'s hands for a moment, and the world suddenly becomes quiet.."), 3)
	return TRUE