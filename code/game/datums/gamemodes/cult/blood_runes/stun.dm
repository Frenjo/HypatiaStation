/decl/blood_rune/stun
	name = "stun"
	words = list("join", "hide", "technology")
	incantation = "Fuu ma%jin!"
	can_imbue = TRUE
	talisman_needs_target = TRUE

	tome_order = 22
	tome_name = "Stun"
	tome_description = "Unlike other runes, this ons is supposed to be used in talisman form. When invoked directly, it simply releases some dark energy, briefly stunning everyone around. When imbued into a talisman, you can force all of its energy into one person, stunning him so hard he cant even speak. However, effect wears off rather fast."

// When this is used as a rune, it flashes and stuns everyone around.
/decl/blood_rune/stun/invoke(mob/living/user, obj/effect/rune/blood/source)
	chant(user, source)
	for(var/mob/living/L in viewers(source))
		if(iscarbon(L))
			var/mob/living/carbon/C = L
			C.flash_screen("e_flash")
			if(C.stuttering < 1 && !(MUTATION_HULK in C.mutations))
				C.stuttering = 1
			C.Weaken(1)
			C.Stun(1)
			C.show_message(SPAN_WARNING("The rune explodes in a bright flash."), 3)
		else if(issilicon(L))
			var/mob/living/silicon/S = L
			S.Weaken(5)
			S.show_message(SPAN_WARNING("BZZZT... The rune has exploded in a bright flash."), 3)
	qdel(source)

// When this is used as a talisman, it stuns and mutes one person.
/decl/blood_rune/stun/invoke_talisman(mob/living/user, obj/item/paper/talisman/source, mob/living/target)
	. = TRUE
	user.say("Dream sign ''Evil sealing talisman'[pick("'", "`")]!")
	if(isnotnull(locate(/obj/item/nullrod) in target))
		target.visible_message(SPAN_DANGER("[user] invokes a talisman at [target], but they are unaffected!"))
		return

	target.visible_message(SPAN_DANGER("[user] invokes a talisman at [target]!"))
	if(issilicon(target))
		target.Weaken(15)
	else if(iscarbon(target))
		var/mob/living/carbon/C = target
		C.flash_screen("e_flash")
		if(!(MUTATION_HULK in C.mutations))
			C.silent += 15
		C.Weaken(25)
		C.Stun(25)