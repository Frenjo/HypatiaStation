/decl/hud_element/drop
	screen_type = /atom/movable/screen/action/drop
	uses_colours = TRUE
	group = HUD_GROUP_HOTKEY

/decl/hud_element/resist
	screen_type = /atom/movable/screen/action/resist
	uses_colours = TRUE
	group = HUD_GROUP_HOTKEY

/decl/hud_element/throw_icon
	screen_type = /atom/movable/screen/action/throw_icon
	uses_colours = TRUE
	group = HUD_GROUP_HOTKEY

/decl/hud_element/throw_icon/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.throw_icon = screen

/decl/hud_element/pull
	screen_type = /atom/movable/screen/action/pull
	group = HUD_GROUP_HOTKEY

/decl/hud_element/pull/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.pull_icon = screen

/decl/hud_element/pull/robot
	screen_loc = UI_BORG_PULL

/decl/hud_element/internals
	screen_type = /atom/movable/screen/internals
	group = HUD_GROUP_PERMANENT

/decl/hud_element/internals/setup(atom/movable/screen/screen, datum/hud/hud)
	if(isnotnull(astype(hud.owner, /mob/living)?.internal)) // They may already be running on internals.
		screen.icon_state = "internal1"
	hud.internals_icon = screen

/decl/hud_element/zone_sel
	screen_type = /atom/movable/screen/zone_sel
	uses_colours = TRUE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/zone_sel/setup(atom/movable/screen/screen, datum/hud/hud)
	var/atom/movable/screen/zone_sel/zone_sel = screen
	zone_sel.update_icon()
	hud.zone_sel = zone_sel

/decl/hud_element/zone_sel/larva
	uses_style = FALSE

// These aren't in the hotkey group because there aren't any hotkeys for them.
/decl/hud_element/rest
	screen_type = /atom/movable/screen/action/rest
	uses_colours = TRUE
	updates = TRUE

/decl/hud_element/rest/setup(atom/movable/screen/screen, datum/hud/hud)
	screen.update_status(hud.owner)

/decl/hud_element/rest/corner
	screen_loc = UI_CORNER_REST

/decl/hud_element/sleep
	screen_type = /atom/movable/screen/action/sleep
	uses_colours = TRUE