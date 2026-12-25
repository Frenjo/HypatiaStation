/*
 * AI Buttons
 *
 * The commands that AIs use the most, which aren't in their tabs. Less important ones are still verbs, see ai_verbs.dm.
 */
/atom/movable/screen/ai
	icon = 'icons/hud/screen_ai.dmi'
	layer = HUD_ITEM_LAYER // The AI can still use these while its screen is black.
	mouse_over_pointer = MOUSE_HAND_POINTER

	var/needs_consciousness = TRUE
	var/needs_core = FALSE // Whether this doesn't work for the copies of malfunctioning AIs inside of APCs.

/atom/movable/screen/ai/Click(location, control, params)
	. = ..()
	if(!. || !isAI(usr))
		return FALSE

	var/mob/living/silicon/ai/ai = usr
	if(needs_consciousness && ai.stat != CONSCIOUS)
		return FALSE
	if(needs_core && isnotnull(ai.parent))
		to_chat(ai, SPAN_WARNING("You can't do this from inside of an APC."))
		return FALSE
	use(ai)
	return TRUE

// Does whatever this button is for. The AI is always usr as well, which some of these rely on.
/atom/movable/screen/ai/proc/use(mob/living/silicon/ai/ai)
	return

// Sensors
/atom/movable/screen/ai/sensors
	name = "Set Sensor Augmentation"
	icon_state = "ai_sensor"
	screen_loc = UI_AI_SENSORS

/atom/movable/screen/ai/sensors/use(mob/living/silicon/ai/ai)
	ai.set_sensor_augmentation()

// Camera light
/atom/movable/screen/ai/camera_light
	name = "Toggle Camera Light"
	icon_state = "camera_light"
	screen_loc = UI_AI_CAMERA_LIGHT
	needs_core = TRUE

/atom/movable/screen/ai/camera_light/use(mob/living/silicon/ai/ai)
	ai.toggle_camera_light()

// Track with camera
/atom/movable/screen/ai/track
	name = "Track With Camera"
	icon_state = "track"
	screen_loc = UI_AI_TRACK
	needs_core = TRUE

/atom/movable/screen/ai/track/use(mob/living/silicon/ai/ai)
	ai.choose_tracked_mob()

// Camera list
/atom/movable/screen/ai/camera_list
	name = "Show Camera List"
	icon_state = "camera"
	screen_loc = UI_AI_CAMERA_LIST
	needs_core = TRUE

/atom/movable/screen/ai/camera_list/use(mob/living/silicon/ai/ai)
	ai.choose_camera()

// Crew monitor
/atom/movable/screen/ai/crew_monitor
	name = "Show Crew Monitor"
	icon_state = "crew_monitor"
	screen_loc = UI_AI_CREW_MONITOR
	needs_core = TRUE

/atom/movable/screen/ai/crew_monitor/use(mob/living/silicon/ai/ai)
	ai.show_crew_monitor()

// Crew manifest
/atom/movable/screen/ai/manifest
	name = "Show Station Manifest"
	icon_state = "manifest"
	screen_loc = UI_AI_MANIFEST

/atom/movable/screen/ai/manifest/use(mob/living/silicon/ai/ai)
	ai.show_station_manifest()

// Alerts
/atom/movable/screen/ai/alerts
	name = "Show Alerts"
	icon_state = "alerts"
	screen_loc = UI_AI_ALERTS

/atom/movable/screen/ai/alerts/use(mob/living/silicon/ai/ai)
	ai.show_alerts()

// Core
/atom/movable/screen/ai/core
	name = "AI Core"
	icon_state = "ai_core"
	screen_loc = UI_AI_CORE
	needs_consciousness = FALSE

/atom/movable/screen/ai/core/use(mob/living/silicon/ai/ai)
	ai.view_core()

// Call shuttle
/atom/movable/screen/ai/call_shuttle
	name = "Call Emergency Shuttle"
	icon_state = "call_shuttle"
	screen_loc = UI_AI_CALL_SHUTTLE
	needs_core = TRUE

/atom/movable/screen/ai/call_shuttle/use(mob/living/silicon/ai/ai)
	ai.ai_call_shuttle()

// Announcement
/atom/movable/screen/ai/announcement
	name = "Announcement"
	icon_state = "announcement"
	screen_loc = UI_AI_ANNOUNCEMENT

/atom/movable/screen/ai/announcement/use(mob/living/silicon/ai/ai)
	ai.announcement()

// State laws
/atom/movable/screen/ai/state_laws
	name = "State Laws"
	icon_state = "state_laws"
	screen_loc = UI_AI_STATE_LAWS

/atom/movable/screen/ai/state_laws/use(mob/living/silicon/ai/ai)
	ai.state_laws_verb()

// Send PDA message
/atom/movable/screen/ai/pda_send
	name = "Send PDA Message"
	icon_state = "pda_send"
	screen_loc = UI_AI_PDA_SEND

/atom/movable/screen/ai/pda_send/use(mob/living/silicon/ai/ai)
	ai.aiPDA?.pick_message_target()

// PDA message log
/atom/movable/screen/ai/pda_log
	name = "Show PDA Message Log"
	icon_state = "pda_receive"
	screen_loc = UI_AI_PDA_LOG

/atom/movable/screen/ai/pda_log/use(mob/living/silicon/ai/ai)
	ai.aiPDA?.show_message_log()

// Languages
/atom/movable/screen/ai/languages
	name = "Check Known Languages"
	icon_state = "talk_wheel"
	screen_loc = UI_AI_LANGUAGES
	needs_consciousness = FALSE

/atom/movable/screen/ai/languages/use(mob/living/silicon/ai/ai)
	ai.check_languages()

// Notes
/atom/movable/screen/ai/notes
	name = "Notes"
	icon_state = "memories"
	screen_loc = UI_AI_NOTES
	needs_consciousness = FALSE

/atom/movable/screen/ai/notes/use(mob/living/silicon/ai/ai)
	ai.memory()