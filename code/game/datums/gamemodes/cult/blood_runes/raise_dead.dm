/decl/blood_rune/raise_dead
	name = "raise"
	words = list("blood", "join", "hell")
	incantation = "Pasnar val'keriam usinar. Savrae ines amutan. Yam'toth remium il'tarat!"

	tome_order = 8
	tome_name = "Raise dead"
	tome_heading = "Raise Dead"
	tome_description = "This rune allows for the resurrection of any dead person. You will need a dead human body and a living human sacrifice. Make 2 raise dead runes. Put a living, awake human on top of one, and a dead body on the other one. When you invoke the rune, the life force of the living human will be transferred into the dead body, allowing a ghost standing on top of the dead body to enter it, instantly and fully healing it. Use other runes to ensure there is a ghost ready to be resurrected."

/decl/blood_rune/raise_dead/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/mob/living/carbon/human/corpse_to_raise
	var/mob/living/carbon/human/body_to_sacrifice

	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/is_sacrifice_target = FALSE
	for(var/mob/living/carbon/human/M in source.loc)
		if(M.is_lesser_form())
			continue
		if(M.stat == DEAD)
			if(cultist_role.is_sacrifice_target(M.mind))
				is_sacrifice_target = TRUE
			else
				corpse_to_raise = M
				if(M.key)
					M.ghostize(1)	//kick them out of their body
				break
	if(isnull(corpse_to_raise))
		if(is_sacrifice_target)
			to_chat(user, SPAN_WARNING("The Geometer of blood wants this mortal for himself."))
		fizzle(user, source)
		return

	is_sacrifice_target = FALSE
	for_no_type_check(var/obj/effect/rune/blood/linked_rune, get_linked_runes())
		for(var/mob/living/carbon/human/N in linked_rune.loc)
			if(N.is_lesser_form())
				continue
			if(cultist_role.is_sacrifice_target(N.mind))
				is_sacrifice_target = TRUE
			else if(N.stat != DEAD)
				body_to_sacrifice = N
				break
		if(isnotnull(body_to_sacrifice))
			break

	if(isnull(body_to_sacrifice))
		if(is_sacrifice_target)
			to_chat(user, SPAN_WARNING("The Geometer of blood wants that corpse for himself."))
		else
			to_chat(user, SPAN_WARNING("The sacrifical corpse is not dead. You must free it from this world of illusions before it may be used."))
		fizzle(user, source)
		return

	var/mob/dead/ghost/spirit = find_spirit(source.loc)
	if(isnull(spirit))
		to_chat(user, SPAN_WARNING("You require a restless spirit which clings to this world. Beckon their prescence with the sacred chants of Nar-Sie."))
		fizzle(user, source)
		return

	corpse_to_raise.revive()

	corpse_to_raise.key = spirit.key	//the corpse will keep its old mind! but a new player takes ownership of it (they are essentially possessed)
										//This means, should that player leave the body, the original may re-enter
	chant(user, source)
	corpse_to_raise.visible_message(
		SPAN_WARNING("[corpse_to_raise]'s eyes glow with a faint red as he stands up, slowly starting to breathe again."),
		SPAN_WARNING("Life... I'm alive again..."),
		SPAN_WARNING("You hear a faint, slightly familiar whisper.")
	)
	body_to_sacrifice.visible_message(
		SPAN_WARNING("[body_to_sacrifice] is torn apart, a black smoke swiftly dissipating from his remains!"),
		SPAN_WARNING("You feel as your blood boils, tearing you apart."),
		SPAN_WARNING("You hear a thousand voices, all crying in pain.")
	)
	body_to_sacrifice.gib()

	show_allegiance(corpse_to_raise)