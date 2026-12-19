/decl/blood_rune/summon_armour
	name = "armor"
	words = list("hell", "destroy", "other")
	incantation = "N'ath reth sh'yro eth d%raggathnor!"
	can_imbue = TRUE

/decl/blood_rune/summon_armour/invoke(mob/living/user, obj/effect/rune/blood/source)
	summon_armour(user, source)

/decl/blood_rune/summon_armour/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	summon_armour(user, source)
	return TRUE

/decl/blood_rune/summon_armour/proc/summon_armour(mob/living/carbon/human/user, atom/source)
	chant(user, source)
	user.visible_message(
		SPAN_WARNING("The rune disappears with a flash of red light, and a set of armor appears on [user]..."),
		SPAN_WARNING("You are blinded by the flash of red light! After you're able to see again, you see that you are now wearing a set of armor.")
	)
	user.equip_outfit(/decl/hierarchy/outfit/cult/armour)
	qdel(source)