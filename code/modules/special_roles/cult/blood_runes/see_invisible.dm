/decl/blood_rune/see_invisible
	name = "seer"
	words = list("see", "hell", "join")
	incantation = "Rash'tla sektath mal%zua. Zasan therium vivira. Itonis al'ra matum!"

	tome_order = 24
	tome_name = "See Invisible"
	tome_description = "When invoked when standing on it, this rune allows the user to see the the world beyond as long as he does not move."

/decl/blood_rune/see_invisible/invoke(mob/living/carbon/user, obj/effect/rune/blood/source)
	if(!iscarbon(user) || user.loc != source.loc)
		fizzle(user, source)
		return

	if(user.seer)
		chant(user, source, "Rash'tla sektath mal%zua. Zasan therium viortia.")
		to_chat(user, SPAN_WARNING("The world beyond fades from your vision."))
		user.see_invisible = SEE_INVISIBLE_LIVING
		user.seer = FALSE
	else if(user.see_invisible != SEE_INVISIBLE_LIVING)
		to_chat(user, SPAN_WARNING("The world beyond flashes your eyes but disappears quickly, as if something is disrupting your vision."))
		user.see_invisible = SEE_INVISIBLE_OBSERVER
		user.seer = FALSE
	else
		chant(user, source)
		to_chat(user, SPAN_WARNING("The world beyond opens to your eyes."))
		user.see_invisible = SEE_INVISIBLE_OBSERVER
		user.seer = TRUE