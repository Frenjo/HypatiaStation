/*
 * Item Actions
 *
 * Uses an item that the owner is holding or wearing.
 * These are created by items which have their item_action_types set, see /obj/item/proc/equipped().
 */
/datum/action/item_action
	name = null // Uses the name of the item if this isn't set.
	check_flags = ACTION_CHECK_CONSCIOUS | ACTION_CHECK_RESTRAINED | ACTION_CHECK_STUNNED | ACTION_CHECK_LYING

	var/uses_click_delay = TRUE // Whether this has the same delay as clicking on something.

/datum/action/item_action/trigger()
	if(uses_click_delay && owner?.next_move >= world.time)
		return FALSE
	. = ..()
	if(!.)
		return
	if(uses_click_delay)
		owner.next_move = world.time + 6
	use_item(target)

// Called when the button is clicked, once all of the checks have been made.
/datum/action/item_action/proc/use_item(obj/item/item)
	item.ui_action_click(owner)

/datum/action/item_action/is_available()
	return ..() && target.loc == owner

/datum/action/item_action/get_button_name()
	return name || "Use [target.name]"

// Returns TRUE if the button should be lit up, for things which are turned on and off.
/datum/action/item_action/proc/is_active()
	return FALSE

/datum/action/item_action/update_button()
	var/active = is_active()
	background_icon = active ? 'icons/hud/mecha_action.dmi' : initial(background_icon)
	background_icon_state = active ? "blank_on" : initial(background_icon_state)
	// The button always looks like the item does, so that it shows if it's turned on.
	button_icon = target.icon
	button_icon_state = target.icon_state
	. = ..()

/datum/action/item_action/magboots
	name = "Toggle the magboots"