/decl/blood_rune/astral_journey
	name = "astral journey"
	words = list("hell", "travel", "self")
	incantation = "Fwe%sh mah erl nyag r'ya!"

/decl/blood_rune/astral_journey/invoke(mob/living/carbon/human/user, obj/effect/rune/blood/source) //some bits copypastaed from admin tools - Urist
	if(!ishuman(user) || user.loc != source.loc)
		fizzle(user, source)
		return

	chant(user, source)
	user.visible_message(
		SPAN_WARNING("[user]'s eyes glow blue as \he freezes in place, absolutely motionless."),
		SPAN_WARNING("The shadow that is your spirit separates itself from your body. You are now in the realm beyond. While this is a great sight, being here strains your mind and body. Hurry..."),
		SPAN_WARNING("You hear only complete silence for a moment.")
	)
	user.ghostize(1)
	user.ajourn = TRUE
	while(!GC_DESTROYED(user))
		if(isnotnull(user.key))
			user.ajourn = FALSE
			return
		user.take_organ_damage(10, 0)
		sleep(100)