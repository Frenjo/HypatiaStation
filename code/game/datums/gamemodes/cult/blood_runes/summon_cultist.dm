/decl/blood_rune/summon_cultist
	name = "cultsummon"
	words = list("join", "other", "self")
	incantation = "N'ath reth sh'yro eth d%rekkathnor!"
	required_chanters = 3

	tome_order = 16
	tome_name = "Summon cultist"
	tome_description = "This rune allows you to summon a fellow cultist to your location. The target cultist must be unhandcuffed ant not buckled to anything. You also need to have 3 people chanting at the rune to succesfully invoke it. Invoking it takes heavy strain on the bodies of all chanting cultists."

/decl/blood_rune/summon_cultist/invoke(mob/living/user, obj/effect/rune/blood/source)
	if(!has_enough_chanters(source))
		fizzle(user, source)
		return

	var/list/mob/living/carbon/choices = list()
	for_no_type_check(var/datum/mind/cultist_mind, get_antagonists(/decl/special_role/cultist))
		if(iscarbon(cultist_mind.current) && cultist_mind.current != user)
			choices += cultist_mind.current
	var/mob/living/carbon/cultist = input(user, "Choose the one who you want to summon", "Followers of Geometer") as null|anything in choices
	if(isnull(cultist))
		fizzle(user, source)
		return
	if(cultist == user) //just to be sure.
		return
	if(cultist.buckled || cultist.handcuffed || (!isturf(cultist.loc) && !istype(cultist.loc, /obj/structure/closet)))
		to_chat(user, SPAN_WARNING("You cannot summon \the [cultist], for his shackles of blood are strong."))
		fizzle(user, source)
		return

	cultist.forceMove(source.loc)
	cultist.lying = 1
	cultist.regenerate_icons()
	for(var/mob/living/carbon/human/C in get_chanters(source))
		chant(C, source)
		C.take_overall_damage(25, 0)
	user.visible_message(
		SPAN_WARNING("Rune disappears with a flash of red light, and in its place now a body lies."),
		SPAN_WARNING("You are blinded by the flash of red light! After you're able to see again, you see that now instead of the rune there's a body."),
		SPAN_WARNING("You hear a pop and smell ozone.")
	)
	qdel(source)