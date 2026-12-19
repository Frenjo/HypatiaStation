/decl/hud_element/blind
	screen_type = /atom/movable/screen/fullscreen/blind
	updates = TRUE
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/blind/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.owner.blind = screen

/decl/hud_element/blind/click_through
	screen_type = /atom/movable/screen/fullscreen/blind/click_through

// Brains have never been shown theirs.
/decl/hud_element/blind/brain
	group = null

/decl/hud_element/damage_overlay
	screen_type = /atom/movable/screen/fullscreen/damage_overlay
	updates = TRUE
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/damage_overlay/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.owner.damageoverlay = screen

/decl/hud_element/flash
	screen_type = /atom/movable/screen/fullscreen/flash
	group = HUD_GROUP_PERMANENT

/decl/hud_element/flash/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.owner.flash = screen

/decl/hud_element/flash/click_through
	screen_type = /atom/movable/screen/fullscreen/flash/click_through

// This has never been shown either.
/decl/hud_element/pain
	screen_type = /atom/movable/screen/fullscreen/pain
	uses_style = FALSE
	group = null

/decl/hud_element/pain/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.owner.pain = screen