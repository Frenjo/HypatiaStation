// Gas tank
/decl/archaeological_find/gas_tank
	possible_items = list(
		/obj/item/tank/air = 2,
		/obj/item/tank/anesthetic = 3,
		/obj/item/tank/plasma = 3
	)

/decl/archaeological_find/gas_tank/get_item_type(obj/item/item)
	return pick("cylinder", "tank", "chamber")

/decl/archaeological_find/gas_tank/get_additional_desc(found_type, is_engraved)
	return "It [pick("gloops", "sloshes")] slightly when you shake it."

// Tool
/decl/archaeological_find/tool
	item_type = "tool"
	possible_items = list(
		/obj/item/wrench = 4,
		/obj/item/crowbar = 3,
		/obj/item/screwdriver = 9
	)
	responsive_reagent = "iron"

/decl/archaeological_find/tool/get_additional_desc(found_type, is_engraved)
	return "[pick("It doesn't look safe.", \
	"You wonder what it was used for", \
	"There appear to be [pick("dark red", "dark purple", "dark green", "dark blue")] stains on it")]."

// Teleporter beacon
/decl/archaeological_find/beacon
	possible_items = list(/obj/item/radio/beacon = 1)
	new_icon = 'icons/obj/xenoarchaeology.dmi'
	talking_chance = 0
	responsive_reagent = "potassium"

/decl/archaeological_find/beacon/get_icon_state()
	return "unknown[rand(1, 4)]"

// Stock parts
/decl/archaeological_find/stock_part
	uses_item_name = TRUE
	has_material = FALSE
	responsive_reagent = "potassium"

/decl/archaeological_find/stock_part/create_item(atom/location)
	var/part_path = pick(subtypesof(/obj/item/stock_part))
	return new part_path(location)

// Handcuffs
/decl/archaeological_find/handcuffs
	item_type = "handcuffs"
	possible_items = list(/obj/item/handcuffs = 1)

/decl/archaeological_find/handcuffs/get_additional_desc(found_type, is_engraved)
	return "[pick("They appear to be for securing two things together", "Looks kinky", "Doesn't seem like a children's toy")]."

// Bear trap
/decl/archaeological_find/bear_trap
	has_prefix = FALSE
	possible_items = list(/obj/item/legcuffs/beartrap = 1)

/decl/archaeological_find/bear_trap/get_item_type(obj/item/item)
	return "[pick("wicked", "evil", "byzantine", "dangerous")] looking [pick("device", "contraption", "thing", "trap")]"

/decl/archaeological_find/bear_trap/get_additional_desc(found_type, is_engraved)
	return "[pick("It looks like it could take a limb off", \
	"Could be some kind of animal trap", \
	"There appear to be [pick("dark red", "dark purple", "dark green", "dark blue")] stains along part of it")]."