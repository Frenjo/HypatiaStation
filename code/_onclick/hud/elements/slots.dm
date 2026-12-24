/*
 * Inventory Slots
 *
 * The boxes for everything that can be worn. Whatever's worn in a slot is drawn over its box.
 */
/decl/hud_element/slot
	screen_type = /atom/movable/screen/inventory
	uses_colours = TRUE

	var/name
	var/slot_id		// The SLOT_ID_* slot that this is for.
	var/icon_state
	var/dir = SOUTH	// Which way the box faces, as this changes how it looks.

/decl/hud_element/slot/setup(atom/movable/screen/inventory/screen, datum/hud/hud)
	screen.name = name
	screen.icon_state = icon_state
	screen.slot_id = slot_id
	screen.set_dir(dir)

/decl/hud_element/slot/uniform
	name = "i_clothing"
	slot_id = SLOT_ID_WEAR_UNIFORM
	icon_state = "center"
	screen_loc = UI_ICLOTHING
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/suit
	name = "o_clothing"
	slot_id = SLOT_ID_WEAR_SUIT
	icon_state = "equip"
	screen_loc = UI_OCLOTHING
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/suit/alien
	screen_loc = UI_ALIEN_OCLOTHING
	group = HUD_GROUP_MAIN

/decl/hud_element/slot/suit_storage
	name = "suit storage"
	slot_id = SLOT_ID_SUIT_STORE
	icon_state = "belt"
	dir = WEST
	screen_loc = UI_SSTORE1
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/mask
	name = "mask"
	slot_id = SLOT_ID_WEAR_MASK
	icon_state = "equip"
	dir = NORTH
	screen_loc = UI_MASK
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/gloves
	name = "gloves"
	slot_id = SLOT_ID_GLOVES
	icon_state = "gloves"
	screen_loc = UI_GLOVES
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/eyes
	name = "eyes"
	slot_id = SLOT_ID_GLASSES
	icon_state = "glasses"
	screen_loc = UI_GLASSES
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/ear
	icon_state = "ears"
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/ear/left
	name = "l_ear"
	slot_id = SLOT_ID_L_EAR
	screen_loc = UI_L_EAR

/decl/hud_element/slot/ear/right
	name = "r_ear"
	slot_id = SLOT_ID_R_EAR
	screen_loc = UI_R_EAR

/decl/hud_element/slot/head
	name = "head"
	slot_id = SLOT_ID_HEAD
	icon_state = "hair"
	screen_loc = UI_HEAD
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/head/alien
	screen_loc = UI_ALIEN_HEAD
	group = HUD_GROUP_MAIN

/decl/hud_element/slot/head/nymph
	screen_loc = UI_NYMPH_HEAD
	group = HUD_GROUP_MAIN

/decl/hud_element/slot/shoes
	name = "shoes"
	slot_id = SLOT_ID_SHOES
	icon_state = "shoes"
	screen_loc = UI_SHOES
	group = HUD_GROUP_INVENTORY

/decl/hud_element/slot/back
	name = "back"
	slot_id = SLOT_ID_BACK
	icon_state = "back"
	dir = NORTH
	screen_loc = UI_BACK

/decl/hud_element/slot/back/nymph
	icon_state = "equip"
	dir = NORTHEAST

/decl/hud_element/slot/id
	name = "id"
	slot_id = SLOT_ID_ID_STORE
	icon_state = "id"
	dir = NORTH
	screen_loc = UI_ID_STORE

/decl/hud_element/slot/belt
	name = "belt"
	slot_id = SLOT_ID_BELT
	icon_state = "belt"
	screen_loc = UI_BELT

/decl/hud_element/slot/pocket
	icon_state = "pocket"

/decl/hud_element/slot/pocket/left
	name = "storage1"
	slot_id = SLOT_ID_L_POCKET
	screen_loc = UI_STORAGE1

/decl/hud_element/slot/pocket/right
	name = "storage2"
	slot_id = SLOT_ID_R_POCKET
	screen_loc = UI_STORAGE2