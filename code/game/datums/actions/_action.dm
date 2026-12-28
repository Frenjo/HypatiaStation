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

	var/atom/movable/screen/movable/action_button/action/button = null // This is created the first time that it's shown to a player.

	var/aim_cursor_icon = null // The owner's mouse cursor while they're aiming this, see get_aim_cursor().
	var/aim_cursor_state = null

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
	if(is_aiming())
		stop_aiming()
	var/mob/living/old_owner = owner
	owner = null
	LAZYREMOVE(old_owner.actions, src)
	old_owner.client?.screen.Remove(button)
	button?.moved = FALSE
	if(update_buttons)
		old_owner.update_action_buttons()

/*
 * trigger()
 *
 * Called when the button is clicked.
 * Overrides should call the parent first and stop if it returns FALSE.
 * This is always the case for anything which needs aiming, as use_on() is called for those once they've been aimed.
 */
/datum/action/proc/trigger()
	SHOULD_CALL_PARENT(TRUE)

	if(is_aiming()) // This can always be cancelled, even if it can't be used any more.
		to_chat(owner, SPAN_INFO("You decide not to use [name]."))
		stop_aiming()
		return FALSE
	if(!check_available())
		return FALSE
	if(needs_aiming())
		if(!prepare_to_aim() || !check_available()) // This can take a while, so something could have happened to them.
			return FALSE
		start_aiming()
		to_chat(owner, SPAN_INFO("Click on a target to use [name], or press the button again to cancel."))
		return FALSE
	return TRUE

// Returns TRUE if the owner can currently use this action, or tells them what the problem is if they can't.
/datum/action/proc/check_available()
	. = is_available()
	if(. || isnull(owner))
		return
	var/problem = null
	if(is_on_cooldown())
		problem = "[name] is still recharging."
	else if(owner.monkeyizing)
		problem = "You can't do that while you're transforming."
	else
		problem = get_problem()
	if(isnotnull(problem))
		to_chat(owner, SPAN_WARNING(problem))

/*
 * is_available()
 *
 * Returns TRUE if the owner can currently use this action, the button changes colour if they can't.
 */
/datum/action/proc/is_available()
	if(isnull(owner) || owner.monkeyizing || is_on_cooldown())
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
	if(isnull(button)) // Nobody has seen it yet.
		return
	button.name = get_button_name()
	button.icon = background_icon
	button.icon_state = background_icon_state
	button.set_picture(button_icon, button_icon_state, button_symbol)
	button.set_countdown(is_on_cooldown() ? ceil((cooldown_end - world.time) / (1 SECOND)) : null)
	button.color = available ? null : unavailable_colour

/*
 * Aiming
 *
 * Some actions are used on whatever the owner clicks next, instead of as soon as their button is pressed.
 * Only one of a mob's actions can be aimed at a time.
 */
/datum/action/proc/needs_aiming()
	return FALSE

// Called before the owner starts aiming, for anything which they have to choose first. Returns FALSE if they decide not to.
/datum/action/proc/prepare_to_aim()
	return TRUE

/datum/action/proc/is_aiming()
	return isnotnull(owner) && owner.aimed_action == src

/datum/action/proc/start_aiming()
	owner.aimed_action?.stop_aiming()
	owner.aimed_action = src
	owner.update_mouse_cursor()
	update_button()

/datum/action/proc/stop_aiming()
	owner.aimed_action = null
	owner.update_mouse_cursor()
	update_button()

// Returns the mouse cursor for aiming this, or null if it doesn't have its own.
// BYOND needs each cursor to be in a file of its own with the state "all", so they're made from the shared file when first used.
/datum/action/proc/get_aim_cursor()
	if(isnull(aim_cursor_state))
		return null
	var/static/list/cursors_by_type = list()
	if(isnull(cursors_by_type[type]))
		var/icon/cursor = new /icon()
		cursor.Insert(icon(aim_cursor_icon, aim_cursor_state), "all")
		cursors_by_type[type] = fcopy_rsc(cursor)
	return cursors_by_type[type]

// Called when the owner clicks on something while they're aiming this.
/datum/action/proc/aim_at(atom/clicked)
	if(!check_available()) // Something has happened to them since they pressed the button.
		stop_aiming()
		return
	var/atom/chosen = get_aimed_target(clicked)
	if(isnull(chosen))
		to_chat(owner, SPAN_WARNING("You can't use [name] on that."))
		return
	if(!check_aim(chosen))
		return
	stop_aiming()
	use_on(chosen)

// Returns what this should be used on when the owner clicks the provided thing, or null if it can't be.
/datum/action/proc/get_aimed_target(atom/clicked)
	return clicked

// Returns the reason why this can't be used on the provided target at the moment, or null if it can. The owner can still pick another one.
/datum/action/proc/get_aim_problem(atom/chosen)
	return null

// Returns TRUE if this can be used on the provided thing, or tells the owner what the problem is if it can't.
/datum/action/proc/check_aim(atom/chosen)
	if(GC_DESTROYED(chosen))
		return FALSE
	var/problem = get_aim_problem(chosen)
	if(isnull(problem))
		return TRUE
	to_chat(owner, SPAN_WARNING(problem))
	return FALSE

// Returns whichever of the provided mobs was clicked, or null if none of them were.
// Clicking on the same turf as somebody counts too, as they could be hard to click on.
/datum/action/proc/get_clicked_mob(atom/clicked, list/mob/living/possible_targets)
	RETURN_TYPE(/mob/living)

	if(clicked in possible_targets)
		return clicked
	var/turf/clicked_turf = GET_TURF(clicked)
	for_no_type_check(var/mob/living/possible_target, possible_targets)
		if(possible_target.loc == clicked_turf)
			return possible_target
	return null

/datum/action/proc/use_on(atom/chosen)
	return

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

// Deletes all of our actions of the provided type.
/mob/living/proc/remove_actions_by_type(action_type)
	for_no_type_check(var/datum/action/action, actions?.Copy())
		if(!istype(action, action_type))
			continue
		action.remove(FALSE)
		qdel(action)
	update_action_buttons()