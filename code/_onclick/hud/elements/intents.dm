// The action intent switcher.
/decl/hud_element/action_intent
	screen_type = /atom/movable/screen/intent_selector
	uses_colours = TRUE

/decl/hud_element/action_intent/setup(atom/movable/screen/screen, datum/hud/hud)
	screen.icon_state = "intent_[hud.owner.a_intent]"
	hud.action_intent = screen

// Only has an icon for each intent, rather than one showing all four.
/decl/hud_element/action_intent/basic

/decl/hud_element/action_intent/basic/setup(atom/movable/screen/screen, datum/hud/hud)
	screen.icon_state = hud.owner.a_intent
	hud.action_intent = screen

/decl/hud_element/action_intent/basic/robot
	screen_type = /atom/movable/screen/robot/action_intent

// The small buttons on top of the action intent switcher.
/decl/hud_element/intent_button/create(datum/hud/hud)
	return new screen_type(null, hud.ui_style, hud.ui_alpha)

/decl/hud_element/intent_button/help
	screen_type = /atom/movable/screen/action_intent/help

/decl/hud_element/intent_button/disarm
	screen_type = /atom/movable/screen/action_intent/disarm

/decl/hud_element/intent_button/grab
	screen_type = /atom/movable/screen/action_intent/grab

/decl/hud_element/intent_button/harm
	screen_type = /atom/movable/screen/action_intent/harm

/decl/hud_element/move_intent
	screen_type = /atom/movable/screen/move_intent
	uses_colours = TRUE

/decl/hud_element/move_intent/setup(atom/movable/screen/screen, datum/hud/hud)
	var/mob/living/living_owner = hud.owner
	screen.icon_state = living_owner.move_intent.hud_icon_state
	hud.move_intent = screen