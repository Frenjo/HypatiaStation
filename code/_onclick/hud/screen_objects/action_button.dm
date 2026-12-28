#define ACTION_BUTTON_COLUMNS 10

/*
 * Action Buttons
 *
 * These are shown in rows at the top of the screen, see /datum/action.
 * Shift-clicking one which has been dragged elsewhere puts it back.
 */
/atom/movable/screen/movable/action_button
	icon = 'icons/hud/screen1_action.dmi'
	icon_state = "action_blank"

/atom/movable/screen/movable/action_button/Click(location, control, params)
	. = ..()
	if(!. || !isliving(usr))
		return FALSE
	if(params2list(params)["shift"])
		moved = FALSE
		var/mob/living/user = usr
		user.update_action_buttons()
		return FALSE
	return TRUE

// Shows the button to the provided client, in the provided position unless it's been dragged elsewhere.
// Returns the next free position.
/atom/movable/screen/movable/action_button/proc/show_to(client/viewer, position)
	viewer.screen |= src
	if(moved)
		return position
	var/column = position % ACTION_BUTTON_COLUMNS
	var/row = round(position / ACTION_BUTTON_COLUMNS)
	screen_loc = UI_ACTION_BUTTON(column, row)
	return position + 1

/*
 * The button for a single action.
 */
/atom/movable/screen/movable/action_button/action
	var/datum/action/action = null

	// The current picture, so that it's only redrawn when it changes.
	var/picture_icon = null
	var/picture_icon_state = null
	var/picture_symbol = null
	var/countdown = null // How many seconds are left until the action can be used again, if it's recharging.

/atom/movable/screen/movable/action_button/action/New(loc, datum/action/new_action)
	. = ..()
	action = new_action

/atom/movable/screen/movable/action_button/action/Destroy()
	action = null
	return ..()

/atom/movable/screen/movable/action_button/action/Click(location, control, params)
	. = ..()
	if(!. || usr != action?.owner)
		return FALSE

	action.trigger()
	action?.update_button() // Triggering the action could have deleted it.

/atom/movable/screen/movable/action_button/action/proc/set_picture(new_icon, new_icon_state, symbol)
	if(picture_icon == new_icon && picture_icon_state == new_icon_state && picture_symbol == symbol)
		return
	picture_icon = new_icon
	picture_icon_state = new_icon_state
	picture_symbol = symbol
	redraw()

/atom/movable/screen/movable/action_button/action/proc/set_countdown(new_countdown)
	if(countdown == new_countdown)
		return
	countdown = new_countdown
	redraw()

/atom/movable/screen/movable/action_button/action/proc/redraw()
	cut_overlays()
	if(isnotnull(picture_icon))
		add_overlay(image(picture_icon, icon_state = picture_icon_state))
	if(isnotnull(picture_symbol))
		add_overlay(image('icons/hud/screen1_action.dmi', icon_state = picture_symbol))
	if(isnotnull(countdown))
		var/image/text = new /image()
		text.appearance_flags = RESET_COLOR | RESET_ALPHA // The button changes colour while it's recharging.
		text.maptext = "<span style='text-align: center; vertical-align: middle; -dm-text-outline: 1px #000'>[countdown]</span>"
		add_overlay(text)

/*
 * The button which hides or shows all of the others.
 */
/atom/movable/screen/movable/action_button/toggle
	// Slightly wider than the button, so that the text never wraps.
	maptext_width = 48
	maptext_x = -8

/atom/movable/screen/movable/action_button/toggle/New()
	. = ..()
	update_label(TRUE)

/atom/movable/screen/movable/action_button/toggle/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/user = usr
	user.hud_used.action_buttons_shown = !user.hud_used.action_buttons_shown
	update_label(user.hud_used.action_buttons_shown)
	user.update_action_buttons()

/atom/movable/screen/movable/action_button/toggle/proc/update_label(buttons_shown)
	var/label = buttons_shown ? "Hide" : "Show"
	name = "[label] Buttons"
	// This has the same style as balloon alerts.
	maptext = "<span style='text-align: center; vertical-align: middle; -dm-text-outline: 1px #0005'>[label]</span>"

// Updates how each of the mob's action buttons looks, without moving any of them.
// This is called from Life() as things like being stunned don't update them.
/mob/living/proc/refresh_action_buttons()
	if(isnull(client))
		return
	for_no_type_check(var/datum/action/action, actions)
		action.update_button()

/*
 * update_action_buttons()
 *
 * Shows, hides and arranges all of the mob's action buttons, with the screentip below them.
 * Called when an action is added or removed, or when the HUD is changed.
 */
/mob/living/proc/update_action_buttons()
	if(isnull(client) || isnull(hud_used?.action_toggle))
		return

	var/show_buttons = hud_used.hud_shown && hud_used.action_buttons_shown
	var/position = 0
	for_no_type_check(var/datum/action/action, actions)
		if(show_buttons)
			if(isnull(action.button))
				action.button = new /atom/movable/screen/movable/action_button/action(null, action)
			action.update_button()
			position = action.button.show_to(client, position)
		else
			client.screen.Remove(action.button)

	if(hud_used.hud_shown && length(actions))
		position = hud_used.action_toggle.show_to(client, position)
	else
		client.screen.Remove(hud_used.action_toggle)

	hud_used.screentip_text?.screen_loc = UI_SCREENTIP(ceil(position / ACTION_BUTTON_COLUMNS))

#undef ACTION_BUTTON_COLUMNS