/*
 * Status Effect Icons
 *
 * These show which status effects somebody has, see /datum/status_effect.
 * Each one is an empty slot in the HUD's own style with a picture inside, clicking it says what it means.
 */
/atom/movable/screen/status_effect
	icon_state = "template"
	layer = HUD_ITEM_LAYER // Above the overlay that covers the screen when blinded.
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/status_effect/New(loc, datum/status_effect/effect)
	. = ..()
	name = effect.alert_name
	desc = effect.alert_desc
	var/image/picture = image(effect.alert_icon, icon_state = effect.alert_icon_state)
	picture.appearance_flags = RESET_COLOR | RESET_ALPHA
	add_overlay(picture)

/atom/movable/screen/status_effect/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	to_chat(usr, SPAN_INFO("<b>[name]:</b> [desc]"))

// Shows this to the provided client, slot is how many others come before it.
// These fill the block's rows from right to left, and any more than that go down new columns on its left.
/atom/movable/screen/status_effect/proc/show_to(client/viewer, slot)
	var/datum/hud/hud = viewer.mob.hud_used
	icon = hud.ui_style
	color = hud.ui_colour
	alpha = hud.ui_alpha
	if(slot < STATUS_EFFECT_COLUMNS * STATUS_EFFECT_ROWS)
		screen_loc = UI_STATUS_EFFECT(slot % STATUS_EFFECT_COLUMNS, floor(slot / STATUS_EFFECT_COLUMNS))
	else
		screen_loc = UI_STATUS_EFFECT(floor(slot / STATUS_EFFECT_ROWS), slot % STATUS_EFFECT_ROWS)
	viewer.screen |= src

// Shows and arranges the icons for each of our status effects.
// Called when one starts or stops, or when our HUD is created.
/mob/proc/update_status_alerts()
	if(isnull(client) || isnull(hud_used))
		return

	var/slot = 0
	for(var/effect_type in status_effects)
		var/datum/status_effect/effect = status_effects[effect_type]
		if(!effect.should_show_alert())
			effect.hide_alert()
			continue
		if(isnull(effect.alert))
			effect.alert = new /atom/movable/screen/status_effect(null, effect)
		effect.alert.show_to(client, slot)
		slot++