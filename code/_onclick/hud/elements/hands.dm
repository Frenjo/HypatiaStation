/decl/hud_element/right_hand
	screen_type = /atom/movable/screen/inventory/right_hand
	uses_colours = TRUE

/decl/hud_element/right_hand/setup(atom/movable/screen/screen, datum/hud/hud)
	if(!hud.owner.hand) // This being 0 or null means the right hand is in use.
		screen.icon_state = "hand_active"
	hud.r_hand_hud_object = screen

/decl/hud_element/left_hand
	screen_type = /atom/movable/screen/inventory/left_hand
	uses_colours = TRUE

/decl/hud_element/left_hand/setup(atom/movable/screen/screen, datum/hud/hud)
	if(hud.owner.hand) // This being 1 means the left hand is in use.
		screen.icon_state = "hand_active"
	hud.l_hand_hud_object = screen

// For anything that holds things in its mouth instead of having hands.
/decl/hud_element/mouth
	screen_type = /atom/movable/screen/inventory/mouth
	uses_colours = TRUE

/decl/hud_element/swap_hands
	uses_colours = TRUE

/decl/hud_element/swap_hands/right
	screen_type = /atom/movable/screen/swap_hands/right

/decl/hud_element/swap_hands/left
	screen_type = /atom/movable/screen/swap_hands/left

/decl/hud_element/equip
	screen_type = /atom/movable/screen/equip
	uses_colours = TRUE

/decl/hud_element/inventory_toggle
	screen_type = /atom/movable/screen/inventory_toggle
	uses_colours = TRUE