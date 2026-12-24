/*
 * HUD Data
 *
 * The layout of a HUD: which elements it's made of and where the inventory slots go.
 */
/decl/hud_data
	var/icon							// If set, overrides ui_style.
	var/uses_player_colours = FALSE		// Whether the player's chosen UI colour and transparency are used.

	var/list/elements	// A list of typepaths of the /decl/hud_elements to draw.

	var/list/slots		// A list of typepaths of the /decl/hud_element/slots to draw, for everything that can be worn.