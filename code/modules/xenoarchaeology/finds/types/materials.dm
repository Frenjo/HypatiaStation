// Sheets of material
/decl/archaeological_find/sheets
	uses_item_name = TRUE
	has_material = FALSE
	possible_items = list(
		/obj/item/stack/sheet/steel = 1,
		/obj/item/stack/sheet/plasteel = 1,
		/obj/item/stack/sheet/glass = 1,
		/obj/item/stack/sheet/glass/reinforced = 1,
		/obj/item/stack/sheet/sandstone = 1,
		/obj/item/stack/sheet/silver = 2,
		/obj/item/stack/sheet/gold = 1,
		/obj/item/stack/sheet/enruranium = 1,
		/obj/item/stack/sheet/plasma = 1,
		/obj/item/stack/sheet/mythril = 1
	)
	responsive_reagent = "iron"

/decl/archaeological_find/sheets/create_item(atom/location)
	var/obj/item/stack/sheet/sheets = ..()
	sheets.amount = rand(5, 45)
	return sheets

// Rods
/decl/archaeological_find/rods
	uses_item_name = TRUE
	has_prefix = FALSE
	has_material = FALSE
	possible_items = list(/obj/item/stack/rods = 1)
	responsive_reagent = "iron"

// Shard
/decl/archaeological_find/shard
	uses_item_name = TRUE
	has_prefix = FALSE
	has_material = FALSE
	possible_items = list(
		/obj/item/shard = 1,
		/obj/item/shard/plasma = 1
	)
	responsive_reagent = "nitrogen"

// Crystal
/decl/archaeological_find/crystal
	has_prefix = FALSE
	has_material = FALSE
	engraving_chance = 10
	responsive_reagent = "nitrogen"

	// Every kind of crystal, along with how it looks.
	var/static/list/crystal_types = list(
		"smooth green crystal" = "Green lump",
		"irregular purple crystal" = "Phazon",
		"rough red crystal" = "changerock",
		"smooth red crystal" = "ore"
	)

// The crystal's picture depends on which kind it is.
/decl/archaeological_find/crystal/get_item_type(obj/item/item)
	. = pick(crystal_types)
	item.icon_state = crystal_types[.]

/decl/archaeological_find/crystal/get_additional_desc(found_type, is_engraved)
	return pick("It shines faintly as it catches the light.", "It appears to have a faint inner glow.", "It seems to draw you inward as you look it at.", "Something twinkles faintly as you look at it.", "It's mesmerizing to behold.")