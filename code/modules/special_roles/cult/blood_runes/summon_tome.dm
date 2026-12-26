/decl/blood_rune/summon_tome
	name = "tome"
	words = list("see", "blood", "hell")
	incantation = "N%ath reth sh'yro eth d'raggathnor!"
	can_imbue = TRUE

	tome_order = 3
	tome_name = "Summon new tome"
	tome_description = "Invoking this rune summons a new arcane tome."

/decl/blood_rune/summon_tome/invoke(mob/living/user, obj/effect/rune/blood/source)
	summon_tome(user, source)

/decl/blood_rune/summon_tome/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	summon_tome(user, source)
	return TRUE

/decl/blood_rune/summon_tome/proc/summon_tome(mob/living/user, atom/source)
	chant(user, source)
	user.visible_message(
		SPAN_WARNING("Rune disappears with a flash of red light, and in its place now a book lies."),
		SPAN_WARNING("You are blinded by the flash of red light! After you're able to see again, you see that now instead of the rune there's a book."),
		SPAN_WARNING("You hear a pop and smell ozone.")
	)
	new /obj/item/tome(isrune(source) ? source.loc : user.loc)
	qdel(source)