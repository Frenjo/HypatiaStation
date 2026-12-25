/datum/hud/ai
	layout = /decl/hud_data/ai

/decl/hud_data/ai
	icon = 'icons/hud/screen_ai.dmi'

	elements = list(
		/decl/hud_element/blind/ai,
		/decl/hud_element/flash/ai,
		/decl/hud_element/ai_sensors,
		/decl/hud_element/ai_camera_light,
		/decl/hud_element/ai_track,
		/decl/hud_element/ai_camera_list,
		/decl/hud_element/ai_crew_monitor,
		/decl/hud_element/ai_manifest,
		/decl/hud_element/ai_alerts,
		/decl/hud_element/ai_core,
		/decl/hud_element/ai_call_shuttle,
		/decl/hud_element/ai_announcement,
		/decl/hud_element/ai_state_laws,
		/decl/hud_element/ai_pda_send,
		/decl/hud_element/ai_pda_log,
		/decl/hud_element/languages/ai,
		/decl/hud_element/notes/ai
	)

// AIs don't have an inventory, so this only hides their buttons.
/mob/living/silicon/ai/button_pressed_F12(full = FALSE as null)
	set name = "F12"
	set hidden = TRUE

	if(isnull(client) || isnull(hud_used))
		return

	hud_used.hud_shown = !hud_used.hud_shown
	if(hud_used.hud_shown)
		client.screen |= hud_used.adding
	else
		client.screen.Remove(hud_used.adding)
	update_action_buttons()