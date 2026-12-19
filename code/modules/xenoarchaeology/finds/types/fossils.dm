// Bone/skull
/decl/archaeological_find/fossil
	has_prefix = FALSE
	has_material = FALSE
	possible_items = list(
		/obj/item/fossil/bone = 9,
		/obj/item/fossil/skull = 3,
		/obj/item/fossil/skull/horned = 2
	)
	additional_desc = "A fossilised part of an alien, long dead."
	responsive_reagent = "carbon"

// Shell
/decl/archaeological_find/fossil/shell
	possible_items = list(/obj/item/fossil/shell = 1)
	engraving_chance = 10
	additional_desc = "A fossilised, pre-Stygian alien crustacean."

// Plant
/decl/archaeological_find/fossil/plant
	uses_item_name = TRUE
	possible_items = list(/obj/item/fossil/plant = 1)
	additional_desc = "A fossilised shred of alien plant matter."