/decl/blood_rune/imbue
	name = "imbue talisman"
	words = list("hell", "technology", "join")
	incantation = "H'drak v%loso, mir'kanas verbot!"

	tome_order = 13
	tome_name = "Imbue a talisman"
	tome_description = "This rune allows you to imbue the magic of some runes into paper talismans. Create an imbue rune, then an appropriate rune beside it. Put an empty piece of paper on the imbue rune and invoke it. You will now have a one-use talisman with the power of the target rune. Using a talisman drains some health, so be careful with it. You can imbue a talisman with power of the following runes: summon tome, reveal, conceal, teleport, disable technology, communicate, deafen, blind, stun and summon cultist armor."

/decl/blood_rune/imbue/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/obj/item/paper/blank_paper
	var/has_tainted_paper = FALSE
	for(var/obj/item/paper/P in source.loc)
		if(!P.info)
			blank_paper = P
			break
		has_tainted_paper = TRUE
	if(isnull(blank_paper))
		if(has_tainted_paper)
			to_chat(user, SPAN_WARNING("The blank is tainted. It is unsuitable."))
		fizzle(user, source)
		return

	for(var/obj/effect/rune/blood/nearby_rune in orange(1, source))
		if(!nearby_rune.rune?.can_imbue)
			continue

		new /obj/item/paper/talisman(source.loc, nearby_rune.rune.type, nearby_rune.rune.has_destination ? nearby_rune.word3 : null)
		source.visible_message(SPAN_WARNING("The runes turn into dust, which then forms into an arcane image on the paper."))
		chant(user, source)
		qdel(nearby_rune)
		qdel(blank_paper)
		return

	fizzle(user, source)