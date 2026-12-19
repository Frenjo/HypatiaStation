//Soghun clothing.
/obj/item/clothing/suit/soghun
	species_restricted = list("exclude", /decl/species/vox, /decl/species/vox/armalis, /decl/species/obsedai)
	sprite_sheets = list(
		/decl/species/human = 'icons/mob/species/soghun/suit.dmi',
		/decl/species/soghun = 'icons/mob/species/soghun/suit.dmi',
		/decl/species/tajaran = 'icons/mob/species/soghun/suit.dmi',
		/decl/species/skrell = 'icons/mob/species/soghun/suit.dmi',
		/decl/species/plasmalin = 'icons/mob/species/soghun/suit.dmi'
	)

/obj/item/clothing/suit/soghun/robe
	name = "roughspun robes"
	desc = "A traditional Soghun garment."
	icon_state = "robe-soghun"
	item_state = "robe-soghun"
	body_parts_covered = UPPER_TORSO | LOWER_TORSO | LEGS | ARMS

/obj/item/clothing/suit/soghun/mantle
	name = "hide mantle"
	desc = "A rather grisly selection of cured hides and skin, sewn together to form a ragged mantle."
	icon_state = "mantle-soghun"
	item_state = "mantle-soghun"
	body_parts_covered = UPPER_TORSO