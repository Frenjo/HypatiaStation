/decl/blood_rune/sacrifice
	name = "sacrifice"
	words = list("hell", "blood", "join")
	incantation = "Barhah hra zar%garis!"
	required_chanters = 3

	tome_order = 14
	tome_name = "Sacrifice"
	tome_description = "Sacrifice rune allows you to sacrifice a living thing or a body to the Geometer of Blood. Monkeys and dead humans are the most basic sacrifices, they might or might not be enough to gain His favor. A living human is what a real sacrifice should be, however, you will need 3 people chanting the invocation to sacrifice a living person."

/decl/blood_rune/sacrifice/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/list/mob/living/victims = list()
	for(var/mob/living/carbon/human/V in source.loc)	//Checks for non-cultist humans to sacrifice
		if(!V.is_lesser_form() && !iscultist(V))
			victims += V
	for(var/obj/item/I in source.loc)	//Checks for MMIs/brains/Intellicards
		if(istype(I, /obj/item/organ/internal/brain))
			var/obj/item/organ/internal/brain/B = I
			victims += B.brainmob
		else if(istype(I, /obj/item/mmi))
			var/obj/item/mmi/B = I
			victims += B.brainmob
		else if(istype(I, /obj/item/aicard))
			for(var/mob/living/silicon/ai/A in I)
				victims += A

	var/list/mob/living/carbon/chanters = get_chanters(source)
	for_no_type_check(var/mob/living/carbon/C, chanters)
		chant(C, source)

	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	var/enough_cultists = length(chanters) >= required_chanters
	for(var/mob/living/H in victims)
		if(cultist_role.is_sacrifice_target(H.mind))
			if(!enough_cultists)
				to_chat(user, SPAN_WARNING("Your target's earthly bonds are too strong. You need more cultists to succeed in this ritual."))
				continue
			cultist_role.sacrificed += H.mind
			to_chat(user, SPAN_WARNING("The Geometer of Blood accepts this sacrifice, your objective is now complete."))
		else
			if(H.stat != DEAD && !enough_cultists)
				to_chat(user, SPAN_WARNING("The victim is still alive, you will need more cultists chanting for the sacrifice to succeed."))
				continue
			FEEDBACK_CULT_SACRIFICE_ACCEPTED(user)
			if(prob(H.stat != DEAD ? 80 : 40))
				cultist_role.grant_runeword(user)
			else if(H.stat != DEAD)
				to_chat(user, SPAN_WARNING("However, this soul was not enough to gain His favor."))
			else
				to_chat(user, SPAN_WARNING("However, a mere dead body is not enough to satisfy Him."))

		if(isrobot(H))
			H.dust() // To prevent the MMI from remaining.
		else
			H.gib()

	for(var/mob/living/carbon/M in source.loc)
		if(!M.is_lesser_form())
			continue
		if(cultist_role.is_sacrifice_target(M.mind))
			if(!enough_cultists)
				to_chat(user, SPAN_WARNING("Your target's earthly bonds are too strong. You need more cultists to succeed in this ritual."))
				continue
			cultist_role.sacrificed += M.mind
			to_chat(user, SPAN_WARNING("The Geometer of Blood accepts this sacrifice, your objective is now complete."))
		else if(prob(20))
			to_chat(user, SPAN_WARNING("The Geometer of Blood accepts your meager sacrifice."))
			cultist_role.grant_runeword(user)
		else
			to_chat(user, SPAN_WARNING("The Geometer of blood accepts this sacrifice."))
			to_chat(user, SPAN_WARNING("However, a mere monkey is not enough to satisfy Him."))
		M.gib()
/*
	for(var/mob/living/carbon/alien/A)
		for(var/mob/K in cultsinrange)
			K.say("Barhah hra zar'garis!")
		A.dust() /// A.gib() doesnt work for some reason, and dust() leaves that skull and bones thingy which we dont really need.
		if(IS_GAME_MODE(/datum/game_mode/cult))
			var/datum/game_mode/cult/cult = global.PCticker.mode
			if(prob(75))
				to_chat(usr, SPAN_WARNING("The Geometer of Blood accepts your exotic sacrifice."))
				cult.grant_runeword(usr)
			else
				to_chat(usr, SPAN_WARNING("The Geometer of Blood accepts your exotic sacrifice."))
				to_chat(usr, SPAN_WARNING("However, this alien is not enough to gain His favor."))
		else
			to_chat(usr, SPAN_WARNING("The Geometer of Blood accepts your exotic sacrifice."))
		return
	return fizzle()
*/