/datum/hud/ghost

/datum/hud/brain
	layout = /decl/hud_data/brain

/decl/hud_data/brain
	elements = list(
		/decl/hud_element/blind/brain
	)

/datum/hud/ai
	layout = /decl/hud_data/ai

/decl/hud_data/ai
	elements = list(
		/decl/hud_element/blind/ai,
		/decl/hud_element/flash/ai
	)

/datum/hud/blob
	layout = /decl/hud_data/blob

	// Blob health and power display objects.
	var/atom/movable/screen/blob_health_display
	var/atom/movable/screen/blob_power_display

/decl/hud_data/blob
	elements = list(
		/decl/hud_element/blob_health,
		/decl/hud_element/blob_power
	)