// Humanoid remains
/decl/archaeological_find/remains
	has_prefix = FALSE
	has_material = FALSE
	new_icon = 'icons/effects/decals/blood.dmi'
	new_icon_state = "remains"
	responsive_reagent = "carbon"

/decl/archaeological_find/remains/get_item_type(obj/item/item)
	return "humanoid [pick("remains", "skeleton")]"

/decl/archaeological_find/remains/get_additional_desc(found_type, is_engraved)
	return pick("They appear almost human.", \
		"They are contorted in a most gruesome way.", \
		"They look almost peaceful.", \
		"The bones are yellowing and old, but remarkably well preserved.", \
		"The bones are scored by numerous burns and partially melted.", \
		"The are battered and broken, in some cases less than splinters are left.", \
		"The mouth is wide open in a death rictus, the victim would appear to have died screaming." \
	)

// Robot remains
/decl/archaeological_find/remains/robot
	new_icon_state = "remainsrobot"

/decl/archaeological_find/remains/robot/get_item_type(obj/item/item)
	return "[pick("mechanical", "robotic", "cyborg")] [pick("remains", "chassis", "debris")]"

/decl/archaeological_find/remains/robot/get_additional_desc(found_type, is_engraved)
	return pick("Almost mistakeable for the remains of a modern cyborg.", \
		"They are barely recognisable as anything other than a pile of waste metals.", \
		"It looks like the battered remains of an ancient robot chassis.", \
		"The chassis is rusting and old, but remarkably well preserved.", \
		"The chassis is scored by numerous burns and partially melted.", \
		"The chassis is battered and broken, in some cases only chunks of metal are left.", \
		"A pile of wires and crap metal that looks vaguely robotic." \
	)

// Xenos remains
/decl/archaeological_find/remains/xeno
	new_icon_state = "remainsxeno"

/decl/archaeological_find/remains/xeno/get_item_type(obj/item/item)
	return "alien [pick("remains", "skeleton")]"

/decl/archaeological_find/remains/xeno/get_additional_desc(found_type, is_engraved)
	return pick("It looks vaguely reptilian, but with more teeth.", \
		"They are faintly unsettling.", \
		"There is a faint aura of unease about them.", \
		"The bones are yellowing and old, but remarkably well preserved.", \
		"The bones are scored by numerous burns and partially melted.", \
		"The are battered and broken, in some cases less than splinters are left.", \
		"This creature would have been twisted and monstrous when it was alive.", \
		"It doesn't look human." \
	)