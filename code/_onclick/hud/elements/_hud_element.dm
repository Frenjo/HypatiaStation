/*
 * HUD Elements
 *
 * Each of these is one part of a HUD, such as a button or a warning.
 * A HUD is made up of the ones listed in its /decl/hud_data.
 */
/decl/hud_element
	var/screen_type		// The typepath of the screen object this creates.
	var/screen_loc		// If set, overrides where the screen object is drawn.

	var/uses_style = TRUE			// Whether the screen object uses the HUD's icon instead of its own.
	var/uses_colours = FALSE		// Whether the screen object uses the player's chosen UI colour and transparency.

	var/updates = FALSE				// Whether the screen object's update_status() is called with the owner's Life().

	var/group = HUD_GROUP_MAIN		// Which group this belongs to, if null then it's created but never shown.

// Creates this element's screen object for a HUD.
/decl/hud_element/proc/create(datum/hud/hud)
	RETURN_TYPE(/atom/movable/screen)

	var/atom/movable/screen/screen = new screen_type()
	if(uses_style)
		screen.icon = hud.ui_style
	if(uses_colours)
		screen.color = hud.ui_colour
		screen.alpha = hud.ui_alpha
	if(isnotnull(screen_loc))
		screen.screen_loc = screen_loc
	setup(screen, hud)
	return screen

// Does anything else the screen object needs, such as storing it where other code expects to find it.
/decl/hud_element/proc/setup(atom/movable/screen/screen, datum/hud/hud)
	return