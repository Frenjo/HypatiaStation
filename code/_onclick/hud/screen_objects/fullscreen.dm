/*
 * Fullscreen Overlays
 */
/atom/movable/screen/fullscreen
	icon = 'icons/hud/screen1_full.dmi'
	screen_loc = "WEST,SOUTH"

// Covers the screen when blinded.
/atom/movable/screen/fullscreen/blind
	name = " "
	icon_state = "blackimageoverlay"
	invisibility = INVISIBILITY_MAXIMUM // Changed blind.layer to blind.invisibility to become compatible with not-2014 BYOND. -Frenjo

/atom/movable/screen/fullscreen/blind/click_through
	mouse_opacity = FALSE

/atom/movable/screen/fullscreen/damage_overlay
	name = "dmg"
	icon_state = "oxydamageoverlay0"
	mouse_opacity = FALSE
	layer = 18.1 // The black screen overlay sets layer to 18 to display it, this one has to be just on top.

/atom/movable/screen/fullscreen/flash
	name = "flash"
	icon_state = "blank"
	screen_loc = "WEST,SOUTH to EAST,NORTH"
	plane = FULLSCREEN_PLANE

/atom/movable/screen/fullscreen/flash/click_through
	mouse_opacity = FALSE

/atom/movable/screen/fullscreen/pain
	icon = 'icons/hud/screen1.dmi'
	screen_loc = null