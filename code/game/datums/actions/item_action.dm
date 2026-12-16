/*
 * Item Actions
 *
 * Uses an item that the owner is holding or wearing.
 * These are created by items which have their action_type set, see /obj/item/proc/equipped().
 */
/datum/action/item_action
	name = null // Uses the name of the item if this isn't set.
	check_flags = ACTION_CHECK_CONSCIOUS | ACTION_CHECK_RESTRAINED | ACTION_CHECK_STUNNED | ACTION_CHECK_LYING

/datum/action/item_action/trigger()
	if(owner?.next_move >= world.time)
		return FALSE
	. = ..()
	if(!.)
		return
	owner.next_move = world.time + 6

	var/obj/item/item = target
	item.ui_action_click(owner)

/datum/action/item_action/is_available()
	return ..() && target.loc == owner

/datum/action/item_action/get_button_name()
	return name || "Use [target.name]"

/datum/action/item_action/update_button()
	// The button always looks like the item does, so that it shows if it's turned on.
	button_icon = target.icon
	button_icon_state = target.icon_state
	. = ..()

/datum/action/item_action/magboots
	name = "Toggle the magboots"