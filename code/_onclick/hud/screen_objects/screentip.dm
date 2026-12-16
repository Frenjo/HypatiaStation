/atom/movable/screen/screentip
	icon = null
	icon_state = null
	mouse_opacity = FALSE
	maptext_height = 32 // The text is at the very top of this.

/atom/movable/screen/screentip/New()
	. = ..()
	screen_loc = UI_SCREENTIP(0)
	// If world.view ever changes, this needs to change with it.
	maptext_width = 15 * world.icon_size