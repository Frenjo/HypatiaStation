/*
	Screen objects
	Todo: improve/re-implement

	Screen objects are only used for the hud and should not appear anywhere "in-game".
	They are used with the client/screen list and the screen_loc var.
	For more information, see the byond documentation on the screen_loc and screen vars.
*/
/atom/movable/screen
	icon = 'icons/hud/screen1.dmi'
	plane = HUD_PLANE
	layer = HUD_BASE_LAYER

	var/obj/master = null // A reference to the object in the slot. Grabs or items, generally.

	var/updates_when_dead = FALSE // Whether update_status() is still called once the owner is dead.

/atom/movable/screen/Destroy()
	master = null
	return ..()

/atom/movable/screen/Click(location, control, params)
	if(isnull(usr))
		return FALSE
	return TRUE

// AIs move their view to whatever they double click, but these aren't anywhere.
/atom/movable/screen/move_camera_by_click()
	return

// Updates this to show how the owner of the HUD is doing.
/atom/movable/screen/proc/update_status(mob/living/owner)
	return

// Internals
/atom/movable/screen/internals
	name = "internals"
	icon_state = "internal0"
	screen_loc = UI_INTERNAL
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/internals/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	if(!isliving(usr))
		return FALSE

	var/mob/living/L = usr
	L.ui_toggle_internals()
	return TRUE

// Equip
/atom/movable/screen/equip
	name = "equip"
	icon_state = "act_equip"
	screen_loc = UI_EQUIP
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/equip/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	if(!ishuman(usr))
		return FALSE
	if(ismecha(usr.loc)) // stops inventory actions in a mech
		return FALSE

	var/mob/living/carbon/human/H = usr
	H.quick_equip()
	return TRUE

// Swap Hands
/atom/movable/screen/swap_hands
	name = "swap hands"
	dir = SOUTH
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/swap_hands/right
	icon_state = "hand1"
	screen_loc = UI_SWAPHAND1

/atom/movable/screen/swap_hands/left
	icon_state = "hand2"
	screen_loc = UI_SWAPHAND2

/atom/movable/screen/swap_hands/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	if(!iscarbon(usr))
		return FALSE
	var/mob/living/carbon/user = usr
	if(world.time <= user.next_move)
		return FALSE
	if(user.stat || user.is_stopped())
		return FALSE
	if(ismecha(user.loc)) // stops inventory actions in a mech
		return FALSE

	user.swap_hand()
	return TRUE