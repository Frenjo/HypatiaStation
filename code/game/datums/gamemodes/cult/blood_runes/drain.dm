/decl/blood_rune/drain
	name = "drain"
	words = list("travel", "blood", "self")
	incantation = "Yu%gular faras desdae. Havas mithum javara. Umathar uf'kal thenar!"

	tome_order = 7
	tome_name = "Drain blood"
	tome_heading = "Drain Blood"
	tome_description = "This rune instantly heals you of some brute damage at the expense of a person placed on top of the rune. Whenever you invoke a drain rune, ALL drain runes on the station are activated, draining blood from anyone located on top of those runes. This includes yourself, though the blood you drain from yourself just comes back to you. This might help you identify this rune when studying words. One drain gives up to 25HP per each victim, but you can repeat it if you need more. Draining only works on living people, so you might need to recharge your \"Battery\" once its empty. Drinking too much blood at once might cause blood hunger."

/decl/blood_rune/drain/invoke(mob/living/carbon/user, obj/effect/rune/blood/source)
	if(!iscarbon(user))
		fizzle(user, source)
		return

	var/drain = 0
	for_no_type_check(var/obj/effect/rune/blood/linked_rune, get_linked_runes()) // This includes the one that's being used.
		for(var/mob/living/carbon/D in linked_rune.loc)
			if(D.stat != DEAD)
				var/bdrain = rand(1, 25)
				to_chat(D, SPAN_WARNING("You feel weakened."))
				D.take_overall_damage(bdrain, 0)
				drain += bdrain
	if(!drain)
		fizzle(user, source)
		return

	chant(user, source)
	user.visible_message(
		SPAN_WARNING("Blood flows from the rune into [user]!"),
		SPAN_WARNING("The blood starts flowing from the rune and into your frail mortal body. You feel... empowered."),
		SPAN_WARNING("You hear a liquid flowing.")
	)
	if(user.bhunger)
		user.bhunger = max(user.bhunger - 2 * drain, 0)
	if(drain >= 50)
		user.visible_message(
			SPAN_WARNING("[user]'s eyes give off eerie red glow!"),
			SPAN_WARNING("...but it wasn't nearly enough. You crave, crave for more. The hunger consumes you from within."),
			SPAN_WARNING("You hear a heartbeat.")
		)
		user.bhunger += drain
		spawn()
			while(!GC_DESTROYED(user) && user.bhunger > 0)
				sleep(50)
				user.take_overall_damage(3, 0)
				user.bhunger--
		return

	user.heal_organ_damage(drain % 5, 0)
	drain -= drain % 5
	while(drain > 0)
		sleep(2)
		user.heal_organ_damage(5, 0)
		drain -= 5