/*
 *	These defines specify screen locations. For more information, see the byond documentation on the screen_loc var.
 *
 *	The short version:
 *
 *	Everything is encoded as strings because apparently that's how Byond rolls.
 *
 *	"1,1" is the bottom left square of the user's screen. This aligns perfectly with the turf grid.
 *	"1:2,3:4" is the square (1,3) with pixel offsets (+2, +4); slightly right and slightly above the turf grid.
 *	Pixel offsets are used so you don't perfectly hide the turf under them, that would be crappy.
 *
 *	The size of the user's screen is defined by client.view (indirectly by world.view), in our case "15x15".
 *	Therefore, the top right corner (except during admin shenanigans) is at "15,15".
 */
// Space Parallax
#define UI_SPACE_PARALLAX "WEST:0, SOUTH:0"

/*
 * Upper Left Action Buttons
 * Displayed when you have any actions, see /datum/action.
 *
 * Columns go from left to right and rows from top to bottom, both start from zero.
 */
#define UI_ACTION_BUTTON(COLUMN, ROW) "WEST+[COLUMN]:[6 + (COLUMN) * 2], NORTH-[(ROW) + 1]:[26 - (ROW) * 2]"
// The screentip is pinned below the action buttons, ROW is how many rows of them there are.
#define UI_SCREENTIP(ROW) "WEST, NORTH-[(ROW) + 1]:[26 - (ROW) * 2]"

/*
 * Hivebot Mainframes
 *
 * OFFSET is how many pixels something's left edge is from the centre of the screen, which is halfway across the middle tile.
 * These are high enough to stay clear of the status text in the bottom left corner.
 */
#define UI_HIVEBOT_BUILD(OFFSET) "CENTER:[16 + (OFFSET)], SOUTH:21"
#define UI_HIVEBOT_MATERIAL(OFFSET) "CENTER:[16 + (OFFSET)], SOUTH+1:20"

/*
 * AIs
 *
 * These are in a row along the bottom of the screen, in three groups with a gap between them.
 */
#define UI_AI_SENSORS "WEST, SOUTH:6"
#define UI_AI_CAMERA_LIGHT "WEST+1, SOUTH:6"
#define UI_AI_TRACK "WEST+2, SOUTH:6"
#define UI_AI_CAMERA_LIST "WEST+3, SOUTH:6"

#define UI_AI_CREW_MONITOR "WEST+5, SOUTH:6"
#define UI_AI_MANIFEST "WEST+6, SOUTH:6"
#define UI_AI_ALERTS "WEST+7, SOUTH:6"

#define UI_AI_CORE "WEST+9, SOUTH:6"
#define UI_AI_CALL_SHUTTLE "WEST+10, SOUTH:6"
#define UI_AI_ANNOUNCEMENT "WEST+11, SOUTH:6"
#define UI_AI_STATE_LAWS "WEST+12, SOUTH:6"
#define UI_AI_PDA_SEND "WEST+13, SOUTH:6"
#define UI_AI_PDA_LOG "WEST+14, SOUTH:6"

// See the languages and notes buttons below.
#define UI_AI_LANGUAGES "WEST+13:30, SOUTH+1:22"
#define UI_AI_NOTES "WEST+13:30, SOUTH+1:6"

/*
 * Ghosts
 *
 * These are in a row along the bottom of the screen, followed by two rows of smaller ones.
 */
#define UI_GHOST_RESPAWN "CENTER-4:6, SOUTH:6"
#define UI_GHOST_JOIN "CENTER-3:6, SOUTH:6"
#define UI_GHOST_JUMP "CENTER-2:6, SOUTH:6"
#define UI_GHOST_FOLLOW "CENTER-1:6, SOUTH:6"
#define UI_GHOST_CORPSE "CENTER:6, SOUTH:6"
#define UI_GHOST_TELEPORT "CENTER+1:6, SOUTH:6"
#define UI_GHOST_MANIFEST "CENTER+2:6, SOUTH:6"

#define UI_GHOST_MEDICAL_HUD "CENTER+2:27, SOUTH:22"
#define UI_GHOST_ANTAG_HUD "CENTER+2:42, SOUTH:22"
#define UI_GHOST_DARKNESS "CENTER+2:57, SOUTH:22"
#define UI_GHOST_EXAMINE "CENTER+2:27, SOUTH:6"
#define UI_GHOST_ANALYSE_AIR "CENTER+2:42, SOUTH:6"
#define UI_GHOST_BLOOD "CENTER+2:57, SOUTH:6"

// Lower Left (Persistent Menu)
#define UI_INVENTORY_TOGGLE "WEST:6, SOUTH:5"

/*
 * Lower Centre
 * (Persistent Menu)
 *
 * These are in left-to-right, bottom-to-top order.
 */
