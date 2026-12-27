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
	var/unavailable_colour = "#80000080" // The colour of the whole button while the action can't be used.

	var/atom/movable/screen/movable/action_button/action/button = null

	COOLDOWN_DECLARE(cooldown_end) // When this can be used again, see start_cooldown().
	var/counting_down = FALSE

/datum/action/New(atom/movable/new_target)
	. = ..()
	target = new_target

/datum/action/Destroy()
	remove()
	target = null
	QDEL_NULL(button)
	return ..()

// These can be deleted partway through doing something, which would stop them from finishing it.
/datum/action/finalize_qdel()
	queue_for_garbage()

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
	if(isnull(button)) // Some actions are never given to anybody, so those don't need one.
		button = new /atom/movable/screen/movable/action_button/action(null, src)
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
 */
/datum/action/proc/trigger()
	SHOULD_CALL_PARENT(TRUE)

	return check_available()

// Returns TRUE if the owner can currently use this action, or tells them what the problem is if they can't.
/datum/action/proc/check_available()
	. = is_available()
	if(. || isnull(owner))
		return
	var/problem = is_on_cooldown() ? "[name] is still recharging." : get_problem()
	if(isnotnull(problem))
		to_chat(owner, SPAN_WARNING(problem))

/*
 * is_available()
 *
 * Returns TRUE if the owner can currently use this action, the button changes colour if they can't.
 */
/datum/action/proc/is_available()
	if(isnull(owner) || is_on_cooldown())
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
/datum/action/proc/update_button(available = is_available())
	if(isnull(button)) // We've never been given to anybody.
		return
	button.name = get_button_name()
	button.icon = background_icon
	button.icon_state = background_icon_state
	button.set_picture(button_icon, button_icon_state, button_symbol)
	button.set_countdown(is_on_cooldown() ? ceil((cooldown_end - world.time) / (1 SECOND)) : null)
	button.color = available ? null : unavailable_colour

/*
 * start_cooldown()
 *
 * Stops this from being used again for the provided amount of time, which is counted down on the button.
 */
/datum/action/proc/start_cooldown(duration)
	COOLDOWN_START(src, cooldown_end, duration)
	if(!counting_down)
		count_down()

// Makes this usable again straight away.
/datum/action/proc/reset_cooldown()
	cooldown_end = 0
	update_button()

/datum/action/proc/is_on_cooldown()
	return !COOLDOWN_FINISHED(src, cooldown_end)

// Updates the button every second until the cooldown is over.
/datum/action/proc/count_down()
	set waitfor = FALSE

	counting_down = TRUE
	while(is_on_cooldown())
		update_button()
		sleep(min(1 SECOND, cooldown_end - world.time))
		if(GC_DESTROYED(src))
			return
	counting_down = FALSE
	update_button()