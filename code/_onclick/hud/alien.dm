/datum/hud/alien
	layout = /decl/hud_data/alien

/decl/hud_data/alien
	icon = 'icons/hud/screen1_alien.dmi'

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
		/decl/hud_element/oxygen/alien,
		/decl/hud_element/toxin/alien,
		/decl/hud_element/fire/alien,
		/decl/hud_element/health/alien,
		/decl/hud_element/blind,
		/decl/hud_element/flash,
		/decl/hud_element/zone_sel
	)

	gear = list(
		"o_clothing" =	list("loc" = UI_ALIEN_OCLOTHING,	"slot" = SLOT_ID_WEAR_SUIT,	"state" = "equip",	"dir" = SOUTH),
		"head" =		list("loc" = UI_ALIEN_HEAD,			"slot" = SLOT_ID_HEAD,		"state" = "hair"),
		"storage1" =	list("loc" = UI_STORAGE1,			"slot" = SLOT_ID_L_POCKET,	"state" = "pocket"),
		"storage2" =	list("loc" = UI_STORAGE2,			"slot" = SLOT_ID_R_POCKET,	"state" = "pocket")
	)