/datum/hud/human
	var/hotkey_ui_hidden = FALSE	// This is to hide the buttons that can be used via hotkeys. (hotkey_buttons list of buttons)
	var/inventory_shown = TRUE // The inventory.

// The layout comes from the species.
/datum/hud/human/get_layout()
	var/mob/living/carbon/human/H = owner
	return GET_DECL_INSTANCE(H.species.hud_type)

/decl/hud_data/human
	uses_player_colours = TRUE

	elements = list(
		/decl/hud_element/action_intent,
		/decl/hud_element/intent_button/help,
		/decl/hud_element/intent_button/disarm,
		/decl/hud_element/intent_button/grab,
		/decl/hud_element/intent_button/harm,
		/decl/hud_element/move_intent,
		/decl/hud_element/drop,
		/decl/hud_element/equip,
		/decl/hud_element/right_hand,
		/decl/hud_element/left_hand,
		/decl/hud_element/swap_hands/right,
		/decl/hud_element/swap_hands/left,
		/decl/hud_element/resist,
		/decl/hud_element/throw_icon,
		/decl/hud_element/pull,
		/decl/hud_element/internals,
		/decl/hud_element/oxygen,
		/decl/hud_element/toxin,
		/decl/hud_element/fire,
		/decl/hud_element/health,
		/decl/hud_element/pressure,
		/decl/hud_element/body_temperature,
		/decl/hud_element/nutrition,
		/decl/hud_element/blind/click_through,
		/decl/hud_element/damage_overlay,
		/decl/hud_element/flash/click_through,
		/decl/hud_element/pain,
		/decl/hud_element/zone_sel,
		/decl/hud_element/gun_mode
	)

	gear = list(
		"i_clothing" =		list("loc" = UI_ICLOTHING,	"slot" = SLOT_ID_WEAR_UNIFORM,	"state" = "center",		"toggle" = TRUE,	"dir" = SOUTH),
		"o_clothing" =		list("loc" = UI_OCLOTHING,	"slot" = SLOT_ID_WEAR_SUIT,		"state" = "equip",		"toggle" = TRUE,	"dir" = SOUTH),
		"mask" =			list("loc" = UI_MASK,		"slot" = SLOT_ID_WEAR_MASK,		"state" = "equip",		"toggle" = TRUE,	"dir" = NORTH),
		"gloves" =			list("loc" = UI_GLOVES,		"slot" = SLOT_ID_GLOVES,		"state" = "gloves",		"toggle" = TRUE),
		"eyes" =			list("loc" = UI_GLASSES,	"slot" = SLOT_ID_GLASSES,		"state" = "glasses",	"toggle" = TRUE),
		"l_ear" =			list("loc" = UI_L_EAR,		"slot" = SLOT_ID_L_EAR,			"state" = "ears",		"toggle" = TRUE),
		"r_ear" =			list("loc" = UI_R_EAR,		"slot" = SLOT_ID_R_EAR,			"state" = "ears",		"toggle" = TRUE),
		"head" =			list("loc" = UI_HEAD,		"slot" = SLOT_ID_HEAD,			"state" = "hair",		"toggle" = TRUE),
		"shoes" =			list("loc" = UI_SHOES,		"slot" = SLOT_ID_SHOES,			"state" = "shoes",		"toggle" = TRUE),
		"suit storage" =	list("loc" = UI_SSTORE1,	"slot" = SLOT_ID_SUIT_STORE,	"state" = "belt",		"toggle" = TRUE,	"dir" = WEST),
		"back" =			list("loc" = UI_BACK,		"slot" = SLOT_ID_BACK,			"state" = "back",		"dir" = NORTH),
		"id" =				list("loc" = UI_ID_STORE,	"slot" = SLOT_ID_ID_STORE,		"state" = "id",			"dir" = NORTH),
		"storage1" =		list("loc" = UI_STORAGE1,	"slot" = SLOT_ID_L_POCKET,		"state" = "pocket"),
		"storage2" =		list("loc" = UI_STORAGE2,	"slot" = SLOT_ID_R_POCKET,		"state" = "pocket"),
		"belt" =			list("loc" = UI_BELT, 		"slot" = SLOT_ID_BELT,			"state" = "belt")
	)

#define SET_SCREEN_LOC(VAR, LOC) \
if(isnotnull(VAR)) \
	VAR.screen_loc = LOC
#define UNSET_SCREEN_LOC(VAR) \
if(isnotnull(VAR)) \
	VAR.screen_loc = null
