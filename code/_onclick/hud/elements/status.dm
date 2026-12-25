/decl/hud_element/health
	screen_type = /atom/movable/screen/status/health
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/health/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.health_icon = screen

/decl/hud_element/health/human
	screen_type = /atom/movable/screen/status/health/human

/decl/hud_element/health/robot
	screen_type = /atom/movable/screen/status/health/robot

/decl/hud_element/stamina
	screen_type = /atom/movable/screen/status/stamina
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/stamina/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.stamina_icon = screen

/decl/hud_element/oxygen
	screen_type = /atom/movable/screen/status/oxygen
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/oxygen/alien
	screen_loc = UI_ALIEN_OXYGEN

// This and the fire warning don't do anything for cyborgs yet.
/decl/hud_element/oxygen/robot
	screen_loc = UI_BORG_OXYGEN
	updates = FALSE

/decl/hud_element/toxin
	screen_type = /atom/movable/screen/status/toxin
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/fire
	screen_type = /atom/movable/screen/status/fire
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/fire/robot
	updates = FALSE

/decl/hud_element/pressure
	screen_type = /atom/movable/screen/status/pressure
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/body_temperature
	screen_type = /atom/movable/screen/status/body_temperature
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/body_temperature/human
	screen_type = /atom/movable/screen/status/body_temperature/human

// This has never been shown.
/decl/hud_element/body_temperature/robot
	screen_type = /atom/movable/screen/status/body_temperature/robot
	uses_style = FALSE
	group = null

/decl/hud_element/nutrition
	screen_type = /atom/movable/screen/status/nutrition
	group = HUD_GROUP_PERMANENT
	updates = TRUE

// Machines have this instead of being hungry.
/decl/hud_element/charge
	screen_type = /atom/movable/screen/status/charge
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT
	updates = TRUE

/decl/hud_element/blob_health
	screen_type = /atom/movable/screen/status/blob_health
	group = HUD_GROUP_PERMANENT

/decl/hud_element/blob_health/setup(atom/movable/screen/screen, datum/hud/hud)
	var/datum/hud/blob/blob_hud = hud
	blob_hud.blob_health_display = screen

/decl/hud_element/blob_power
	screen_type = /atom/movable/screen/status/blob_power
	group = HUD_GROUP_PERMANENT

/decl/hud_element/blob_power/setup(atom/movable/screen/screen, datum/hud/hud)
	var/datum/hud/blob/blob_hud = hud
	blob_hud.blob_power_display = screen