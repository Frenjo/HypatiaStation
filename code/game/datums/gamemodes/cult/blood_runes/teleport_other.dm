/decl/blood_rune/teleport_other
	name = "itemport"
	words = list("travel", "other")
	has_destination = TRUE
	incantation = "Sas%so c'arta forbici tarem!"
	required_chanters = 3

/decl/blood_rune/teleport_other/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/list/obj/effect/rune/blood/destinations = get_linked_runes(source, source.word3)
	if(length(destinations) >= 2)
		wear_out(user, source)
		return
	if(!length(destinations) || !has_enough_chanters(source))
		fizzle(user, source)
		return

	chant(user, source)
	user.visible_message(
		SPAN_WARNING("You feel air moving from the rune - like as it was swapped with somewhere else."),
		SPAN_WARNING("You feel air moving from the rune - like as it was swapped with somewhere else."),
		SPAN_WARNING("You smell ozone.")
	)
	var/turf/target_turf = GET_TURF(destinations[1])
	for(var/obj/O in source.loc)
		if(!O.anchored)
			O.forceMove(target_turf)
	for(var/mob/M in source.loc)
		M.forceMove(target_turf)