// For everything that's alive but doesn't have a HUD of its own, such as animals.
/datum/hud/basic
	layout = /decl/hud_data/basic

/datum/hud/basic/get_layout()
	var/mob/living/living_owner = owner
	return living_owner.can_rest ? GET_DECL_INSTANCE(/decl/hud_data/basic/can_rest) : ..()

/decl/hud_data/basic
	elements = list(
		/decl/hud_element/languages/corner,
		/decl/hud_element/notes/corner
	)

/decl/hud_data/basic/can_rest
	elements = list(
		/decl/hud_element/languages/corner,
		/decl/hud_element/notes/corner,
		/decl/hud_element/rest/corner
	)

/datum/hud/brain
	layout = /decl/hud_data/brain

/decl/hud_data/brain
	elements = list(
		/decl/hud_element/blind/brain,
		/decl/hud_element/languages/corner,
		/decl/hud_element/notes/corner
	)

/datum/hud/blob
	layout = /decl/hud_data/blob

	// Blob health and power display objects.
	var/atom/movable/screen/blob_health_display
	var/atom/movable/screen/blob_power_display

/decl/hud_data/blob
	elements = list(
		/decl/hud_element/blob_health,
		/decl/hud_element/blob_power,
		/decl/hud_element/languages/corner,
		/decl/hud_element/notes/corner
	)