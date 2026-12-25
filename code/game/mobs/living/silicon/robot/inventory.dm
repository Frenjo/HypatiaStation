/*
 * Cyborg Modules
 *
 * A cyborg's modules are kept inside of its model until they're equipped into one of its module slots.
 * It's best to use these procs rather than moving modules around by hand, as they also handle things like the HUD.
 */
// Returns the thing in our active hand, which is whatever's in our selected module slot.
/mob/living/silicon/robot/get_active_hand()
	return module_active

// Returns everything which is in our module slots, without any of the empty ones.
/mob/living/silicon/robot/proc/get_equipped_modules()
	RETURN_TYPE(/list/obj/item)

	. = list()
	for_no_type_check(var/obj/item/module, module_slots)
		if(isnotnull(module))
			. += module

// Puts one of our model's modules into the first empty module slot.
/mob/living/silicon/robot/proc/equip_module(obj/item/module)
	if(weapon_lock)
		to_chat(src, SPAN_WARNING("Weapon lock active, unable to use modules! Count: [weaponlock_time]."))
		return FALSE
	if(module in module_slots)
		return FALSE

	var/slot = module_slots.Find(null)
	if(!slot)
		to_chat(src, SPAN_WARNING("You need to disable a module first!"))
		return FALSE

	module_slots[slot] = module
	module.forceMove(src)
	module.layer_to_hud()

	refresh_module_inventory()
	update_items()
	return TRUE

// Empties a module slot, putting whatever was in it back into our model.
/mob/living/silicon/robot/proc/empty_module_slot(slot)
	var/obj/item/module = module_slots[slot]
	if(isnull(module))
		return

	module_slots[slot] = null
	if(module_active == module)
		module_active = null
	highlight_module(slot, FALSE)

	client?.screen.Remove(module)
	module.maptext = ""
	if(module.loc == src) // It might have been used up or put somewhere else.
		module.forceMove(model)

// Stores the selected module.
/mob/living/silicon/robot/proc/uneq_active()
	if(isnull(module_active))
		return
	empty_module_slot(get_selected_module())
	refresh_module_inventory()
	updateicon()

// Cyborgs store their selected module instead of dropping it.
// This isn't drop_item() as that gets called whenever something's put into a machine, which would store grippers.
/mob/living/silicon/robot/drop_item_v()
	if(stat != CONSCIOUS)
		return FALSE
	if(isnull(module_active))
		to_chat(src, SPAN_WARNING("You don't have a module selected."))
		return FALSE

	uneq_active()
	return TRUE

// Stores every module.
/mob/living/silicon/robot/proc/uneq_all()
	for(var/slot in 1 to length(module_slots))
		empty_module_slot(slot)
	refresh_module_inventory()
	updateicon()

// Empties the module slot of anything which gets used up or taken away.
/mob/living/silicon/robot/drop_from_inventory(obj/item/item, atom/destination = null)
	var/slot = module_slots.Find(item)
	if(!slot)
		return ..()

	empty_module_slot(slot)
	if(!GC_DESTROYED(item))
		item.reset_plane_and_layer()
		item.forceMove(destination || loc)
		item.dropped(src)
	return TRUE

// Opens our model's inventory, or closes it if it's already open.
/mob/living/silicon/robot/proc/toggle_module_inventory()
	if(s_active == model.storage)
		model.storage.close(src)
		return
	if(weapon_lock)
		to_chat(src, SPAN_WARNING("Weapon lock active, unable to use modules! Count: [weaponlock_time]."))
		return
	model.storage.open(src)

// Updates our model's inventory if it's open.
/mob/living/silicon/robot/proc/refresh_module_inventory()
	if(isnotnull(client) && isnotnull(s_active) && s_active == model.storage)
		s_active.refresh_ui(src)

// Highlights a module slot on the HUD and stops highlighting the others, or just stops highlighting that one.
/mob/living/silicon/robot/proc/highlight_module(number, highlighted = TRUE)
	var/datum/hud/robot/robot_hud = hud_used
	if(!istype(robot_hud))
		return
	if(!highlighted)
		robot_hud.module_icons[number].icon_state = "inv[number]"
		return
	for(var/i in 1 to length(robot_hud.module_icons))
		robot_hud.module_icons[i].icon_state = i == number ? "inv[i] +a" : "inv[i]"

// Returns the number of the selected module slot, or 0 if none are selected.
/mob/living/silicon/robot/proc/get_selected_module()
	return isnotnull(module_active) ? module_slots.Find(module_active) : 0

// Selects a module slot, as long as there's something in it.
/mob/living/silicon/robot/proc/select_module(slot)
	if(isnull(module_slots[slot]))
		return
	module_active = module_slots[slot]
	highlight_module(slot)
	updateicon()

// Stops using the selected module without storing it.
/mob/living/silicon/robot/proc/deselect_module()
	var/slot = get_selected_module()
	if(!slot)
		return
	module_active = null
	highlight_module(slot, FALSE)
	updateicon()

// Selects a module slot, or deselects it if it's already selected.
/mob/living/silicon/robot/proc/toggle_module(slot)
	if(slot == get_selected_module() || isnull(module_slots[slot]))
		deselect_module()
	else
		select_module(slot)

// Selects the next module slot which has something in it.
/mob/living/silicon/robot/proc/cycle_modules()
	var/selected_slot = get_selected_module()
	var/slot_count = length(module_slots)
	for(var/i in 1 to slot_count)
		var/slot = (selected_slot + i - 1) % slot_count + 1
		if(slot == selected_slot) // There's nothing else to select, so just deselect it.
			deselect_module()
			return
		if(isnotnull(module_slots[slot]))
			select_module(slot)
			return