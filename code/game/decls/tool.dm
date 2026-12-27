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

// Does a job on something with this type of tool. Returns TRUE if it was finished.
// The delay is multiplied by the tool's speed. The messages are only shown if the job can be started.
// heard_message is for anybody who can't see it, and needs an others_message as well.
// This doesn't use anything up. If the job needs some fuel or cable then provide the amount here, and call use_up() once it's finished.
/decl/tool/proc/do_job(obj/item/tool, mob/user, atom/target, delay = 0, message = null, others_message = null, heard_message = null, volume = 50, amount = 0)
	if(!can_use(tool, user, amount))
		return FALSE

	if(isnotnull(others_message))
		user.visible_message(others_message, message, heard_message)
	else if(isnotnull(message))
		to_chat(user, message)
	if(isnotnull(use_sound))
		playsound(target, islist(use_sound) ? pick(use_sound) : use_sound, volume, 1)
	on_start(tool, user)

	if(!delay)
		return TRUE
	// Anything could have happened while they were working, so this checks everything again afterwards.
	return do_after(user, user.start_work(delay * tool.tool_types[type]), target, bar_over_user = TRUE) && !GC_DESTROYED(target) && can_use(tool, user, amount)

// Returns TRUE if the item can be used as this type of tool right now, otherwise tells the user why not.
/decl/tool/proc/can_use(obj/item/tool, mob/user, amount = 0)
	return !GC_DESTROYED(tool) && tool.has_tool_type(type)

// Called when a job is started.
/decl/tool/proc/on_start(obj/item/tool, mob/user)
	return

// Uses up some of the tool's fuel or cable. Returns FALSE if there isn't enough.
/decl/tool/proc/use_up(obj/item/tool, amount)
	return TRUE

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

// Welders have to be lit, and flash the user's eyes.
/decl/tool/welder/can_use(obj/item/welding_torch/torch, mob/user, amount = 0)
	if(!..())
		return FALSE
	if(!torch.isOn())
		to_chat(user, SPAN_WARNING("\The [torch] needs to be lit to do this."))
		return FALSE
	if(torch.get_fuel() < amount)
		FEEDBACK_NOT_ENOUGH_WELDING_FUEL(user)
		return FALSE
	return TRUE

/decl/tool/welder/on_start(obj/item/welding_torch/torch, mob/user)
	torch.eyecheck(user)

/decl/tool/welder/use_up(obj/item/welding_torch/torch, amount)
	return torch.remove_fuel(amount)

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

// Cable has to be long enough.
/decl/tool/cable_coil/can_use(obj/item/stack/cable_coil/coil, mob/user, amount = 0)
	if(!..())
		return FALSE
	if(coil.amount < amount)
		to_chat(user, SPAN_WARNING("You need [amount] lengths of cable to do this."))
		return FALSE
	return TRUE

/decl/tool/cable_coil/use_up(obj/item/stack/cable_coil/coil, amount)
	return coil.use(amount)

// Kitchen knives, scalpels and anything else for careful cutting.
/decl/tool/knife
	name = "knife"
	menu_icon = /obj/item/kitchenknife::icon
	menu_icon_state = /obj/item/kitchenknife::icon_state

// Anything for chopping, including saws and energy weapons.
/decl/tool/axe
	name = "axe"
	menu_icon = /obj/item/hatchet::icon
	menu_icon_state = /obj/item/hatchet::icon_state

// Two-handed axes have to be held in both hands, and energy weapons have to be switched on.
/decl/tool/axe/can_use(obj/item/tool, mob/user, amount = 0)
	if(!..())
		return FALSE
	if(!is_ready(tool))
		GET_COMPONENT_FROM(grip, /datum/component/two_handed, tool)
		to_chat(user, SPAN_WARNING("\The [tool] needs to be [isnotnull(grip) ? "held in both hands" : "switched on"] to do this."))
		return FALSE
	return TRUE

// Returns TRUE if the axe can chop things right now. Unlike can_use(), this doesn't tell the user why not.
/decl/tool/axe/proc/is_ready(obj/item/tool)
	GET_COMPONENT_FROM(grip, /datum/component/two_handed, tool)
	if(isnotnull(grip))
		return grip.is_wielded()
	GET_COMPONENT_FROM(extension, /datum/component/extendable_weapon, tool)
	return isnull(extension) || extension.is_extended()