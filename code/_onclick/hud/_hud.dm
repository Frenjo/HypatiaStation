/*
 * The hud datum.
 *
 * Used to show and hide huds for all the different mob types,
 * including inventories and item quick actions.
 */
/datum/hud
	var/mob/owner = null

	var/hud_shown = TRUE			// Used for the HUD toggle (F12).
	var/inventory_shown = TRUE		// Used for the inventory toggle.
	var/show_intent_icons = 0

	/*
	 * Intents
	 */
	var/atom/movable/screen/move_intent/move_intent
	var/atom/movable/screen/action_intent

	/*
	 * Hands
	 */
	var/atom/movable/screen/r_hand_hud_object
	var/atom/movable/screen/l_hand_hud_object

	/*
	 * Screentips
	 */
	// UI for screentips that appear when you mouse over things.
	var/atom/movable/screen/screentip/screentip_text

	// Buttons.
	var/atom/movable/screen/internals/internals_icon
	var/atom/movable/screen/action/throw_icon/throw_icon
	var/atom/movable/screen/action/pull/pull_icon
	var/atom/movable/screen/zone_sel/zone_sel

	// Guns.
	var/atom/movable/screen/gun/item/item_use_icon
	var/atom/movable/screen/gun/move/gun_move_icon
	var/atom/movable/screen/gun/run/gun_run_icon
	var/atom/movable/screen/gun/mode/gun_setting_icon

	// Status.
	var/atom/movable/screen/status/health/health_icon
	var/atom/movable/screen/status/stamina/stamina_icon

	// Fullscreen.
	var/atom/movable/screen/fullscreen/blind/blind
	var/atom/movable/screen/fullscreen/flash/flash
	var/atom/movable/screen/fullscreen/pain/pain

	// The button that hides or shows the action buttons.
	var/action_buttons_shown = TRUE
	var/atom/movable/screen/movable/action_button/toggle/action_toggle

	var/atom/movable/screen/lingchemdisplay

	// The typepath of the /decl/hud_data this is laid out by, or null if it has no elements of its own.
	var/layout

	// The player's style, after the layout has had its say.
	var/ui_style
	var/ui_colour
	var/ui_alpha = 255

	// The typepaths of the inventory slots that were drawn, as listed in the layout.
	var/list/slots

	var/list/adding
	var/list/other
	var/list/atom/movable/screen/permanent // These aren't hidden by F12, unless it asks for them by name.
	var/list/atom/movable/screen/hotkey_buttons // These can be disabled for hotkey users.

	var/list/atom/movable/screen/updating // These are updated every time the owner's Life() is called.

/datum/hud/New(mob/target)
	if(!ismob(target))
		return
	if(isnull(target.client))
		return

	. = ..()
	owner = target
	screentip_text = new /atom/movable/screen/screentip(src)
	action_toggle = new /atom/movable/screen/movable/action_button/toggle()
	adding = list(screentip_text)
	other = list()
	permanent = list()
	hotkey_buttons = list()
	updating = list()
	setup(ui_style2icon(owner.client.prefs.UI_style), owner.client.prefs.UI_style_color, owner.client.prefs.UI_style_alpha)
	update_inventory()

/datum/hud/Destroy()
	owner = null
	QDEL_NULL(screentip_text)
	QDEL_NULL(action_toggle)
	return ..()

/*
 * Returns the /decl/hud_data this is laid out by, or null if it has none.
 */
/datum/hud/proc/get_layout()
	RETURN_TYPE(/decl/hud_data)

	return isnotnull(layout) ? GET_DECL_INSTANCE(layout) : null

/*
 * Creates everything in the layout and shows it to the owner.
 */
/datum/hud/proc/setup(ui_style, ui_colour, ui_alpha)
	var/decl/hud_data/hud_data = get_layout()
	if(isnotnull(hud_data))
		src.ui_style = hud_data.icon || ui_style
		if(hud_data.uses_player_colours)
			src.ui_colour = ui_colour
			src.ui_alpha = ui_alpha

		slots = hud_data.slots
		add_elements(slots)
		add_elements(hud_data.elements)

	owner.client.screen.Cut()
	owner.client.screen.Add(adding + other + permanent + hotkey_buttons)

/*
 * Creates everything in a list of /decl/hud_element typepaths.
 */
/datum/hud/proc/add_elements(list/element_types)
	for(var/element_type in element_types)
		var/decl/hud_element/element = GET_DECL_INSTANCE(element_type)
		var/atom/movable/screen/screen = element.create(src)
		add_to_group(screen, element.group)
		if(element.updates)
			updating.Add(screen)

/datum/hud/proc/add_to_group(atom/movable/screen/screen, group)
	switch(group)
		if(HUD_GROUP_MAIN)
			adding.Add(screen)
		if(HUD_GROUP_HOTKEY)
			hotkey_buttons.Add(screen)
		if(HUD_GROUP_INVENTORY)
			other.Add(screen)
		if(HUD_GROUP_PERMANENT)
			permanent.Add(screen)

/*
 * Updates everything that shows how the owner is doing, such as their health and any warnings.
 */
/datum/hud/proc/update_elements()
	for_no_type_check(var/atom/movable/screen/screen, updating)
		if(owner.stat != DEAD || screen.updates_when_dead)
			screen.update_status(owner)

/*
 * Places the owner's worn items over their slots, or hides them if those slots are hidden.
 */
/datum/hud/proc/update_inventory()
	place_items(slots)

/datum/hud/proc/place_items(list/slots)
	for(var/slot_type in slots)
		var/decl/hud_element/slot/slot = GET_DECL_INSTANCE(slot_type)
		var/obj/item/worn = owner?.get_item_by_slot(slot.slot_id)
		if(isnull(worn))
			continue
		if(hud_shown && (inventory_shown || slot.group != HUD_GROUP_INVENTORY))
			worn.screen_loc = slot.screen_loc
		else
			worn.screen_loc = null

//Triggered when F12 is pressed (Unless someone changed something in the DMF)
/mob/verb/button_pressed_F12(full = FALSE as null)
	set name = "F12"
	set hidden = TRUE
	SHOULD_CALL_PARENT(FALSE)

	if(hud_used)
		to_chat(usr, SPAN_WARNING("Inventory hiding is currently only supported for human mobs, sorry."))
	else
		to_chat(usr, SPAN_WARNING("This mob type does not use a HUD."))