/datum/hud/human/hidden_inventory_update()
	. = ..()
	if(!.)
		return

	var/mob/living/carbon/human/H = owner
	if(inventory_shown && hud_shown)
		SET_SCREEN_LOC(H.wear_mask, UI_MASK)
		// Head
		SET_SCREEN_LOC(H.head, UI_HEAD)
		SET_SCREEN_LOC(H.glasses, UI_GLASSES)
		SET_SCREEN_LOC(H.l_ear, UI_L_EAR)
		SET_SCREEN_LOC(H.r_ear, UI_R_EAR)
		// Uniform
		SET_SCREEN_LOC(H.wear_uniform, UI_ICLOTHING)
		// Suit
		SET_SCREEN_LOC(H.wear_suit, UI_OCLOTHING)
		SET_SCREEN_LOC(H.suit_store, UI_SSTORE1)
		// Other
		SET_SCREEN_LOC(H.gloves, UI_GLOVES)
		SET_SCREEN_LOC(H.shoes, UI_SHOES)
	else
		UNSET_SCREEN_LOC(H.wear_mask)
		// Head
		UNSET_SCREEN_LOC(H.head)
		UNSET_SCREEN_LOC(H.glasses)
		UNSET_SCREEN_LOC(H.l_ear)
		UNSET_SCREEN_LOC(H.r_ear)
		// Uniform
		UNSET_SCREEN_LOC(H.wear_uniform)
		// Suit
		UNSET_SCREEN_LOC(H.wear_suit)
		UNSET_SCREEN_LOC(H.suit_store)
		// Other
		UNSET_SCREEN_LOC(H.gloves)
		UNSET_SCREEN_LOC(H.shoes)

/datum/hud/human/persistent_inventory_update()
	. = ..()
	if(!.)
		return

	var/mob/living/carbon/human/H = owner
	if(hud_shown)
		SET_SCREEN_LOC(H.back, UI_BACK)
		// Uniform
		SET_SCREEN_LOC(H.id_store, UI_ID_STORE)
		SET_SCREEN_LOC(H.l_pocket, UI_STORAGE1)
		SET_SCREEN_LOC(H.r_pocket, UI_STORAGE2)
		// Other
		SET_SCREEN_LOC(H.belt, UI_BELT)
	else
		UNSET_SCREEN_LOC(H.back)
		// Uniform
		UNSET_SCREEN_LOC(H.id_store)
		UNSET_SCREEN_LOC(H.l_pocket)
		UNSET_SCREEN_LOC(H.r_pocket)
		// Other
		UNSET_SCREEN_LOC(H.belt)
#undef UNSET_SCREEN_LOC
#undef SET_SCREEN_LOC

/mob/living/carbon/human/verb/toggle_hotkey_verbs()
	set category = PANEL_PREFERENCES
	set name = "Toggle Hotkey Buttons"
	set desc = "This disables or enables the user interface buttons which can be used with hotkeys."

	var/datum/hud/human/human_hud = hud_used
	if(human_hud.hotkey_ui_hidden)
		client.screen.Add(human_hud.hotkey_buttons)
	else
		client.screen.Remove(human_hud.hotkey_buttons)
	human_hud.hotkey_ui_hidden = !human_hud.hotkey_ui_hidden

/mob/living/carbon/human/button_pressed_F12(full = FALSE as null)
	set name = "F12"
	set hidden = TRUE

	if(isnull(client))
		return
	if(client.view != world.view)
		return
	if(isnull(hud_used))
		return
	var/datum/hud/human/human_hud = hud_used

	human_hud.hud_shown = !human_hud.hud_shown
	if(!human_hud.hud_shown)
		if(isnotnull(human_hud.adding))
			client.screen.Remove(human_hud.adding)
		if(isnotnull(human_hud.other))
			client.screen.Remove(human_hud.other)
		if(isnotnull(human_hud.hotkey_buttons))
			client.screen.Remove(human_hud.hotkey_buttons)

		//Due to some poor coding some things need special treatment:
		//These ones are a part of 'adding', 'other' or 'hotkey_buttons' but we want them to stay
		if(!full)
			client.screen.Add(human_hud.l_hand_hud_object)	//we want the hands to be visible
			client.screen.Add(human_hud.r_hand_hud_object)	//we want the hands to be visible
			client.screen.Add(human_hud.action_intent)		//we want the intent swticher visible
			human_hud.action_intent.screen_loc = UI_ACTI_ALT	//move this to the alternative position, where zone_select usually is.
		else
			client.screen.Remove(healths)
			client.screen.Remove(internals)
			client.screen.Remove(gun_setting_icon)

		//These ones are not a part of 'adding', 'other' or 'hotkey_buttons' but we want them gone.
		client.screen.Remove(zone_sel)	//zone_sel is a mob variable for some reason.

	else
		if(isnotnull(human_hud.adding))
			client.screen.Add(human_hud.adding)
		if(isnotnull(human_hud.other) && human_hud.inventory_shown)
			client.screen.Add(human_hud.other)
		if(isnotnull(human_hud.hotkey_buttons) && !human_hud.hotkey_ui_hidden)
			client.screen.Add(human_hud.hotkey_buttons)
		if(isnotnull(healths))
			client.screen |= healths
		if(isnotnull(internals))
			client.screen |= internals
		if(isnotnull(gun_setting_icon))
			client.screen |= gun_setting_icon

		human_hud.action_intent.screen_loc = UI_ACTI //Restore intent selection to the original position
		client.screen.Add(zone_sel)				//This one is a special snowflake

	human_hud.hidden_inventory_update()
	human_hud.persistent_inventory_update()
	update_action_buttons()