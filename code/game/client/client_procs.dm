// BYOND seemingly calls Stat() each tick.
// Calling things each tick can get expensive real quick.
// So we slow this down a little.
// See https://www.byond.com/docs/ref/#/client/proc/Stat
/client/Stat()
	. = ..()
	if(isnotnull(holder))
		sleep(1)
	else
		sleep(5)
		stoplag()

/client/proc/set_zoom_mode(new_mode)
	if(new_mode == chosen_scaling_mode)
		return FALSE
	if(!(new_mode in scaling_modes))
		return FALSE

	chosen_scaling_mode = new_mode
	winset(src, "mapwindow.map", "zoom-mode=[new_mode]")
	return TRUE

// Changes what we're looking through, and optionally our perspective with it.
// Use this instead of setting eye directly, unless it's only being nudged for a moment such as when shaking the camera.
/client/proc/set_eye(atom/new_eye, new_perspective = null)
	if(isnotnull(new_perspective))
		perspective = new_perspective
	eye = new_eye

// Changes how much we can see at once, or resets it to the default if no size is provided.
// Use this instead of setting view directly.
/client/proc/set_view(new_view = world.view)
	view = new_view