/*
 * Information Buttons
 *
 * Every living mob has these, although they're in different places on each kind of screen.
 * They're above the black overlay because they can still be used while blind, unconscious or dead.
 */
/atom/movable/screen/info
	layer = HUD_ITEM_LAYER
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/info/Click(location, control, params)
	. = ..()
	if(!. || !isliving(usr))
		return FALSE

	use(usr)
	return TRUE

// Shows the provided mob whatever this button is for.
/atom/movable/screen/info/proc/use(mob/living/user)
	return

// Languages
/atom/movable/screen/info/languages
	name = "Check Known Languages"
	icon_state = "talk_wheel"
	screen_loc = UI_LANGUAGES

/atom/movable/screen/info/languages/use(mob/living/user)
	user.check_languages()

// Notes
/atom/movable/screen/info/notes
	name = "Notes"
	icon_state = "memories"
	screen_loc = UI_NOTES

/atom/movable/screen/info/notes/use(mob/living/user)
	user.mind?.show_memory(user)