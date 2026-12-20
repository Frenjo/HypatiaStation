// Cult blade
/decl/archaeological_find/cult_blade
	uses_item_name = TRUE
	has_prefix = FALSE
	has_material = FALSE
	possible_items = list(/obj/item/melee/cultblade = 1)
	responsive_reagent = "potassium"

// Arcane clothing
/decl/archaeological_find/cult_robes
	uses_item_name = TRUE
	has_prefix = FALSE
	possible_items = list(
		/obj/item/clothing/head/culthood = 1,
		/obj/item/clothing/head/magus = 1,
		/obj/item/clothing/head/culthood/alt = 1,
		/obj/item/clothing/head/helmet/space/cult = 1
	)
	responsive_reagent = "potassium"

// Soulstone
/decl/archaeological_find/soulstone
	uses_item_name = TRUE
	has_prefix = FALSE
	has_material = FALSE
	possible_items = list(/obj/item/soulstone = 1)
	responsive_reagent = "nitrogen"