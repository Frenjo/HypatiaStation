/decl/blood_rune/teleport
	name = "teleport"
	words = list("travel", "self")
	has_destination = TRUE
	incantation = "Sas%so c'arta forbici!"
	can_imbue = TRUE

	tome_order = 1
	tome_name = "Teleport self"
	tome_description = "Teleport rune is a special rune, as it only needs two words, with the third word being destination. Basically, when you have two runes with the same destination, invoking one will teleport you to the other one. If there are more than 2 runes, you will be teleported to a random one. Runes with different third words will create separate networks. You can imbue this rune into a talisman, giving you a great escape mechanism."

/decl/blood_rune/teleport/invoke(mob/living/user, obj/effect/rune/blood/source)
	teleport(user, source, source.word3)

/decl/blood_rune/teleport/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	return teleport(user, source, source.destination)

// Returns FALSE if there wasn't anywhere to go.
/decl/blood_rune/teleport/proc/teleport(mob/living/user, atom/source, destination)
	var/list/obj/effect/rune/blood/destinations = list()
	for_no_type_check(var/obj/effect/rune/blood/linked_rune, get_linked_runes(source, destination))
		if(isplayerlevel(linked_rune.z))
			destinations += linked_rune

	if(!length(destinations))
		fizzle(user, source)
		return FALSE
	if(length(destinations) >= 5)
		wear_out(user, source)
		return TRUE

	chant(user, source)
	user.visible_message(
		SPAN_WARNING("[user] disappears in a flash of red light!"),
		SPAN_WARNING("You feel as your body gets dragged through the dimension of Nar-Sie!"),
		SPAN_WARNING("You hear a sickening crunch and sloshing of viscera.")
	)
	user.forceMove(GET_TURF(pick(destinations)))
	return TRUE