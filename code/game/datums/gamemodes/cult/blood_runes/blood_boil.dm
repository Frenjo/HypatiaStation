/decl/blood_rune/blood_boil
	name = "bloodboil"
	words = list("destroy", "see", "blood")
	incantation = "Dedo ol%btoh!"
	required_chanters = 3

	tome_order = 20
	tome_name = "Blood Boil"
	tome_heading = "Blood boil"
	tome_description = "This rune boils the blood all non-cultists in visible range. The damage is enough to instantly critically hurt any person. You need 3 cultists invoking the rune for it to work. This rune is unreliable and may cause unpredicted effect when invoked. It also drains significant amount of your health when succesfully invoked."

/decl/blood_rune/blood_boil/invoke(mob/living/user, obj/effect/rune/blood/source) //cultists need at least one DANGEROUS rune. Even if they're all stealthy.
	if(!has_enough_chanters(source))
		fizzle(user, source)
		return

	for(var/mob/living/carbon/M in viewers(user))
		if(!can_harm(M))
			continue
		M.take_overall_damage(51, 51)
		to_chat(M, SPAN_WARNING("Your blood boils!"))
		if(prob(5))
			spawn(5)
				M.gib()
	for(var/obj/effect/rune/R in view(source))
		if(prob(10))
			explosion(R.loc, -1, 0, 1, 5)
	for(var/mob/living/carbon/human/C in get_chanters(source))
		chant(C, source)
		C.take_overall_damage(15, 0)
	qdel(source)