/decl/hud_element/blind
	screen_type = /atom/movable/screen/fullscreen/blind
	updates = TRUE
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/blind/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.blind = screen

/decl/hud_element/blind/click_through
	screen_type = /atom/movable/screen/fullscreen/blind/click_through

// This is updated along with the AI's power instead.
/decl/hud_element/blind/ai
	screen_type = /atom/movable/screen/fullscreen/blind/ai
	updates = FALSE

// Brains have never been shown theirs.
/decl/hud_element/blind/brain
	group = null

/decl/hud_element/damage_overlay
	screen_type = /atom/movable/screen/fullscreen/damage_overlay
	updates = TRUE
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/flash
	screen_type = /atom/movable/screen/fullscreen/flash
	group = HUD_GROUP_PERMANENT

/decl/hud_element/flash/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.flash = screen

/decl/hud_element/flash/click_through
	screen_type = /atom/movable/screen/fullscreen/flash/click_through

/decl/hud_element/flash/ai
	screen_type = /atom/movable/screen/fullscreen/flash/ai
	uses_style = FALSE

// This has never been shown either.
/decl/hud_element/pain
	screen_type = /atom/movable/screen/fullscreen/pain
	uses_style = FALSE
	group = null

/decl/hud_element/pain/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.pain = screen