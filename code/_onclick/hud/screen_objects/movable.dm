/*
 * Movable Screen Objects
 *
 * These can be dragged around the screen.
 */
/atom/movable/screen/movable
	mouse_over_pointer = MOUSE_HAND_POINTER

	var/moved = FALSE // TRUE if this has been dragged away from where it was placed.

/atom/movable/screen/movable/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	SHOULD_CALL_PARENT(FALSE)

	if(over == src) // This was probably just a clumsy click.
		return

	// This is in the format "x:pixel_x,y:pixel_y".
	var/list/coordinates = splittext(params2list(params)["screen-loc"], ",")
	if(length(coordinates) != 2)
		return
	var/list/x_position = splittext(coordinates[1], ":")
	var/list/y_position = splittext(coordinates[2], ":")
	if(length(x_position) != 2 || length(y_position) != 2)
		return

	// Centres the object on the mouse.
	var/offset = world.icon_size / 2
	screen_loc = "[x_position[1]]:[text2num(x_position[2]) - offset],[y_position[1]]:[text2num(y_position[2]) - offset]"
	moved = TRUE