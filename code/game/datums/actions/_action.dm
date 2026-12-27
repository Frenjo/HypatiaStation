/*
 * Actions
 *
 * Something that a mob can do by clicking a button at the top of its screen.
 * These are given to a mob by grant() and taken away again by remove().
 */
/datum/action
	var/name = "Generic Action"

	var/atom/movable/target = null // The thing that this action controls, if any.
	var/mob/living/owner = null // The mob which currently has this action.
	var/check_flags = 0 // The conditions that the owner has to meet, see code/__DEFINES/flags/action.dm.

	// The button's background and the picture on top of it.
	var/background_icon = 'icons/hud/screen1_action.dmi'
	var/background_icon_state = "action_blank"
	var/button_icon = null
	var/button_icon_state = null
	var/button_symbol = null // If set, this state from screen1_action.dmi is drawn over the picture.

	var/atom/movable/screen/movable/action_button/action/button = null

/datum/action/New(atom/movable/new_target)
	. = ..()
	target = new_target
	button = new /atom/movable/screen/movable/action_button/action(null, src)

/datum/action/Destroy()
	remove()
	target = null
	QDEL_NULL(button)
	return ..()

/*
 * grant()
 *
 * Gives this action to the provided mob, taking it away from its previous owner.
 * If update_buttons is FALSE then update_action_buttons() needs to be called on the mob afterwards.
 */
/datum/action/proc/grant(mob/living/new_owner, update_buttons = TRUE)
	SHOULD_CALL_PARENT(TRUE)

	if(owner == new_owner)
		return
	remove()
	owner = new_owner
	LAZYADD(owner.actions, src)
	if(update_buttons)
		owner.update_action_buttons()

/*
 * remove()
 *
 * Takes this action away from its owner.
 * If update_buttons is FALSE then update_action_buttons() needs to be called on the mob afterwards.
 */
/datum/action/proc/remove(update_buttons = TRUE)
	SHOULD_CALL_PARENT(TRUE)

	if(isnull(owner))
		return
	var/mob/living/old_owner = owner
	owner = null
	LAZYREMOVE(old_owner.actions, src)
	old_owner.client?.screen.Remove(button)
	button.moved = FALSE
	if(update_buttons)
		old_owner.update_action_buttons()

/*
 * trigger()
 *
 * Called when the button is clicked.
 * Overrides should call the parent first and stop if it returns FALSE.
 * If there's a problem then the owner is told what it is.
 */
/datum/action/proc/trigger()
	SHOULD_CALL_PARENT(TRUE)

	. = is_available()
	if(. || isnull(owner))
		return
	var/problem = get_problem()
	if(isnotnull(problem))
		to_chat(owner, SPAN_WARNING(problem))

/*
 * is_available()
 *
 * Returns TRUE if the owner can currently use this action, the button is red if they can't.
 */
/datum/action/proc/is_available()
	if(isnull(owner))
		return FALSE
	if(HAS_ACTION_CHECK_FLAGS(src, ACTION_CHECK_CONSCIOUS) && owner.stat)
		return FALSE
	if(HAS_ACTION_CHECK_FLAGS(src, ACTION_CHECK_RESTRAINED) && owner.restrained())
		return FALSE
	if(HAS_ACTION_CHECK_FLAGS(src, ACTION_CHECK_STUNNED) && owner.is_stunned())
		return FALSE
	if(HAS_ACTION_CHECK_FLAGS(src, ACTION_CHECK_LYING) && owner.lying)
		return FALSE
	return isnull(get_problem())

// Returns the reason why this can't be used at the moment, or null if it can.
/datum/action/proc/get_problem()
	return null

// Returns the name which is shown on the button.
/datum/action/proc/get_button_name()
	return name

/*
 * update_button()
 *
 * Updates the button's name, picture and colour.
 * Overrides should change the icon vars before calling the parent.
 */
/datum/action/proc/update_button()
	button.name = get_button_name()
	button.icon = background_icon
	button.icon_state = background_icon_state
	button.set_picture(button_icon, button_icon_state, button_symbol)
	button.color = is_available() ? null : "#80000080"