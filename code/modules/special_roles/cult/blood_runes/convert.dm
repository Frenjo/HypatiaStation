/decl/blood_rune/convert
	name = "convert"
	words = list("join", "blood", "self")
	incantation = "Mah%weyh pleggh at e'ntrath!"

	tome_order = 4
	tome_name = "Convert a person"
	tome_description = "This rune opens target's mind to the realm of Nar-Sie, which usually results in this person joining the cult. However, some people (mostly the ones who posess high authority) have strong enough will to stay true to their old ideals."

/decl/blood_rune/convert/invoke(mob/living/user, obj/effect/rune/blood/source)
	for(var/mob/living/carbon/M in source.loc)
		if(iscultist(M))
			continue
		if(M.stat == DEAD)
			continue
		chant(user, source)
		M.visible_message(
			SPAN_WARNING("[M] writhes in pain as the markings below him glow a bloody red."),
			SPAN_WARNING("AAAAAAHHHH!."),
			SPAN_WARNING("You hear an anguished scream.")
		)
		var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(cultist_role.can_convert(M.mind) && !jobban_isbanned(M, cultist_role.ban_name)) // The ban is checked here because can_convert() takes a mind.
			cultist_role.convert(M.mind)
			show_allegiance(M)
		else
			show_truth(M)
			to_chat(M, "<font color=\"red\"><b>And you were able to force it out of your mind. You now know the truth, there's something horrible out there, stop it and its minions at all costs.</b></font>")
		return

	fizzle(user, source)