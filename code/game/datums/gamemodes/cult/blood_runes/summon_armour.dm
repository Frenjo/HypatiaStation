/decl/blood_rune/summon_armour
	name = "armor"
	words = list("hell", "destroy", "other")
	incantation = "N'ath reth sh'yro eth d%raggathnor!"
	can_imbue = TRUE

	tome_order = 23
	tome_name = "Summon Cultist Armor"
	tome_heading = "Equip Armor"
	tome_description = "When this rune is invoked, either from a rune or a talisman, it will equip the user with the armor of the followers of Nar-Sie. To use this rune to its fullest extent, make sure you are not wearing any form of headgear, armor, gloves or shoes, and make sure you are not holding anything in your hands."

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