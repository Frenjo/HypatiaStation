/decl/blood_rune/tear_reality
	name = "tear in reality"
	words = list("hell", "join", "self")
	incantation = "Tok-lyr rqa'nap g%lt-ulotf!"
	required_chanters = 9

	tome_order = 5
	tome_name = "Summon Nar-Sie"
	tome_description = "The ultimate rune. It summons the Avatar of Nar-Sie himself, tearing a huge hole in reality and consuming everything around it. Summoning it is the final goal of any cult."

/decl/blood_rune/tear_reality/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/cultist_count = 0
	for(var/mob/living/M in range(1, source)) // Unlike the other runes, it doesn't matter what sort of mob they are.
		if(iscultist(M) && !M.stat)
			chant(M, source)
			cultist_count++
	if(cultist_count < required_chanters)
		fizzle(user, source)
		return

	new /obj/singularity/narsie/large(source.loc)
	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	cultist_role.narsie_summoned = TRUE