#define UI_ID_STORE "WEST+3:12, SOUTH:5"
#define UI_BELT "WEST+4:14, SOUTH:5"
#define UI_BACK "WEST+5:14, SOUTH:5"
#define UI_STORAGE1 "WEST+8:18, SOUTH:5"
#define UI_STORAGE2 "WEST+9:20, SOUTH:5"
#define UI_LHAND "WEST+7:16, SOUTH:5"
#define UI_RHAND "WEST+6:16, SOUTH:5"
#define UI_EQUIP "WEST+6:16, SOUTH+1:5"
#define UI_SWAPHAND1 "WEST+6:16, SOUTH+1:5"
#define UI_SWAPHAND2 "WEST+7:16, SOUTH+1:5"
// Alien
#define UI_ALIEN_HEAD "WEST+3:12, SOUTH:5"
#define UI_ALIEN_OCLOTHING "WEST+4:14, SOUTH:5"
// Cyborg
#define UI_BORG_LIGHTS "WEST+4:16, SOUTH:5"
#define UI_INV1 "WEST+5:16, SOUTH:5"
#define UI_INV2 "WEST+6:16, SOUTH:5"
#define UI_INV3 "WEST+7:16, SOUTH:5"
#define UI_BORG_STORE "WEST+8:16, SOUTH:5"
// Nymph
#define UI_NYMPH_HEAD "WEST+4:14, SOUTH:5"
#define UI_NYMPH_MOUTH "WEST+6:16, SOUTH:5"

//Lower right, persistant menu
#define UI_DROPBUTTON "11:22,1:5"
#define UI_DROP_THROW "14:28,2:7"
#define UI_PULL_RESIST "13:26,2:7"
#define UI_ACTI "13:26,1:5"
#define UI_MOVI "12:24,1:5"
#define UI_ZONESEL "14:28,1:5"
#define UI_ACTI_ALT "14:28,1:5" //alternative intent switcher for when the interface is hidden (F12)

/*
 * Languages and Notes
 *
 * These are only half as wide and tall as everything else, and their pictures are in the bottom right corner of the tile.
 */
#define UI_LANGUAGES "12:24,2:24"
#define UI_NOTES "12:24,2:7"
// Swarmer
#define UI_SWARMER_LANGUAGES "14:28,2:7"
#define UI_SWARMER_NOTES "14:12,2:7"
// Everything else
#define UI_CORNER_LANGUAGES "14:28,1:6"
#define UI_CORNER_NOTES "14:12,1:6"

/*
 * Rest and Sleep
 *
 * These are only half as tall as everything else, and their pictures are at the bottom of the tile.
 */
#define UI_REST "11:22,1:5"
#define UI_SLEEP "11:22,1:22"
#define UI_CORNER_REST "14:28,1:23"

#define UI_BORG_PULL "11:22,1:5"
#define UI_BORG_MODEL "13:26,2:7"
#define UI_BORG_PANEL "14:28,2:7"

//Gun buttons
#define UI_GUN1 "13:26,3:7"
#define UI_GUN2 "14:28, 4:7"
#define UI_GUN3 "13:26,4:7"
#define UI_GUN_SELECT "14:28,3:7"

//Upper-middle right (damage indicators)
// These are in pairs underneath the icons for status effects.
#define UI_TOXIN "13:26,11:23"
#define UI_FIRE "14:28,11:23"
#define UI_OXYGEN "13:26,10:21"
#define UI_PRESSURE "14:28,10:21"

// Xenomorphs and cyborgs have fewer warnings, so their oxygen one fills the gap.
#define UI_ALIEN_OXYGEN "14:28,10:21"
#define UI_BORG_OXYGEN "13:26,11:23"

// The icons for status effects are in a block of this size, any more than that carry on to the left.
// Columns go from right to left and rows from top to bottom, both start from zero.
#define STATUS_EFFECT_COLUMNS 3
#define STATUS_EFFECT_ROWS 2
#define UI_STATUS_EFFECT(COLUMN, ROW) "[14 - (COLUMN)]:[28 - (COLUMN) * 2],[13 - (ROW)]:[27 - (ROW) * 2]"

//Middle right (status indicators)
#define UI_NUTRITION "14:28,5:11"
#define UI_TEMP "14:28,6:13"
#define UI_HEALTH "14:28,7:15"
#define UI_STAMINA "13:32,7:15" // This is a thin picture, so it sits closer to the health display.
#define UI_INTERNAL "14:28,8:17"
#define UI_BORG_CELL "14:28,8:17" // Cyborgs have their charge where humans have their internals.
#define UI_BLOB_POWER "14:28,8:17"

/*
 * Pop-up Inventory
 * These are in left-to-right, bottom-to-top order.
 */
#define UI_SHOES "WEST+1:8, SOUTH:5"
#define UI_SSTORE1 "WEST+2:10, SOUTH:5"
#define UI_ICLOTHING "WEST:6, SOUTH+1:7"
#define UI_OCLOTHING "WEST+1:8, SOUTH+1:7"
#define UI_GLOVES "WEST+2:10, SOUTH+1:7"
#define UI_R_EAR "WEST:6, SOUTH+2:9"
#define UI_MASK "WEST+1:8, SOUTH+2:9"
#define UI_L_EAR "WEST+2:10, SOUTH+2:9"
#define UI_GLASSES "WEST:6, SOUTH+3:11"
#define UI_HEAD "WEST+1:8, SOUTH+3:11"

//Intent small buttons
#define UI_HELP_SMALL "12:8,1:1"
#define UI_DISARM_SMALL "12:15,1:18"
#define UI_GRAB_SMALL "12:32,1:18"
#define UI_HARM_SMALL "12:39,1:1"

//#define ui_swapbutton "6:-16,1:5" //Unused

//#define ui_headset "SOUTH,8"
#define UI_HAND "6:14,1:5"
#define UI_HSTORE1 "5,5"
//#define ui_resist "EAST+1,SOUTH-1"

#define UI_IARROWLEFT "SOUTH-1,11"
#define UI_IARROWRIGHT "SOUTH-1,13"