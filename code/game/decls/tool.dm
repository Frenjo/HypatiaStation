/*
 * Tools
 *
 * Each of these is a kind of tool, rather than an item.
 * An item's tool_types var decides which of them it counts as, so any item can be a wrench without being a /obj/item/wrench.
 *
 * Things which need a tool should check it with the procs in code/__HELPERS/tools.dm, not with istype().
 */
/decl/tool
	var/name
	var/use_sound = null // The sound that this makes when it's used, or a list of sounds to pick from.
	// The sprite for this in the menu for choosing between tools.
	var/menu_icon
	var/menu_icon_state

/decl/tool/wrench
	name = "wrench"
	menu_icon = /obj/item/wrench::icon
	menu_icon_state = /obj/item/wrench::icon_state
	use_sound = 'sound/items/Ratchet.ogg'

/decl/tool/screwdriver
	name = "screwdriver"
	menu_icon = /obj/item/screwdriver::icon
	menu_icon_state = /obj/item/screwdriver::icon_state
	use_sound = 'sound/items/Screwdriver.ogg'

/decl/tool/crowbar
	name = "crowbar"
	menu_icon = /obj/item/crowbar::icon
	menu_icon_state = /obj/item/crowbar::icon_state
	use_sound = 'sound/items/Crowbar.ogg'

/decl/tool/wirecutters
	name = "wirecutters"
	menu_icon = /obj/item/wirecutters::icon
	menu_icon_state = /obj/item/wirecutters::icon_state
	use_sound = 'sound/items/Wirecutter.ogg'

// For now, anything which counts as a welder has to be a /obj/item/welding_torch, as that's where the fuel is handled.
/decl/tool/welder
	name = "welder"
	menu_icon = /obj/item/welding_torch::icon
	menu_icon_state = /obj/item/welding_torch::icon_state
	use_sound = list('sound/items/Welder.ogg', 'sound/items/Welder2.ogg')

/decl/tool/multitool
	name = "multitool"
	menu_icon = /obj/item/multitool::icon
	menu_icon_state = /obj/item/multitool::icon_state

// Likewise, anything which counts as this has to be a /obj/item/stack/cable_coil.
/decl/tool/cable_coil
	name = "cable coil"
	menu_icon = /obj/item/stack/cable_coil::icon
	menu_icon_state = /obj/item/stack/cable_coil::icon_state
	use_sound = 'sound/items/Deconstruct.ogg'