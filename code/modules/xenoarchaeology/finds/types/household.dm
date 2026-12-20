// Bowl
/decl/archaeological_find/bowl
	item_type = "bowl"
	possible_items = list(/obj/item/reagent_holder/glass = 1)
	new_icon = 'icons/obj/xenoarchaeology.dmi'
	new_icon_state = "bowl"
	engraving_chance = 100

/decl/archaeological_find/bowl/get_additional_desc(found_type, is_engraved)
	if(prob(20))
		return "There appear to be [pick("dark", "faintly glowing", "pungent", "bright")] [pick("red", "purple", "green", "blue")] stains inside."

// Urn
/decl/archaeological_find/bowl/urn
	item_type = "urn"
	new_icon_state = "urn"

/decl/archaeological_find/bowl/urn/get_additional_desc(found_type, is_engraved)
	if(prob(20))
		return "It [pick("whispers faintly", "makes a quiet roaring sound", "whistles softly", "thrums quietly", "throbs")] if you put it to your ear."

// Cutlery
/decl/archaeological_find/cutlery
	possible_items = list(
		/obj/item/kitchen/utensil/fork = 2,
		/obj/item/kitchen/utensil/knife = 3,
		/obj/item/kitchen/utensil/spoon = 3
	)

/decl/archaeological_find/cutlery/get_item_type(obj/item/item)
	return pick("fork", "spoon", "knife")

/decl/archaeological_find/cutlery/get_additional_desc(found_type, is_engraved)
	return "[pick("It's like no [found_type] you've ever seen before", \
	"It's a mystery how anyone is supposed to eat with this", \
	"You wonder what the creator's mouth was shaped like")]."

// Statuette
/decl/archaeological_find/statuette
	item_type = "statuette"
	new_icon_state = "statuette"

/decl/archaeological_find/statuette/get_additional_desc(found_type, is_engraved)
	return "It depicts a [pick("small", "ferocious", "wild", "pleasing", "hulking")] \
	[pick("alien figure", "rodent-like creature", "reptilian alien", "primate", "unidentifiable object")] \
	[pick("performing unspeakable acts", "posing heroically", "in a fetal position", "cheering", "sobbing", "making a plaintive gesture", "making a rude gesture")]."

// Instrument
/decl/archaeological_find/instrument
	item_type = "instrument"
	new_icon_state = "instrument"
	engraving_chance = 30

/decl/archaeological_find/instrument/get_additional_desc(found_type, is_engraved)
	if(is_engraved)
		return "[pick("You're not sure how anyone could have played this", \
		"You wonder how many mouths the creator had", \
		"You wonder what it sounds like", \
		"You wonder what kind of music was made with it")]."

// Coin
/decl/archaeological_find/coin
	uses_item_name = TRUE
	has_prefix = FALSE
	has_material = FALSE
	engraving_chance = 100
	responsive_reagent = "iron"

/decl/archaeological_find/coin/create_item(atom/location)
	//assuming there are 10 types of coins
	var/chance = 10
	for(var/coin_path in typesof(/obj/item/coin))
		if(prob(chance))
			return new coin_path(location)
		chance += 10
	return ..()

// Box
/decl/archaeological_find/box
	item_type = "box"
	possible_items = list(/obj/item/box = 1)
	new_icon = 'icons/obj/xenoarchaeology.dmi'
	new_icon_state = "box"
	engraving_chance = 30

// Pen
/decl/archaeological_find/pen
	uses_item_name = TRUE
	possible_items = list(
		/obj/item/pen = 3,
		/obj/item/pen/sleepypen = 1
	)
	engraving_chance = 30

// Lighter
/decl/archaeological_find/lighter
	possible_items = list(/obj/item/lighter = 1)
	engraving_chance = 30
	additional_desc = "There is a tiny device attached."

/decl/archaeological_find/lighter/get_item_type(obj/item/item)
	return pick("cylinder", "tank", "chamber")