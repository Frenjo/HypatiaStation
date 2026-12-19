/*
 * HUD Data
 *
 * The layout of a HUD: which elements it's made of and where the inventory slots go.
 */
/decl/hud_data
	var/icon							// If set, overrides ui_style.
	var/uses_player_colours = FALSE		// Whether the player's chosen UI colour and transparency are used.

	var/list/elements	// A list of typepaths of the /decl/hud_elements to draw.

	// Contains information on the position and tag for all inventory slots
	// to be drawn for the mob. This is fairly delicate, try to avoid messing with it
	// unless you know exactly what it does.
	var/list/gear