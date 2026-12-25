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
		/decl/hud_element/languages,
		/decl/hud_element/notes,
		/decl/hud_element/rest,
		/decl/hud_element/sleep,
		/decl/hud_element/oxygen/alien,
		/decl/hud_element/toxin,
		/decl/hud_element/fire,
		/decl/hud_element/health,
		/decl/hud_element/stamina,
		/decl/hud_element/blind,
		/decl/hud_element/flash,
		/decl/hud_element/zone_sel
	)

	slots = list(
		/decl/hud_element/slot/suit/alien,
		/decl/hud_element/slot/head/alien,
		/decl/hud_element/slot/pocket/left,
		/decl/hud_element/slot/pocket/right
	)