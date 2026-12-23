// These are all in the same places as they are for humans.
/decl/hud_data/monkey
	elements = list(
		/decl/hud_element/action_intent/basic,
		/decl/hud_element/intent_button/help,
		/decl/hud_element/intent_button/disarm,
		/decl/hud_element/intent_button/grab,
		/decl/hud_element/intent_button/harm,
		/decl/hud_element/move_intent,
		/decl/hud_element/drop,
		/decl/hud_element/right_hand,
		/decl/hud_element/left_hand,
		/decl/hud_element/swap_hands/right,
		/decl/hud_element/swap_hands/left,
		/decl/hud_element/throw_icon,
		/decl/hud_element/pull,
		/decl/hud_element/internals,
		/decl/hud_element/oxygen,
		/decl/hud_element/toxin,
		/decl/hud_element/fire,
		/decl/hud_element/health,
		/decl/hud_element/pressure,
		/decl/hud_element/body_temperature,
		/decl/hud_element/blind,
		/decl/hud_element/flash,
		/decl/hud_element/zone_sel,
		/decl/hud_element/gun_mode
	)

	gear = list(
		"i_clothing" =	list("loc" = UI_ICLOTHING,	"slot" = SLOT_ID_WEAR_UNIFORM,	"state" = "center",	"toggle" = TRUE,	"dir" = SOUTH),
		"mask" =		list("loc" = UI_MASK,		"slot" = SLOT_ID_WEAR_MASK,		"state" = "equip",	"toggle" = TRUE,	"dir" = NORTH),
		"back" =		list("loc" = UI_BACK,		"slot" = SLOT_ID_BACK,			"state" = "back",	"dir" = NORTH),
		"id" =			list("loc" = UI_ID_STORE,	"slot" = SLOT_ID_ID_STORE,		"state" = "id",		"dir" = NORTH)
	)